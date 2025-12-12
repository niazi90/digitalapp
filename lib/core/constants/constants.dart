class AppConstants {
  // App Info
  static const String appName = 'Complete App';
  static const String appVersion = '1.0.0';
  
  // Storage Paths
  static const String audioRecordingsFolder = 'Audio Recordings';
  static const String videoRecordingsFolder = 'Video Recordings';
  
  // Recording Settings
  static const int maxAudioDuration = 300; // 5 minutes in seconds
  static const int maxVideoDuration = 600; // 10 minutes in seconds
  static const int audioSampleRate = 44100;
  static const int audioBitRate = 128000;
  
  // File Extensions
  static const String audioExtension = '.m4a';
  static const String videoExtension = '.mp4';
  
  // Ad Settings
  static const int adDisplayFrequency = 3; // Show ad after every 3 actions
  static const Duration adLoadingTimeout = Duration(seconds: 10);
  
  // Notification Settings
  static const String notificationChannelId = 'app_notifications';
  static const String notificationChannelName = 'App Notifications';
  static const String notificationChannelDescription = 'Important notifications from the app';
  
  // Theme Colors
  static const int primaryColorValue = 0xFF1565C0;
  static const int secondaryColorValue = 0xFF42A5F5;
  static const int accentColorValue = 0xFF00E5FF;
  static const int successColorValue = 0xFF4CAF50;
  static const int warningColorValue = 0xFFFF9800;
  static const int errorColorValue = 0xFFF44336;
  
  // Animation Durations
  static const Duration buttonAnimationDuration = Duration(milliseconds: 200);
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
  
  // Padding & Spacing
  static const double defaultPadding = 16.0;
  static const double defaultMargin = 20.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardElevation = 4.0;
  
  // Text Sizes
  static const double extraSmallText = 10.0;
  static const double smallText = 12.0;
  static const double mediumText = 14.0;
  static const double largeText = 16.0;
  static const double extraLargeText = 18.0;
  static const double titleText = 24.0;
  static const double headingText = 32.0;
  
  // Icon Sizes
  static const double smallIcon = 16.0;
  static const double mediumIcon = 24.0;
  static const double largeIcon = 32.0;
  static const double extraLargeIcon = 48.0;
}

class LocalStorageKeys {
  static const String themeMode = 'theme_mode';
  static const String firstLaunch = 'first_launch';
  static const String notificationEnabled = 'notification_enabled';
  static const String audioQuality = 'audio_quality';
  static const String videoQuality = 'video_quality';
  static const String adFreePurchased = 'ad_free_purchased';
}

class AssetPaths {
  static const String appIcon = 'assets/icon.png';
  static const String logo = 'assets/logo.png';
  static const String notificationSound = 'assets/notification_sound.mp3';
  static const String placeholderImage = 'assets/placeholder.jpg';
  
  // Icons
  static const String micIcon = 'assets/icons/mic.png';
  static const String videoIcon = 'assets/icons/video.png';
  static const String themeIcon = 'assets/icons/theme.png';
  static const String notificationIcon = 'assets/icons/notification.png';
}

class ErrorMessages {
  static const String permissionDenied = 'Permission denied. Please enable in settings.';
  static const String recordingFailed = 'Failed to start recording.';
  static const String playbackFailed = 'Failed to play audio/video.';
  static const String saveFailed = 'Failed to save file.';
  static const String noStorage = 'No storage available.';
  static const String cameraError = 'Camera not available.';
  static const String microphoneError = 'Microphone not available.';
  static const String networkError = 'No internet connection.';
  static const String unknownError = 'An unknown error occurred.';
}

class SuccessMessages {
  static const String recordingSaved = 'Recording saved successfully.';
  static const String recordingStarted = 'Recording started.';
  static const String recordingStopped = 'Recording stopped.';
  static const String fileDeleted = 'File deleted successfully.';
  static const String settingsSaved = 'Settings saved.';
}

class AdUnitIds {
  // Test IDs (Replace with your actual IDs in production)
  static const String bannerTest = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialTest = 'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedTest = 'ca-app-pub-3940256099942544/5224354917';
  
  // Production IDs (Update these)
  static const String bannerProduction = 'YOUR_BANNER_AD_UNIT_ID';
  static const String interstitialProduction = 'YOUR_INTERSTITIAL_AD_UNIT_ID';
  static const String rewardedProduction = 'YOUR_REWARDED_AD_UNIT_ID';
}

class NotificationIds {
  static const int dailyReminder = 1001;
  static const int recordingComplete = 1002;
  static const int appUpdate = 1003;
  static const int backupReminder = 1004;
}