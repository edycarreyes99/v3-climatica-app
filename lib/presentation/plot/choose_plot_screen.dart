import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';

class ChoosePlotScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  const ChoosePlotScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChoosePlotScreen> createState() => _ChoosePlotScreenState();
}

class _ChoosePlotScreenState extends State<ChoosePlotScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSuccessModal();
    });
    super.initState();
  }

  _showSuccessModal() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppSvg.successIllustration),
              Text("")
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(onPressed: _showSuccessModal, icon: Icon(Icons.add)),
    );
  }
}
