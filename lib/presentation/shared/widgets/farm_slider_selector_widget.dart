import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmSliderSelectorWidget extends StatefulWidget {
  const FarmSliderSelectorWidget({
    super.key,
    this.onSelected,
    this.height = 62,
    this.viewportFraction = 0.62,
    this.animateDuration = const Duration(milliseconds: 220),
  });

  final ValueChanged<int>? onSelected;

  final double height;
  final double viewportFraction;
  final Duration animateDuration;

  @override
  State<FarmSliderSelectorWidget> createState() =>
      _FarmSliderSelectorWithProviderState();
}

class _FarmSliderSelectorWithProviderState
    extends State<FarmSliderSelectorWidget> {
  final farmProvider = locator<FarmProvider>();

  PageController? _controller;
  int? _lastSelectedFarmId;

  @override
  void initState() {
    super.initState();
    farmProvider.addListener(_syncFromProvider);
    _initControllerFromProvider();
  }

  @override
  void dispose() {
    farmProvider.removeListener(_syncFromProvider);
    _controller?.dispose();
    super.dispose();
  }

  void _initControllerFromProvider() {
    final farms = farmProvider.farms;
    if (farms.isEmpty) return;

    final selectedId = farmProvider.selectedFarm?.farmId;
    final selectedIndex = _indexFromFarmId(selectedId) ?? 0;

    _lastSelectedFarmId = selectedId;

    _controller?.dispose();
    _controller = PageController(
      initialPage: selectedIndex,
      viewportFraction: widget.viewportFraction,
    );
  }

  void _syncFromProvider() {
    if (!mounted) return;

    final farms = farmProvider.farms;
    if (farms.isEmpty) return;

    final selectedId = farmProvider.selectedFarm?.farmId;

    if (_lastSelectedFarmId == selectedId) return;
    _lastSelectedFarmId = selectedId;

    final idx = _indexFromFarmId(selectedId);
    if (idx == null) return;

    final c = _controller;
    if (c != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!c.hasClients) return;

        c.animateToPage(
          idx,
          duration: widget.animateDuration,
          curve: Curves.easeOut,
        );
        setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  int? _indexFromFarmId(int? farmId) {
    if (farmId == null) return null;
    final idx = farmProvider.farms.indexWhere((f) => f.farmId == farmId);
    return idx >= 0 ? idx : null;
  }

  void _selectByTap(int index) {
    final farms = farmProvider.farms;
    if (index < 0 || index >= farms.length) return;

    final farm = farms[index];

    final currentSelectedId = farmProvider.selectedFarm?.farmId;

    if (currentSelectedId == farm.farmId) return;

    farmProvider.setSelectedFarmId(farm.farmId);

    widget.onSelected?.call(farm.farmId);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: farmProvider,
      builder: (_, __) {
        final farms = farmProvider.farms;
        if (farms.isEmpty) return const SizedBox.shrink();

        final controller =
            _controller ??
            PageController(viewportFraction: widget.viewportFraction);

        final selectedId = farmProvider.selectedFarm?.farmId;

        return SizedBox(
          height: widget.height + 8,
          child: PageView.builder(
            controller: controller,
            itemCount: farms.length,
            clipBehavior: Clip.none,
            onPageChanged: (index) {},

            itemBuilder: (context, index) {
              final farm = farms[index];

              final isSelected = farm.farmId == selectedId;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: _FarmPillCard(
                  farmName: farm.name,
                  department: farm.departmentName,
                  latitude: farm.latitude,
                  longitude: farm.longitude,
                  isSelected: isSelected,
                  onTap: () {
                    controller.animateToPage(
                      index,
                      duration: widget.animateDuration,
                      curve: Curves.easeOut,
                    );
                    _selectByTap(index);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _FarmPillCard extends StatelessWidget {
  const _FarmPillCard({
    required this.farmName,
    required this.department,
    required this.latitude,
    required this.longitude,
    required this.isSelected,
    required this.onTap,
  });

  final String farmName;
  final String? department;
  final double? latitude;
  final double? longitude;

  final bool isSelected;
  final VoidCallback onTap;

  String _coordsText() {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) return '';
    return '${lat.toStringAsFixed(5)} , ${lng.toStringAsFixed(5)}';
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).cardColor;

    final coords = _coordsText();

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        scale: isSelected ? 1.02 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withAlpha(55)
                  : Colors.black.withAlpha(08),
              width: isSelected ? 1.4 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(10),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(AppSvg.farm, width: 20, height: 20),
                  ),
                  const SizedBox(width: AppSpacing.xs),

                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          farmName.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMediumBold(),
                        ),
                        if (department?.trim().isNotEmpty ?? false) ...[
                          const SizedBox(height: 2),
                          Text(
                            department!.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall(),
                          ),
                        ] else if (coords.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            coords,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              Positioned(
                top: -2,
                right: -2,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: isSelected ? 1 : 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(12),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
