import 'package:complete_app/features/audio_recorder/audio_recorder_screens.dart';
import 'package:complete_app/features/notifications/notification_services.dart';
import 'package:complete_app/features/video_recorder/video_recorder_screens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'core/theme/theme_provider.dart';






import 'features/ads/ad_manager.dart';
import 'widgets/theme_switch.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadInterstitialAd();
    _initializeNotifications();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdManager.bannerAdUnitId,
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          print('Banner ad loaded.');
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          print('Banner ad failed to load: $error');
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdManager.interstitialAdUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('Interstitial ad failed to load: $error');
        },
      ),
    );
  }

  void _initializeNotifications() async {
    final notificationService = Provider.of<NotificationService>(context, listen: false);
    await NotificationService.initialize();
    await notificationService.scheduleDailyNotification();
  }

  void _showInterstitialAd() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _loadInterstitialAd(); // Load next ad
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final notificationService = Provider.of<NotificationService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Complete App'),
        actions: [
          ThemeSwitch(),
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () async {
              await notificationService.showNotification(
                title: 'Test Notification',
                body: 'This is a test notification from the app!',
              );
              _showInterstitialAd();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Feature Cards
            _buildFeatureCard(
              icon: Icons.mic,
              title: 'Audio Recorder',
              description: 'Record and play audio files',
              onTap: () {
                _showInterstitialAd();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AudioRecorderScreen()),
                );
              },
            ),
            
            SizedBox(height: 20),
            
            _buildFeatureCard(
              icon: Icons.videocam,
              title: 'Video Recorder',
              description: 'Record and play video files',
              onTap: () {
                _showInterstitialAd();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VideoRecorderScreen()),
                );
              },
            ),
            
            SizedBox(height: 20),
            
            _buildFeatureCard(
              icon: Icons.notifications_active,
              title: 'Send Notification',
              description: 'Send a test push notification',
              onTap: () async {
                await notificationService.showNotification(
                  title: 'Hello from App!',
                  body: 'This is a custom notification',
                  payload: 'test_payload',
                );
                _showInterstitialAd();
              },
            ),
            
            SizedBox(height: 20),
            
            _buildFeatureCard(
              icon: Icons.brightness_6,
              title: 'Toggle Theme',
              description: 'Switch between light and dark mode',
              onTap: () {
                themeProvider.toggleTheme();
                _showInterstitialAd();
              },
            ),
            
            // Banner Ad at the bottom
            SizedBox(height: 40),
            if (_bannerAd != null)
              Container(
                height: 50,
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 30, color: Theme.of(context).primaryColor),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }
}