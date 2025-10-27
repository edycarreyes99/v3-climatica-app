import 'package:flutter/material.dart';
import 'package:v3_climatica_app/constants.dart';
import 'package:v3_climatica_app/presentation/home_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

enum DrawerSelection { home, shifts }

class _MainScreenState extends State<MainScreen> {
  DrawerSelection _selected = DrawerSelection.home;

  final GlobalKey<HomeScreenState> _homeScreenKey =
      GlobalKey<HomeScreenState>();
 
  int _homeTabIndex = 0;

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
  }

  @override
  void dispose() { 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selected == DrawerSelection.shifts ? 'Shifts' : 'Point of sale',
        ),
        actions: [],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: kPrimaryColor),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: Icon(Icons.home_outlined),
              title: Text('Home'),
              selected: _selected == DrawerSelection.home,
              onTap: () {
                setState(() { 
                  _selected = DrawerSelection.home;
                });
                _safePop();
              },
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Shifts'),
              selected: _selected == DrawerSelection.shifts,
              onTap: () {
                setState(() { 
                  _selected = DrawerSelection.shifts;
                });
                _safePop();
              },
            ),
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
            Divider(),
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
 
              },
            ),
          ],
        ),
      ),
      body: HomeScreen(
        key: _homeScreenKey,
        onTabChanged: (index) {
          setState(() {
            _homeTabIndex = index;
          });
        },
      ),
    );
  }
}
