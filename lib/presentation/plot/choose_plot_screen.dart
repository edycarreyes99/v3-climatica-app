import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/main_layout_router_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/plot/add_plot_screen.dart';

class ChoosePlotScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  const ChoosePlotScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChoosePlotScreen> createState() => _ChoosePlotScreenState();
}

class _ChoosePlotScreenState extends State<ChoosePlotScreen> {
  bool _hasShownModal = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_hasShownModal && widget.chooseSuccessModal) {
      _hasShownModal = true;
      final l10n = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      final textTheme = theme.textTheme;

      Future.microtask(() {
        if (!mounted) return;
        _showSuccessModal(context, l10n, theme, textTheme);
      });
    }
  }

  _showSuccessModal(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    TextTheme textTheme,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppSvg.successIllustration),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Text(
                  l10n.choosePlotSuccessModalTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
              ),

              Text(
                l10n.choosePlotSuccessModalDescription,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: theme.primaryColor,
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ).copyWith(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showBottomSheet(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n.choosePlotSuccessModalAddPlotButtonText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 0),
                child: TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MainLayoutRouterWidget(),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(
                    l10n.choosePlotSuccessModalContinueWithoutPlotButtonText,
                    style: TextStyle(
                      color: Colors.orange,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBottomSheet(
    BuildContext context
  ) {
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: AnimationStyle(),
      builder: (BuildContext context) {
        return AddPlotScreen();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Choose plot map"));
  }
}
