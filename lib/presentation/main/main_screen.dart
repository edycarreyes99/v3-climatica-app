import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/enums/drawer_navigation_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locale_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/main/widgets/main_app_bar_widget.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/home/home_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  DrawerSelection _selected = DrawerSelection.home;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HomeScreenState> _homeScreenKey =
      GlobalKey<HomeScreenState>();

  final mainProvider = locator<MainProvider>();

  static const MethodChannel _platform = MethodChannel('android_app_retain');

  Future<void> minimizeApp() async {
    try {
      await _platform.invokeMethod('sendToBackground');
    } catch (_) {
    }
  }

  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(
          context,
        ).pop();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    mainProvider.updateBottomNavigationSelection(BottomNavigationEnum.home);
    mainProvider.loadInitialData();
  }

  Future<void> _handleBack() async {

    final scaffoldState = _scaffoldKey.currentState;
    if (scaffoldState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    if (Platform.isAndroid) {
      await minimizeApp();
    } else {
      return;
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
            key: _scaffoldKey,
            appBar: const MainAppBarWidget(),
            drawer: _buildDrawer(),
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

  Widget _buildDrawer() {
    final l10n = AppLocalizations.of(context)!;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Text(
              l10n.mainScreenMenuTitle,
              style: const TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(l10n.mainScreenMenuHome),
            selected: _selected == DrawerSelection.home,
            onTap: () {
              setState(() => _selected = DrawerSelection.home);
              _safePop();
            },
          ),

          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l10n.mainScreenMenuSync),
            onTap: () {
              _safePop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/sync', (route) => false);
              });
            },
          ),

          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.data_object),
              title: Text(l10n.mainScreenMenuDatabaseViewer),
              onTap: () {
                _safePop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  Navigator.of(context).pushNamed('/databaseviewer');
                });
              },
            ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.mainScreenMenuLogout),
            onTap: () async {
              final notif = locator<NotificationService>();
              final localeProvider = locator<LocaleProvider>();
              final l10n2 = notif.l10n;

              final confirmed = await notif.showConfirmDialog(
                title: l10n2.titlelogout,
                message: l10n2.confirmLogout,
                cancelText: l10n2.btnCancel,
                confirmText: l10n2.accept,
                onConfirm: () {},
              );

              if (confirmed == true) {
                final prefs = await AuthPreferences.getInstance();
                await prefs.clearSession();
                localeProvider.loadlocale();

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/phoneregistration',
                    (route) => false,
                  );
                });
              }
            },
          ),
        ],
      ),
    );
  }
}
