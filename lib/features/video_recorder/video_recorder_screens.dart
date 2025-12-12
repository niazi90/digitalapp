import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:gallery_saver/gallery_saver.dart';

class VideoRecorderScreen extends StatefulWidget {
  @override
  _VideoRecorderScreenState createState() => _VideoRecorderScreenState();
}

class _VideoRecorderScreenState extends State<VideoRecorderScreen> {
  CameraController? _cameraController;
  VideoPlayerController? _videoController;
  bool _isRecording = false;
  bool _isCameraInitialized = false;
  bool _isFrontCamera = false;
  String? _videoPath;
  List<CameraDescription>? _cameras;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.storage.request();
    await Permission.microphone.request();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      await _initializeCameraController(_cameras!.first);
    }
  }

  Future<void> _initializeCameraController(CameraDescription camera) async {
    _cameraController = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    try {
      await _cameraController!.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      print('Camera initialization error: $e');
    }
  }

  Future<void> _startRecording() async {
    if (!_isCameraInitialized || _isRecording) return;

    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      
      await _cameraController!.startVideoRecording();
      setState(() {
        _isRecording = true;
        _videoPath = path;
      });
    } catch (e) {
      print('Recording error: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    try {
      final file = await _cameraController!.stopVideoRecording();
      setState(() {
        _isRecording = false;
        _videoPath = file.path;
      });

      // Save to gallery
      await GallerySaver.saveVideo(file.path);

      // Initialize video player
      _videoController = VideoPlayerController.file(File(file.path))
        ..initialize().then((_) {
          setState(() {});
        });
    } catch (e) {
      print('Stop recording error: $e');
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    setState(() {
      _isCameraInitialized = false;
    });

    await _cameraController!.dispose();

    _isFrontCamera = !_isFrontCamera;
    final camera = _isFrontCamera ? _cameras!.last : _cameras!.first;
    
    await _initializeCameraController(camera);
  }

  void _playVideo() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      _videoController!.play();
      setState(() {});
    }
  }

  void _pauseVideo() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      _videoController!.pause();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Video Recorder'),
        actions: [
          IconButton(
            icon: Icon(Icons.switch_camera),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraInitialized && !_isRecording && _videoController == null)
            CameraPreview(_cameraController!),
          
          // Video Playback
          if (_videoController != null && _videoController!.value.isInitialized)
            Center(
              child: AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              ),
            ),
          
          // Recording Indicator
          if (_isRecording)
            Positioned(
              top: 20,
              right: 20,
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.circle, color: Colors.white, size: 12),
                    SizedBox(width: 5),
                    Text(
                      'REC',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          // Controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Video Playback Controls
                if (_videoController != null && _videoController!.value.isInitialized)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 40,
                          color: Colors.white,
                        ),
                        onPressed: _videoController!.value.isPlaying ? _pauseVideo : _playVideo,
                      ),
                      IconButton(
                        icon: Icon(Icons.replay, size: 40, color: Colors.white),
                        onPressed: () {
                          _videoController!.seekTo(Duration.zero);
                          _playVideo();
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 40, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _videoController?.dispose();
                            _videoController = null;
                          });
                        },
                      ),
                    ],
                  ),
                
                SizedBox(height: 20),
                
                // Record Button
                Container(
                  width: 80,
                  height: 80,
                  child: FloatingActionButton(
                    onPressed: _isRecording ? _stopRecording : _startRecording,
                    backgroundColor: _isRecording ? Colors.red : Theme.of(context).primaryColor,
                    child: Icon(
                      _isRecording ? Icons.stop : Icons.videocam,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }
}