import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/farm-selector/farm_selector_screen.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

class MeteoblueScreen extends StatefulWidget {
  const MeteoblueScreen({super.key});

  @override
  State<MeteoblueScreen> createState() => _MeteoblueScreenState();
}

class _MeteoblueScreenState extends State<MeteoblueScreen> {
  late WebViewController _controller;

  final provider = locator<MeteoblueProvider>();
  final mainProvider = locator<MainProvider>();
  final notif = locator<NotificationService>();

  int? _lastFarmIdLoaded;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    provider.addListener(_providerListener);
    mainProvider.addListener(_mainProviderListener);

    _loadFromSelectedFarm();
  }

  @override
  void dispose() {
    provider.reset();
    provider.removeListener(_providerListener);
    mainProvider.removeListener(_mainProviderListener);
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

  void _mainProviderListener() {
    final currentId = mainProvider.selectedFarm?.farmId;
    if (currentId == null) return;

    if (_lastFarmIdLoaded != currentId) {
      _loadFromSelectedFarm();
      setState(() {});
    }
  }

  Future<void> _loadFromSelectedFarm() async {
    final farm = mainProvider.selectedFarm;

    if (farm == null) {
      return;
    }

    _lastFarmIdLoaded = farm.farmId;

    final lat = farm.latitude;
    final lng = farm.longitude;

    provider.initializeWithCoords(lat: lat, lng: lng);
  }

  Future<void> _openFarmSelector() async {
    final selectedId = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => FarmSelectorScreen()));

    if (selectedId == null) return;

    mainProvider.setSelectedFarmId(selectedId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final farmName =
        (mainProvider.selectedFarm?.name.trim().isNotEmpty ?? false)
        ? mainProvider.selectedFarm!.name
        : l10n.meteoblueScreenTitle;

    return AnimatedBuilder(
      animation: Listenable.merge([provider, mainProvider]),
      builder: (context, _) {
        return AppPageWidget(
          showAppBar: true,
          appBarTitle: farmName,
          padding: EdgeInsets.zero,
          scroll: false,
          appBarActions: [
            IconButton(
              onPressed: _openFarmSelector,
              icon: const Icon(Icons.place_outlined),
              tooltip: l10n.farmScreenSelectorTitle,
            ),
          ],
          child: _buildBody(provider.status),
        );
      },
    );
  }

  Widget _buildBody(MeteoblueStatus status) {
    final farm = mainProvider.selectedFarm;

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
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
    ).push(MaterialPageRoute(builder: (_) => FarmScreen()));

    if (updated != null && updated) {
      await mainProvider.reloadFarms();
      await _loadFromSelectedFarm();
    }
  }
}
