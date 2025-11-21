import 'package:flutter/material.dart';

class MainLayoutRouterWidget extends StatefulWidget {
  const MainLayoutRouterWidget({super.key});

  @override
  State<MainLayoutRouterWidget> createState() => _MainLayoutRouterWidgetState();
}

class _MainLayoutRouterWidgetState extends State<MainLayoutRouterWidget> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacementNamed(context, "/main/home");
    });

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
