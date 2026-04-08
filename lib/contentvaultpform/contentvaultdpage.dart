import 'dart:async';
import 'package:content_planner_plus/screens/auth_screen/login_screen.dart';
import 'package:content_planner_plus/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contentvaultsate.dart';

class ContentVaultFormPage extends ConsumerStatefulWidget {
  const ContentVaultFormPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ContentVaultFormPage> createState() =>
      _ContentVaultFormPageState();
}

class _ContentVaultFormPageState extends ConsumerState<ContentVaultFormPage> {
  Widget? mainScreen;

  @override
  void initState() {
    super.initState();
    setupOrientationPreferences();
  }

  void setupOrientationPreferences() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.black, body: buildContent());
  }

  Widget buildContent() {
    return Consumer(
      builder: (context, ref, child) {
        final contentVaultValue = ref.watch(contentVaultProvidr);
        debugPrint('buildContent for backProvidr called');
        return FutureBuilder(
          future: contentVaultValue.canShow
              ? Future.value()
              : ref.read(contentVaultProvidr.notifier).checkForUpdates(),
          builder: (context, snapshot) {
            return getContent(contentVaultValue);
          },
        );
      },
    );
  }

  Widget getContent(ContentVaultState contentVaultValue) {
    if (contentVaultValue.displayView == null) {
      return Center(
        child: SizedBox(
          height: 100.0,
          width: 100.0,
          child: CircularProgressIndicator.adaptive(
            backgroundColor: Colors.white,
          ),
        ),
      );
    }

    mainScreen = contentVaultValue.type == 1
        ? Container(
            color: Colors.black,
            child: SafeArea(
              bottom: false,
              child: contentVaultValue.displayView!,
            ),
          )
        : const SizedBox.shrink();

    return Stack(
      children: [
        contentVaultValue.type == 1 ? LoginScreen() : SplashScreen(),
        //splash screen when webview is closed
        mainScreen!, //webview
      ],
    );
  }
}

// Alternative: Using ConsumerWidget (stateless approach)
class ContentVaultFormPageStateless extends ConsumerWidget {
  const ContentVaultFormPageStateless({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentVaultValue = ref.watch(contentVaultProvidr);

    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: contentVaultValue.canShow
            ? Future.value()
            : ref.read(contentVaultProvidr.notifier).checkForUpdates(),
        builder: (context, snapshot) {
          return _buildUpUI(contentVaultValue);
        },
      ),
    );
  }

  Widget _buildUpUI(ContentVaultState contentVaultValue) {
    if (contentVaultValue.displayView == null) {
      return Center(
        child: SizedBox(
          height: 100.0,
          width: 100.0,
          child: CircularProgressIndicator.adaptive(
            backgroundColor: Colors.white,
          ),
        ),
      );
    }

    final mainScreen = contentVaultValue.type == 1
        ? Container(
            color: Colors.black,
            child: SafeArea(
              bottom: false,
              child: contentVaultValue.displayView!,
            ),
          )
        : const SizedBox.shrink();

    return Stack(
      children: [
        contentVaultValue.type == 1 ? LoginScreen() : SplashScreen(),
        mainScreen,
      ],
    );
  }
}
