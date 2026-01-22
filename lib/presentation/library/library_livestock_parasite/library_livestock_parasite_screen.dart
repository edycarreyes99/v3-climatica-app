import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/main/widgets/app_bar_widget.dart';

class LibraryLivestockParasiteScreen extends StatefulWidget {
  final int parasiteLivestockId;

  const LibraryLivestockParasiteScreen({super.key, required this.parasiteLivestockId});

  @override
  State<LibraryLivestockParasiteScreen> createState() => _LibraryLivestockParasiteScreenState();
}

class _LibraryLivestockParasiteScreenState extends State<LibraryLivestockParasiteScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBarWidget(title: 'Parasite', showBackButton: true));
  }
}
