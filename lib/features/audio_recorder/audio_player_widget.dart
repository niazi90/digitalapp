import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import '../../core/constants/constants.dart';
import '../../features/ads/ad_manager.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String audioPath;
  final String fileName;
  final Function()? onDelete;
  final bool showDeleteButton;

  const AudioPlayerWidget({
    Key? key,
    required this.audioPath,
    this.fileName = 'Audio Recording',
    this.onDelete,
    this.showDeleteButton = true,
  }) : super(key: key);

  @override
  _AudioPlayerWidgetState createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 1.0;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _initializeAudioPlayer();
  }

  Future<void> _initializeAudioPlayer() async {
    try {
      setState(() => _isLoading = true);
      
      await _audioPlayer.setSource(DeviceFileSource(widget.audioPath));
      
      _audioPlayer.onPlayerStateChanged.listen((state) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      });

      _audioPlayer.onDurationChanged.listen((duration) {
        setState(() => _duration = duration);
      });

      _audioPlayer.onPositionChanged.listen((position) {
        setState(() => _position = position);
      });

      _audioPlayer.onPlayerComplete.listen((_) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      });

      setState(() => _isLoading = false);
    } catch (e) {
      print('Audio player initialization error: $e');
      setState(() => _isLoading = false);
      _showErrorSnackBar(ErrorMessages.playbackFailed);
    }
  }

  Future<void> _playPauseAudio() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.resume();
      }
    } catch (e) {
      _showErrorSnackBar(ErrorMessages.playbackFailed);
    }
  }

  Future<void> _seekAudio(double value) async {
    try {
      final position = Duration(seconds: value.toInt());
      await _audioPlayer.seek(position);
    } catch (e) {
      print('Seek error: $e');
    }
  }

  Future<void> _toggleMute() async {
    try {
      if (_isMuted) {
        await _audioPlayer.setVolume(_volume);
      } else {
        await _audioPlayer.setVolume(0);
      }
      setState(() => _isMuted = !_isMuted);
    } catch (e) {
      print('Volume control error: $e');
    }
  }

  Future<void> _stopAudio() async {
    try {
      await _audioPlayer.stop();
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    } catch (e) {
      print('Stop error: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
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

  Widget _buildVolumeControl() {
    return Row(
      children: [
        IconButton(
          icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up),
          onPressed: _toggleMute,
          tooltip: _isMuted ? 'Unmute' : 'Mute',
        ),
        Expanded(
          child: Slider(
            value: _volume,
            min: 0.0,
            max: 1.0,
            divisions: 10,
            onChanged: (value) {
              setState(() => _volume = value);
              if (!_isMuted) {
                _audioPlayer.setVolume(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlaybackControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.skip_previous, size: AppConstants.largeIcon),
          onPressed: () => _seekAudio(0),
          tooltip: 'Restart',
        ),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).primaryColor,
          ),
          child: IconButton(
            icon: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: AppConstants.extraLargeIcon,
            ),
            onPressed: _playPauseAudio,
            tooltip: _isPlaying ? 'Pause' : 'Play',
          ),
        ),
        IconButton(
          icon: Icon(Icons.stop, size: AppConstants.largeIcon),
          onPressed: _stopAudio,
          tooltip: 'Stop',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.fileName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${_formatDuration(_duration)} • ${File(widget.audioPath).lengthSync() ~/ 1024} KB',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.showDeleteButton && widget.onDelete != null)
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _showDeleteConfirmationDialog();
                    },
                    tooltip: 'Delete',
                  ),
              ],
            ),
            
            SizedBox(height: AppConstants.defaultPadding),
            
            // Loading State
            if (_isLoading)
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('Loading audio...'),
                  ],
                ),
              )
            else if (_duration == Duration.zero)
              Center(
                child: Text(
                  'Unable to load audio',
                  style: TextStyle(color: Colors.red),
                ),
              )
            else
              Column(
                children: [
                  // Progress Bar
                  Slider(
                    value: _position.inSeconds.toDouble(),
                    min: 0,
                    max: _duration.inSeconds.toDouble(),
                    onChanged: _seekAudio,
                    onChangeEnd: _seekAudio,
                  ),
                  
                  // Time Indicators
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(_position)),
                        Text(_formatDuration(_duration)),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: AppConstants.defaultPadding),
                  
                  // Playback Controls
                  _buildPlaybackControls(),
                  
                  SizedBox(height: AppConstants.defaultPadding),
                  
                  // Volume Control
                  _buildVolumeControl(),
                ],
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
        title: Text('Delete Audio'),
        content: Text('Are you sure you want to delete this audio file?'),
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
    _audioPlayer.dispose();
    super.dispose();
  }
}