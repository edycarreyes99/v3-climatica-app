import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class ChoosePlotScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  const ChoosePlotScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChoosePlotScreen> createState() => _ChoosePlotScreenState();
}

class _ChoosePlotScreenState extends State<ChoosePlotScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: IconButton(
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(AppSvg.successIllustration),
                    Text(l10n.choosePlotSuccessModalTitle),
                  ],
                ),
              );
            },
          );
        },
        icon: Icon(Icons.add),
      ),
    );
  }
}
