import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/utils/snackbar.dart';
import 'package:v3_climatica_app/core/widgets/main_layout_router_widget.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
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
  final TextEditingController _searchDepartmentController =
      TextEditingController();
  LatLng? _selectedPosition;

  final provider = locator<ChoosePlotLocationScreenProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchDepartmentsData();
      _getUserLocation();
    });
  }

  @override
  void dispose() {
    _searchDepartmentController.dispose();
    super.dispose();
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

  void _selectDepartment(DepartmentModel dept) {
    final target = LatLng(dept.latitude, dept.longitude);
    _mapController.move(target, 10.0);
    FocusScope.of(context).unfocus();
  }

  void _openAddPlotModal(LatLng point) async {
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    setState(() {
      _selectedPosition = point;
    });

    final DraggableScrollableController sheetController =
        DraggableScrollableController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          controller: sheetController,
          initialChildSize: 0.15,
          minChildSize: 0.15,
          maxChildSize: 0.8,
          expand: false,
          snap: true,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),

              child: AddPlotScreen(
                scrollController: scrollController,
                sheetController: sheetController,
              ),
            );
          },
        );
      },
    );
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
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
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
                    _openAddPlotModal(point);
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
                          width: 50,
                          height: 50,
                          anchorPos: AnchorPos.align(AnchorAlign.top),
                          builder: (context) =>
                              SvgPicture.asset(AppSvg.location),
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
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchDepartmentController,
                            onChanged: (value) {
                              provider.filterDepartments(value);
                            },
                            decoration: InputDecoration(
                              hintText: l10n.searchDepartmentHintInputText,
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: Icon(
                                Icons.search,
                                color: theme.primaryColor,
                              ),
                              suffixIcon:
                                  _searchDepartmentController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: Colors.grey,
                                      ),
                                      onPressed: () {
                                        _searchDepartmentController.clear();
                                        provider.filterDepartments('');
                                        FocusScope.of(context).unfocus();
                                      },
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 15,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        if (!provider.isLoadingDepartments &&
                            provider.filteredDepartmentList.isNotEmpty)
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: provider.filteredDepartmentList.length,
                              separatorBuilder: (ctx, index) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final department =
                                    provider.filteredDepartmentList[index];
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
                                          color: theme.primaryColor.withOpacity(
                                            0.3,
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
                bottom: 16,
                right: 16,
                child: FloatingActionButton(
                  heroTag: "btnLocation",
                  onPressed: provider.isLoadingLocation
                      ? null
                      : _getUserLocation,
                  backgroundColor: Colors.white,
                  foregroundColor: theme.primaryColor,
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
