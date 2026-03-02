import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
import 'package:v3_climatica_app/presentation/main/widgets/main_app_bar_widget.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/home/home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  final GlobalKey<HomeScreenState> _homeScreenKey =
      GlobalKey<HomeScreenState>();

  final mainProvider = locator<MainProvider>(); // loading/data general
  final navProvider = locator<NavigationProvider>(); // bottom nav

  static const MethodChannel _platform = MethodChannel('android_app_retain');

  Future<void> minimizeApp() async {
    try {
      await _platform.invokeMethod('sendToBackground');
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();

    locator<AppBootstrapper>().refreshMainData();
    navProvider.setSelection(BottomNavigationEnum.home);
  }

  Future<void> _handleBack() async {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    if (navProvider.selection != BottomNavigationEnum.home) {
      navProvider.setSelection(BottomNavigationEnum.home);
      return;
    }

    if (Platform.isAndroid) {
      await minimizeApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await _handleBack();
      },
      child: AnimatedBuilder(
        animation: mainProvider,
        builder: (context, _) {
          if (mainProvider.status == LoadingStatusEnum.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            appBar: const MainAppBarWidget(),
            body: HomeScreen(
              key: _homeScreenKey,
              onTabChanged: (index) {
                setState(() {});
              },
            ),
          );
        },
      ),
    );
  }
}
