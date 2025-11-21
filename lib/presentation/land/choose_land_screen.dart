import 'package:flutter/material.dart';

class ChooseLandScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  const ChooseLandScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChooseLandScreen> createState() => _ChooseLandScreenState();
}

class _ChooseLandScreenState extends State<ChooseLandScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Choose Land in map'));
  }
}
