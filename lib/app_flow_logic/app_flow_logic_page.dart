import 'dart:async';
import 'package:content_planner_plus/screens/auth_screen/login_screen.dart';
import 'package:content_planner_plus/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_flow_logic_state.dart';

class AppFlowLogicFormPage extends ConsumerStatefulWidget {
  const AppFlowLogicFormPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AppFlowLogicFormPage> createState() =>
      _AppFlowLogicFormPageState();
}

class _AppFlowLogicFormPageState extends ConsumerState<AppFlowLogicFormPage> {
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
        final appFlowLogicValue = ref.watch(appFlowLogicProvider);
        debugPrint('buildContent for backProvidr called');
        return FutureBuilder(
          future: appFlowLogicValue.canShow
              ? Future.value()
              : ref.read(appFlowLogicProvider.notifier).checkForUpdates(),
          builder: (context, snapshot) {
            return getContent(appFlowLogicValue);
          },
        );
      },
    );
  }

  Widget getContent(AppFlowLogicState appFlowLogicValue) {
    if (appFlowLogicValue.displayView == null) {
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

    mainScreen = appFlowLogicValue.type == 1
        ? Container(
            color: Colors.black,
            child: SafeArea(
              bottom: false,
              child: appFlowLogicValue.displayView!,
            ),
          )
        : const SizedBox.shrink();

    return Stack(
      children: [
        appFlowLogicValue.type == 1 ? LoginScreen() : SplashScreen(),
        //splash screen when webview is closed
        mainScreen!, //webview
      ],
    );
  }
}

// Alternative: Using ConsumerWidget (stateless approach)
class AppFlowLogicFormPageStateless extends ConsumerWidget {
  const AppFlowLogicFormPageStateless({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appFlowLogicValue = ref.watch(appFlowLogicProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: appFlowLogicValue.canShow
            ? Future.value()
            : ref.read(appFlowLogicProvider.notifier).checkForUpdates(),
        builder: (context, snapshot) {
          return _buildUpUI(appFlowLogicValue);
        },
      ),
    );
  }

  Widget _buildUpUI(AppFlowLogicState appFlowLogicValue) {
    if (appFlowLogicValue.displayView == null) {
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

    final mainScreen = appFlowLogicValue.type == 1
        ? Container(
            color: Colors.black,
            child: SafeArea(
              bottom: false,
              child: appFlowLogicValue.displayView!,
            ),
          )
        : const SizedBox.shrink();

    return Stack(
      children: [
        appFlowLogicValue.type == 1 ? LoginScreen() : SplashScreen(),
        mainScreen,
      ],
    );
  }
}
