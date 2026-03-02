import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';

class MeteoblueScreen extends StatefulWidget {
  const MeteoblueScreen({super.key});

  @override
  State<MeteoblueScreen> createState() => _MeteoblueScreenState();
}

class _MeteoblueScreenState extends State<MeteoblueScreen> {
  late WebViewController _controller;

  final provider = locator<MeteoblueProvider>();
  final farmProvider = locator<FarmProvider>();
  final notif = locator<NotificationService>();

  int? _lastFarmIdLoaded;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    provider.addListener(_providerListener);
    farmProvider.addListener(_farmProviderListener);

    _loadFromSelectedFarm();
  }

  @override
  void dispose() {
    provider.reset();
    provider.removeListener(_providerListener);
    farmProvider.removeListener(_farmProviderListener);
    super.dispose();
  }

  void _providerListener() async {
    final l10n = notif.l10n;
    if (!mounted) return;

    switch (provider.status) {
      case MeteoblueStatus.loading:
        break;

      case MeteoblueStatus.loaded:
        _controller.loadHtmlString(provider.html!);
        setState(() {});
        break;

      case MeteoblueStatus.noInternet:
        await notif.showValidationError(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          button: l10n.accept,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      case MeteoblueStatus.error:
        await notif.showValidationError(
          title: l10n.webViewErrorModalTitle,
          message: l10n.webViewErrorModalMessage,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      default:
        break;
    }
  }

  void _farmProviderListener() {
    final currentId = farmProvider.selectedFarm?.farmId;
    if (currentId == null) return;

    if (_lastFarmIdLoaded != currentId) {
      _loadFromSelectedFarm();
      setState(() {});
    }
  }

  Future<void> _loadFromSelectedFarm() async {
    final farm = farmProvider.selectedFarm;
    if (farm == null) return;

    _lastFarmIdLoaded = farm.farmId;

    final lat = farm.latitude;
    final lng = farm.longitude;

    provider.initializeWithCoords(lat: lat, lng: lng);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final selected = farmProvider.selectedFarm;
    final farmName = (selected?.name.trim().isNotEmpty ?? false)
        ? selected!.name
        : l10n.meteoblueScreenTitle;

    return AnimatedBuilder(
      animation: Listenable.merge([provider, farmProvider]),
      builder: (context, _) {
        final hasFarm = farmProvider.selectedFarm != null;

        return AppPageWidget(
          showAppBar: true,
          appBarTitle: farmName,
          padding: EdgeInsets.zero,
          scroll: false,
          appBarActions: [],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasFarm) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: FarmSliderSelectorWidget(
                    onSelected: (_) async {
                      await _loadFromSelectedFarm();
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              Expanded(child: _buildBody(provider.status)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(MeteoblueStatus status) {
    final farm = farmProvider.selectedFarm;

    if (farm == null) {
      final l10n = AppLocalizations.of(context)!;

      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppSvg.successIllustration),
              SizedBox(height: AppSpacing.md),
              Text(
                l10n.meteoblueScreenNoFarmTitle,
                style: AppTextStyles.bodyLargeBold(),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                l10n.meteoblueScreenNoFarmMessage,
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg),
              SizedBox(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () => _goToFarmScreen(context),
                  child: Text(l10n.forecastScreenAddFarmButton),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (status == MeteoblueStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (status == MeteoblueStatus.loaded) {
      return WebViewWidget(controller: _controller);
    }

    return const SizedBox();
  }

  Future<void> _goToFarmScreen(BuildContext context) async {
    final updated = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => FarmFormScreen()));

    if (updated == true) {
      await farmProvider.reloadFarms();
      await _loadFromSelectedFarm();
    }
  }
}
