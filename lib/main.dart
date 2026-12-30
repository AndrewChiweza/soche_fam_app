import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:soche_fam/components/main_tabs.dart';
import 'package:soche_fam/providers/push_notify_provider.dart';
import 'package:soche_fam/theme/app_theme.dart';
import 'package:soche_fam/theme/theme_provider.dart';
import 'firebase_options.dart';

import 'providers/songs_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/notifications_provider.dart';
import 'screens/welcome_screen.dart';
import 'screens/member_payments_list_screen.dart';
import 'screens/notifications_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await Hive.initFlutter();
  await Hive.openBox("Favorites");
  await Hive.openBox("AppPrefs");

  runApp(const SongLyricsApp());
}

class SongLyricsApp extends StatelessWidget {
  const SongLyricsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SongsProvider(), lazy: false),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => AnnouncementsProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => PushNotificationProvider(),
          lazy: false,
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'SOCHE FAM',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const StartupScreen(),
          );
        },
      ),
    );
  }
}

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );

    _animController.forward();
    _checkStartup();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Pre-warms Firestore songs cache while displaying the fading launcher
  Future<void> _preloadSongsCache() async {
    try {
      // Touch SongsProvider so its stream listener attaches immediately
      context.read<SongsProvider>();

      // Fetch initial songs snapshot into Firestore's local cache (4s max timeout for offline safety)
      await FirebaseFirestore.instance
          .collection('songs')
          .get()
          .timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Songs preload completed with fallback: $e');
    }
  }

  Route<void> _fadeRoute(Widget page) {
    return PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 450),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  Future<void> _checkStartup() async {
    final box = Hive.box("AppPrefs");
    final isFirstLaunch = box.get("first_launch", defaultValue: true);

    // Wait for BOTH the iconic fade animation (1.5s) AND the songs cache preload
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 1500)),
      _preloadSongsCache(),
    ]);

    if (!mounted) return;
    final pushProv = context.read<PushNotificationProvider>();
    final pendingType = pushProv.pendingNotificationType;
    pushProv.pendingNotificationType = null;
    pushProv.isAppReady = true;

    if (isFirstLaunch && pendingType == null) {
      box.put("first_launch", false);
      Navigator.pushReplacement(context, _fadeRoute(const WelcomePage()));
      return;
    }

    Navigator.pushReplacement(context, _fadeRoute(const MainTabs()));

    if (pendingType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (pendingType == 'payment_due') {
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const MemberPaymentsListScreen()),
          );
        } else {
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space24,
                  vertical: AppTheme.space24,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      child: Image.asset(
                        'images/music_note.png',
                        height: 190,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space24),
                    Text(
                      "SOCHE FAM",
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        letterSpacing: 1.4,
                        height: 1.15,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppTheme.sun.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: AppTheme.space12),
                    Text(
                      ". . .",
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mint.withValues(alpha: 0.85),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
