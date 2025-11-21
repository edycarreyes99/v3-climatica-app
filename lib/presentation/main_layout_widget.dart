import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/drawer_selection_enum.dart';
import 'package:v3_climatica_app/core/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/core/widgets/drawer_widget.dart';

class MainLayoutWidget extends StatefulWidget {
  final String title;
  final Widget child;

  final DrawerSelection currentPath;

  const MainLayoutWidget({
    super.key,
    required this.title,
    required this.child,
    required this.currentPath,
  });

  @override
  State<MainLayoutWidget> createState() => _MainLayoutWidgetState();
}

class _MainLayoutWidgetState extends State<MainLayoutWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: widget.title, isCenterTitle: true,),
      drawer: DrawerWidget(currentPath: widget.currentPath),
      body: widget.child,
    );
  }
}
