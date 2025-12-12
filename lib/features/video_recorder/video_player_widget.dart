import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:provider/provider.dart';
import '../../core/constants/constants.dart';
import '../../features/ads/ad_manager.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;
  final String fileName;
  final bool autoPlay;
  final bool showControls;
  final Function()? onDelete;
  final bool showDeleteButton;

  const VideoPlayerWidget({
    Key? key,
    required this.videoPath,
    this.fileName = 'Video Recording',
    this.autoPlay = false,
    this.showControls = true,
    this.onDelete,
    this.showDeleteButton = true,
  }) : super(key: key);

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _showOverlay = true;
  bool _isFullscreen = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  Future<void> _initializeVideoPlayer() async {
    try {
      _controller = VideoPlayerController.file(File(widget.videoPath));
      
      await _controller.initialize();
      
      _controller.addListener(() {
        if (_controller.value.isPlaying != _isPlaying) {
          setState(() => _isPlaying = _controller.value.isPlaying);
        }
      });

      if (widget.autoPlay) {
        await _controller.play();
      }

      setState(() => _isLoading = false);
    } catch (e) {
      print('Video player initialization error: $e');
      setState(() => _isLoading = false);
      _showErrorSnackBar(ErrorMessages.playbackFailed);
    }
  }

  Future<void> _playPauseVideo() async {
    try {
      if (_isPlaying) {
        await _controller.pause();
      } else {
        await _controller.play();
      }
    } catch (e) {
      _showErrorSnackBar(ErrorMessages.playbackFailed);
    }
  }

  Future<void> _seekVideo(double value) async {
    try {
      await _controller.seekTo(Duration(seconds: value.toInt()));
    } catch (e) {
      print('Seek error: $e');
    }
  }

  Future<void> _toggleFullscreen() async {
    setState(() => _isFullscreen = !_isFullscreen);
  }

  Future<void> _changePlaybackSpeed() async {
    final speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final currentIndex = speeds.indexOf(_playbackSpeed);
    final nextIndex = (currentIndex + 1) % speeds.length;
    
    try {
      await _controller.setPlaybackSpeed(speeds[nextIndex]);
      setState(() => _playbackSpeed = speeds[nextIndex]);
    } catch (e) {
      print('Playback speed error: $e');
    }
  }

  Future<void> _saveToGallery() async {
    try {
      final success = await GallerySaver.saveVideo(widget.videoPath);
      if (success ?? false) {
        _showSuccessSnackBar('Video saved to gallery');
      } else {
        _showErrorSnackBar('Failed to save video');
      }
    } catch (e) {
      _showErrorSnackBar(ErrorMessages.saveFailed);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  Widget _buildVideoPlayer() {
    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_controller),
          
          if (_showOverlay && widget.showControls)
            _buildVideoOverlay(),
        ],
      ),
    );
  }

  Widget _buildVideoOverlay() {
    return GestureDetector(
      onTap: () {
        setState(() => _showOverlay = !_showOverlay);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.7),
              Colors.transparent,
              Colors.transparent,
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        child: Column(
          children: [
            // Top Controls
            Container(
              padding: EdgeInsets.all(AppConstants.defaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      widget.fileName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppConstants.mediumText,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.fullscreen, color: Colors.white),
                        onPressed: _toggleFullscreen,
                      ),
                      if (widget.showDeleteButton && widget.onDelete != null)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.white),
                          onPressed: _showDeleteConfirmationDialog,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            
            const Spacer(),
            
            // Center Play Button
            Center(
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  size: AppConstants.extraLargeIcon * 2,
                  // ignore: deprecated_member_use
                  color: Colors.white.withOpacity(0.8),
                ),
                onPressed: _playPauseVideo,
              ),
            ),
            
            Spacer(),
            
            // Bottom Controls
            Container(
              padding: EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                children: [
                  // Progress Bar
                  Slider(
                    value: _controller.value.position.inSeconds.toDouble(),
                    min: 0,
                    max: _controller.value.duration.inSeconds.toDouble(),
                    onChanged: _seekVideo,
                    onChangeEnd: _seekVideo,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white.withOpacity(0.3),
                  ),
                  
                  // Time and Controls Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(_controller.value.position),
                        style: TextStyle(color: Colors.white),
                      ),
                      
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.speed, color: Colors.white),
                            onPressed: _changePlaybackSpeed,
                            tooltip: 'Playback Speed: ${_playbackSpeed}x',
                          ),
                          IconButton(
                            icon: Icon(Icons.save_alt, color: Colors.white),
                            onPressed: _saveToGallery,
                            tooltip: 'Save to Gallery',
                          ),
                          IconButton(
                            icon: Icon(
                              _controller.value.volume == 0 ? Icons.volume_off : Icons.volume_up,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              _controller.setVolume(
                                _controller.value.volume == 0 ? 1.0 : 0.0
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoInfo() {
    final file = File(widget.videoPath);
    final fileSize = file.existsSync() ? file.lengthSync() ~/ (1024 * 1024) : 0;
    final duration = _controller.value.duration;
    
    return Card(
      elevation: AppConstants.cardElevation,
      child: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Video Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Duration: ${_formatDuration(duration)}'),
              ],
            ),
            SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.storage, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('File Size: $fileSize MB'),
              ],
            ),
            SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.video_settings, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Resolution: ${_controller.value.size.width.toInt()}x${_controller.value.size.height.toInt()}'),
              ],
            ),
            SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.folder, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Path: ${widget.videoPath}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Video Player
                  Expanded(
                    child: _buildVideoPlayer(),
                  ),
                  
                  // Video Information (only in non-fullscreen mode)
                  if (!_isFullscreen && widget.showControls)
                    Padding(
                      padding: EdgeInsets.all(AppConstants.defaultPadding),
                      child: _buildVideoInfo(),
                    ),
                ],
              ),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Video'),
        content: Text('Are you sure you want to delete this video file?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}