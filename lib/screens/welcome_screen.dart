import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:soche_fam/components/main_tabs.dart';
import 'package:soche_fam/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:soche_fam/providers/push_notify_provider.dart';
import 'package:soche_fam/providers/songs_provider.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();
    context.read<SongsProvider>();
    FirebaseFirestore.instance.collection('songs').get().catchError((_) {});
  }

  Future<void> _completeOnboarding() async {
    final box = Hive.box("AppPrefs");
    await box.put("first_launch", false);

    if (!mounted) return;
    context.read<PushNotificationProvider>().isAppReady = true;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const MainTabs(),
        transitionDuration: const Duration(milliseconds: 450),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.mossDark, AppTheme.moss],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space24,
              vertical: AppTheme.space16,
            ),
            child: Center(
              child: Column(
                children: [
                  // Top Choir Pill Badge

                  const Spacer(),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    child: Image.asset(
                      'images/music_note.png',
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Main Display Title
                  Text(
                    "SOCHE FUTURE\nADVENTIST MEN",
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      height: 1,
                    ),
                  ),

                  const SizedBox(height: AppTheme.space12),

                  const Spacer(),

                  // Pill CTA Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.sun,
                        foregroundColor: AppTheme.mint,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        _completeOnboarding();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "GET STARTED",
                            style: textTheme.titleMedium?.copyWith(
                              color: AppTheme.moss,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.space24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
