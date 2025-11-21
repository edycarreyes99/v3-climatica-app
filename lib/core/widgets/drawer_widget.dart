import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/drawer_selection_enum.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/shared_preferences.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class DrawerWidget extends StatefulWidget {
  final DrawerSelection currentPath;

  const DrawerWidget({super.key, required this.currentPath});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Text(
              'Menu',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),

          // Home
          ListTile(
            leading: Icon(Icons.home_outlined),
            title: Text('Home'),
            selected: widget.currentPath == DrawerSelection.home,
            onTap: () {
              if (widget.currentPath == DrawerSelection.home) {
                _safePop();
              } else {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/main/home', (route) => false);
                });
              }
            },
          ),

          // Sync
          ListTile(
            leading: Icon(Icons.sync),
            title: Text('Sync'),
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

          // Database Viewer only in debug mode
          if (kDebugMode)
            ListTile(
              leading: Icon(Icons.data_object),
              selected: widget.currentPath == DrawerSelection.databaseViewer,
              title: Text('Database Viewer'),
              onTap: () {
                if (widget.currentPath == DrawerSelection.databaseViewer) {
                  _safePop();
                } else {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/main/databaseViewer',
                      (route) => false,
                    );
                  });
                }
              },
            ),

          Divider(),

          // Logout
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Logout'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text('Confirm'),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                final prefs = await AuthPreferences.getInstance();
                await prefs.clearSession();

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
