import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class StorageService {
  static Future<String> getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<String> createFolder(String folderName) async {
    final appDir = await getAppDirectory();
    final folderPath = path.join(appDir, folderName);
    
    final directory = Directory(folderPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    return folderPath;
  }

  static Future<String> getAudioRecordingsFolder() async {
    return await createFolder('Audio Recordings');
  }

  static Future<String> getVideoRecordingsFolder() async {
    return await createFolder('Video Recordings');
  }

  static Future<String> generateAudioFilePath() async {
    final folder = await getAudioRecordingsFolder();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return path.join(folder, 'audio_$timestamp.m4a');
  }

  static Future<String> generateVideoFilePath() async {
    final folder = await getVideoRecordingsFolder();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return path.join(folder, 'video_$timestamp.mp4');
  }

  static Future<List<FileSystemEntity>> getAudioFiles() async {
    final folder = await getAudioRecordingsFolder();
    final directory = Directory(folder);
    
    if (await directory.exists()) {
      final files = await directory.list().toList();
      return files.where((file) => file.path.endsWith('.m4a')).toList();
    }
    
    return [];
  }

  static Future<List<FileSystemEntity>> getVideoFiles() async {
    final folder = await getVideoRecordingsFolder();
    final directory = Directory(folder);
    
    if (await directory.exists()) {
      final files = await directory.list().toList();
      return files.where((file) => file.path.endsWith('.mp4')).toList();
    }
    
    return [];
  }

  static Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }

  static Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  static Future<String> getFileName(String filePath) {
    return Future.value(path.basename(filePath));
  }

  static Future<DateTime> getFileCreationDate(String filePath) async {
    try {
      final file = File(filePath);
      final stat = await file.stat();
      return stat.modified;
    } catch (e) {
      return DateTime.now();
    }
  }

  static Future<String> formatFileSize(int bytes) async {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }
}