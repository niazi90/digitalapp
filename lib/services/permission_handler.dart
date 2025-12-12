import 'package:permission_handler/permission_handler.dart';

class AppPermissionHandler {
  static Future<bool> requestAudioPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> requestStoragePermission() async {
    if (await Permission.storage.isRestricted) {
      return false;
    }
    
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<Map<String, bool>> requestAllRecordingPermissions() async {
    final results = await [
      Permission.microphone,
      Permission.camera,
      Permission.storage,
    ].request();

    return {
      'microphone': results[Permission.microphone]?.isGranted ?? false,
      'camera': results[Permission.camera]?.isGranted ?? false,
      'storage': results[Permission.storage]?.isGranted ?? false,
    };
  }

  static Future<bool> checkPermission(Permission permission) async {
    final status = await permission.status;
    return status.isGranted;
  }

  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  static String getPermissionStatusMessage(Permission permission) {
    switch (permission.status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited';
      // ignore: constant_pattern_never_matches_value_type
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      default:
        return 'Unknown';
    }
  }
}