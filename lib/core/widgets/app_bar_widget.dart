import 'package:flutter/material.dart';

class AppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool isCenterTitle;
  final List<Widget>? actions;
  final bool isPopView;
  final bool showNotificationsIcon;

  const AppBarWidget({
    super.key,
    required this.title,
    this.isPopView = false,
    this.isCenterTitle = true,
    this.showNotificationsIcon = true,
    this.actions,
  });

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(56.0);
}

class _AppBarWidgetState extends State<AppBarWidget> {
  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  void _openDrawer() {
    Scaffold.of(context).openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        onPressed: widget.isPopView ? _safePop : _openDrawer,
        icon: Icon(widget.isPopView ? Icons.arrow_back : Icons.menu),
      ),
      title: Text(widget.title, style: TextStyle(fontWeight: FontWeight.bold)),
      actions: [
        IconButton(onPressed: () {}, icon: Icon(Icons.notifications_none)),
        ...widget.actions ?? [],
      ],
      centerTitle: widget.isCenterTitle,
    );
  }
}
