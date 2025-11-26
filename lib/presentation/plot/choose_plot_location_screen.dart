import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/utils/snackbar.dart';
import 'package:v3_climatica_app/core/widgets/main_layout_router_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/plot/add_plot_screen.dart';
import 'choose_plot_location_screen_provider.dart';

class ChoosePlotLocationScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  const ChoosePlotLocationScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChoosePlotLocationScreen> createState() =>
      _ChoosePlotLocationScreenState();
}

class _ChoosePlotLocationScreenState extends State<ChoosePlotLocationScreen> {
  bool _hasShownModal = false;
  final MapController _mapController = MapController();
  LatLng? _selectedPosition;

  final provider = locator<ChoosePlotLocationScreenProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getUserLocation();
    });
  }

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

  Future<void> _getUserLocation() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final LatLng? position = await provider.getUserLocation();

      if (!mounted) return;

      if (position != null) {
        _mapController.move(position, 15.0);
      }
    } catch (e) {
      if (!mounted) return;
      showSnackBar(
        context: context,
        message: l10n.unexpectedErrorOccurredTryAgainLater,
        snackBarColor: Colors.red,
      );
    }
  }

  void _showSuccessModal(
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
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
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
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainLayoutRouterWidget(),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  l10n.choosePlotSuccessModalContinueWithoutPlotButtonText,
                  style: const TextStyle(
                    color: Colors.orange,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;


    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  center: LatLng(13.0, -85.0),
                  zoom: 6.0,
                  minZoom: 3.0,
                  maxZoom: 18.0,
                  interactiveFlags:
                      InteractiveFlag.all & ~InteractiveFlag.rotate,
                  onTap: (tapPosition, point) {
                    if (provider.isLoadingLocation) return;

                    setState(() {
                      _selectedPosition = point;
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        sheetAnimationStyle: AnimationStyle(),
                        builder: (BuildContext context) {
                          return DraggableScrollableSheet(
                            initialChildSize: 0.2,
                            minChildSize: 0.1,
                            maxChildSize: 0.8,
                            expand: false,
                            builder:
                                (
                                  BuildContext context,
                                  ScrollController scrollController,
                                ) {
                                  return const AddPlotScreen();
                                },
                          );
                        },
                      );
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.climatica',
                  ),
                  MarkerLayer(
                    markers: [
                      if (provider.currentLocation != null)
                        Marker(
                          point: provider.currentLocation!,
                          width: 30,
                          height: 30,
                          anchorPos: AnchorPos.align(AnchorAlign.center),
                          builder: (context) => const Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 30,
                          ),
                        ),
                      if (_selectedPosition != null)
                        Marker(
                          point: _selectedPosition!,
                          width: 80,
                          height: 80,
                          anchorPos: AnchorPos.exactly(Anchor(40, 18)),
                          builder: (context) => const Icon(
                            Icons.location_on,
                            color: Colors.orange,
                            size: 50,
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton(
                  heroTag: "btnLocation",
                  onPressed: provider.isLoadingLocation
                      ? null
                      : _getUserLocation,
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.my_location),
                ),
              ),

              if (provider.isLoadingLocation)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.gettingYourCurrentLocation,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
