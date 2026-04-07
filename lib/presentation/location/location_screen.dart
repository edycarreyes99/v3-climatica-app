import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/location/location_provider.dart';
import 'package:v3_climatica_app/presentation/location/models/location_result_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';

class LocationScreen extends StatefulWidget {
  /// Initial point to center the map and mark
  final LatLng? initialPoint;

  /// Callback to execute when the user accepts the selected location
  final void Function(LocationResultModel)? onAccept;

  const LocationScreen({super.key, this.initialPoint, this.onAccept});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final MapController _mapController = MapController();
  LatLng? _selectedPosition;

  final provider = locator<LocationProvider>();
  final notif = locator<NotificationService>();

  late final TextEditingController _searchController;
  late final FocusNode _searchFocus;
  String query = '';

  @override
  void initState() {
    super.initState();

    _searchFocus = FocusNode();
    _searchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchInitialData();
      if (!mounted) return;

      if (widget.initialPoint != null) {
        _selectedPosition = widget.initialPoint;
        provider.selectedLocation = widget.initialPoint;
        _mapController.move(widget.initialPoint!, 15.0);
        setState(() {});
        return;
      }

      await _getUserLocation();
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final LatLng? position = await provider.getUserLocation();
      if (!mounted) return;

      if (position != null) {
        _mapController.move(position, 15.0);
      }
    } catch (_) {
      if (!mounted) return;
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _selectDepartment(DepartmentModel selectedDepartment) {
    final target = LatLng(
      selectedDepartment.latitude,
      selectedDepartment.longitude,
    );

    _mapController.move(target, 10.0);
    FocusScope.of(context).unfocus();
    provider.selectedDepartment = selectedDepartment;
  }

  void _onAcceptWithValidation() {
    if (_selectedPosition == null) {
      notif.showValidationError(
        title: notif.l10n.notification,
        message: notif.l10n.locationPleaseSelectALocationOnTheMap,
      );
      return;
    }

    final result = LocationResultModel(
      position: _selectedPosition!,
      department: provider.selectedDepartment,
    );

    if (widget.onAccept != null) {
      widget.onAccept!(result);
    } else {
      Navigator.of(context).pop<LocationResultModel>(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          showAppBar: true,
          padding: EdgeInsets.zero,
          appBarTitle: l10n.locationScreenTitle,
          enableSearch: true,
          searchHintText: l10n.searchDepartmentHintInputText,
          searchController: _searchController,
          searchFocusNode: _searchFocus,
          onSearchChanged: (value) {
            setState(() => query = value);
            provider.filterDepartments(value);
          },
          onSearchClosed: () {
            setState(() {
              query = '';
              _searchController.clear();
            });
            provider.filterDepartments('');
            FocusScope.of(context).unfocus();
          },
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(13.0, -85.0),
                  initialZoom: 6.0,
                  minZoom: 3.0,
                  maxZoom: 18.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (tapPosition, point) {
                    if (provider.isLoading) return;

                    setState(() {
                      _selectedPosition = point;
                    });
                    provider.selectedLocation = point;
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
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.my_location,
                            color: theme.primaryColor,
                            size: 30,
                          ),
                        ),
                      if (_selectedPosition != null)
                        Marker(
                          point: _selectedPosition!,
                          width: 50,
                          height: 50,
                          alignment: Alignment.topCenter,
                          child: SvgPicture.asset(AppSvg.location),
                        ),
                    ],
                  ),
                ],
              ),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        if (!provider.isLoading &&
                            provider.filteredDepartments.isNotEmpty)
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: provider.filteredDepartments.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final department =
                                    provider.filteredDepartments[index];
                                return Material(
                                  color: Colors.white,
                                  elevation: 0,
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    onTap: () => _selectDepartment(department),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: theme.primaryColor.withAlpha(
                                            30,
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Center(
                                        child: Text(
                                          department.name,
                                          style: TextStyle(
                                            color: theme.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    child: ElevatedButton(
                      onPressed: _onAcceptWithValidation,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radius),
                        ),
                      ),
                      child: Text(l10n.acceptText),
                    ),
                  ),
                ),
              ),

              Positioned(
                right: 16,
                bottom: 12 + 54 + 16,
                child: FloatingActionButton(
                  heroTag: "btnLocation",
                  onPressed: provider.isLoading ? null : _getUserLocation,
                  backgroundColor: Colors.white,
                  foregroundColor: theme.primaryColor,
                  child: const Icon(Icons.my_location),
                ),
              ),

              if (provider.isLoading)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black.withAlpha(80),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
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
