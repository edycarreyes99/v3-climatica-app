import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/profile_screen.dart';
import 'package:v3_climatica_app/presentation/start_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onTabChanged;

  const HomeScreen({Key? key, this.onTabChanged}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final GlobalKey<ProfileScreenState> _itemScreenKey =
      GlobalKey<ProfileScreenState>();
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<Widget> _buildPages() {
    final pages = <Widget>[
      StartScreen(key: _itemScreenKey),
      ProfileScreen(key: _itemScreenKey),
    ];

    return pages.map((e) => Center(child: e)).toList();
  }

  List<BottomNavigationBarItem> _buildNavItems() {
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.storefront),
        label: 'Items',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.shopping_bag_outlined),
        label: 'Profile',
      ),
    ];

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    final navItems = _buildNavItems();

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: navItems,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          widget.onTabChanged?.call(index);
        },
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).unselectedWidgetColor,
        showUnselectedLabels: true,
      ),
    );
  }
}
