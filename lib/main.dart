// ignore_for_file: empty_catches, deprecated_member_use

import 'package:content_planner_plus/common_widgets/app_colors.dart';
import 'package:content_planner_plus/provider/purchase_provider.dart';
import 'package:content_planner_plus/provider/theme_provider.dart';
import 'package:content_planner_plus/screens/auth_screen/login_screen.dart';
import 'package:content_planner_plus/screens/home_screen/home_screen.dart';
import 'package:content_planner_plus/screens/onboard_screen/onboard_screen.dart';
import 'package:content_planner_plus/services/app_flow_service.dart';
import 'package:content_planner_plus/services/auth_service.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:content_planner_plus/services/notification_service.dart';
import 'package:content_planner_plus/splashscreen.dart';

// Helper function to ensure fullscreen mode is maintained
void ensureFullScreen() {
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [],
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    if (kReleaseMode) {
      FirebaseAppCheck.instance.activate(
        appleProvider: AppleProvider.appAttest,
      );
    }
  } catch (e) {}

  await NotificationService.init();

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return riverpod.ProviderScope(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            lazy: false,
            create: (_) => InAppPurchaseProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ThemeProvider(),
          ),
        ],
        child: Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return GetMaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Content Planner+',
              themeMode: themeProvider.themeMode,
              theme: AppColors.getLightTheme(),
              darkTheme: AppColors.getDarkTheme(),
              navigatorKey: appNavigatorKey,
              home: const SplashScreen(),
              routes: {
                '/intro': (context) => const OnboardScreen(),
                '/login': (context) => const LoginScreen(),
                '/home': (context) => const HomeScreen(),
              },
            );
          },
        ),
      ),
    );
  }
}

