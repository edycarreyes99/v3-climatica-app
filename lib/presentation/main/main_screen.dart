import 'package:flutter/material.dart';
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
import 'package:flutter/foundation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  DrawerSelection  _selected = DrawerSelection.home;

  final GlobalKey<HomeScreenState> _homeScreenKey =
      GlobalKey<HomeScreenState>();
  final mainProvider = locator<MainProvider>();

  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    mainProvider.updateBottomNavigationSelection(BottomNavigationEnum.home);
    mainProvider.loadInitialData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: mainProvider,
      builder: (context, _) {
        if (mainProvider.status == LoadingStatusEnum.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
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
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),

          // HOME
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(l10n.mainScreenMenuHome),
            selected: _selected == DrawerSelection.home,
            onTap: () {
              setState(() {
                _selected = DrawerSelection.home;
              });
              _safePop();
            },
          ),

          // SYNC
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

          // DATABASE VIEWER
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

          // LOGOUT
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.mainScreenMenuLogout),
            onTap: () async {
              final notif = locator<NotificationService>();
              final localeProvider = locator<LocaleProvider>();
              final l10n = notif.l10n;

              final confirmed = await notif.showConfirmDialog(
                title: l10n.titlelogout,
                message: l10n.confirmLogout,
                cancelText: l10n.btnCancel,
                confirmText: l10n.accept,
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
