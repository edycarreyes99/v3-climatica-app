import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/main_layout_router_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/plot/add_plot_screen.dart';

class ChoosePlotScreen extends StatefulWidget {
  final bool chooseSuccessModal;

  ChoosePlotScreen({super.key, required this.chooseSuccessModal});

  @override
  State<ChoosePlotScreen> createState() => _ChoosePlotScreenState();
}

class _ChoosePlotScreenState extends State<ChoosePlotScreen> {
  bool _hasShownModal = false;
  final MapController _mapController = MapController();
  LatLng? _selectedPosition;
  LatLng? _currentLocation;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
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
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition();

      if (!mounted) return;
      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
      _currentLocation = LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint("Error GPS: $e");
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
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
                padding: EdgeInsets.symmetric(vertical: 15),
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
                padding: EdgeInsets.only(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      padding: EdgeInsets.symmetric(vertical: 14),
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
                    MaterialPageRoute(builder: (_) => MainLayoutRouterWidget()),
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
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
              interactiveFlags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              onTap: (tapPosition, point) {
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
                              return AddPlotScreen();
                            },
                      );
                    },
                  );
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.climatica',
              ),
              MarkerLayer(
                markers: [
                  if (_currentLocation != null)
                    Marker(
                      point: _currentLocation!,
                      width: 30,
                      height: 30,
                      anchorPos: AnchorPos.align(AnchorAlign.center),
                      builder: (context) =>
                          Icon(Icons.my_location, color: Colors.blue, size: 30),
                    ),

                  if (_selectedPosition != null)
                    Marker(
                      point: _selectedPosition!,
                      width: 80,
                      height: 80,
                      anchorPos: AnchorPos.exactly(Anchor(40, 18)),
                      builder: (context) =>
                          Icon(Icons.location_on, color: Colors.red, size: 50),
                    ),
                ],
              ),
            ],
          ),
          if (_isLoadingLocation)
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      l10n.gettingYourCurrentLocation,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        heroTag: "btnLocation",
        onPressed: _getUserLocation,
        backgroundColor: Colors.white,
        foregroundColor: Theme.of(context).primaryColor,
        child: Icon(Icons.my_location),
      ),
    );
  }
}
