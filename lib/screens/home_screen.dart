import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onTabChanged;

  const HomeScreen({Key? key, this.onTabChanged}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Widget> _buildPages() {
    final pages = <Widget>[
      // ItemScreen(key: _itemScreenKey, scannedData: _scannedData),
      // OrderScreen(
      //   key: _orderScreenKey,
      //   onTabChanged: (index) {
      //     setState(() {
      //       _currentIndex = _isRestaurant ? 1 : 0;
      //       widget.onTabChanged?.call(_currentIndex);
      //     });
      //   },
      // ),
      // CashFlowScreen(key: _cashFlowScreenKey),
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
        label: 'Orders',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.paid_outlined),
        label: 'Cash Flow',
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
