import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/drawer_selection_enum.dart';
import 'package:v3_climatica_app/core/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/core/widgets/drawer_widget.dart';

class MainLayoutWidget extends StatefulWidget {
  final String title;
  final bool isCenterTitle;
  final Widget child;
  final bool showDrawer;
  final Color? appBarColor;

  final DrawerSelection currentPath;

  const MainLayoutWidget({
    super.key,
    required this.title,
    required this.child,
    required this.currentPath,
    this.showDrawer = true,
    this.isCenterTitle = true,
    this.appBarColor,
  });

  @override
  State<MainLayoutWidget> createState() => _MainLayoutWidgetState();
}

class _MainLayoutWidgetState extends State<MainLayoutWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: widget.title,
        isCenterTitle: widget.isCenterTitle,
        showDrawer: widget.showDrawer,
        appBarColor: widget.appBarColor,
      ),
      drawer: widget.showDrawer
          ? DrawerWidget(currentPath: widget.currentPath)
          : null,
      body: widget.child,
    );
  }
}
