import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmSliderSelectorWidget extends StatefulWidget {
  const FarmSliderSelectorWidget({
    super.key,
    required this.farms,
    required this.selectedFarmId,
    required this.onChanged,
    this.height = 62,
    this.viewportFraction = 0.62,
  });

  final List<FarmModel> farms;
  final int? selectedFarmId;
  final ValueChanged<FarmModel> onChanged;

  final double height;
  final double viewportFraction;

  @override
  State<FarmSliderSelectorWidget> createState() =>
      _FarmSliderSelectorWidgetState();
}

class _FarmSliderSelectorWidgetState extends State<FarmSliderSelectorWidget> {
  PageController? _controller;
  int _currentIndex = 0;
  int? _lastNotifiedFarmId;

  @override
  void initState() {
    super.initState();
    _recreateControllerFromSelection();
  }

  @override
  void didUpdateWidget(covariant FarmSliderSelectorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Si cambia la lista o el seleccionado externo, re-sync del PageView
    final farmsChanged = oldWidget.farms.length != widget.farms.length;
    final selectionChanged = oldWidget.selectedFarmId != widget.selectedFarmId;

    if (farmsChanged || selectionChanged) {
      _recreateControllerFromSelection(animate: true);
    }
  }

  void _recreateControllerFromSelection({bool animate = false}) {
    if (widget.farms.isEmpty) return;

    final selectedIndex = _indexFromFarmId(widget.selectedFarmId) ?? 0;
    _currentIndex = selectedIndex;

    // recrea controller solo si no existe o cambió index
    _controller?.dispose();
    _controller = PageController(
      initialPage: selectedIndex,
      viewportFraction: widget.viewportFraction,
    );

    if (animate && _controller!.hasClients) {
      _controller!.animateToPage(
        selectedIndex,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  int? _indexFromFarmId(int? farmId) {
    if (farmId == null) return null;
    final idx = widget.farms.indexWhere((f) => f.farmId == farmId);
    return idx >= 0 ? idx : null;
  }

  void _notifyChanged(int index) {
    if (index < 0 || index >= widget.farms.length) return;

    final farm = widget.farms[index];
    if (_lastNotifiedFarmId == farm.farmId) return;

    _lastNotifiedFarmId = farm.farmId;
    widget.onChanged(farm);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.farms.isEmpty) return const SizedBox.shrink();
    final controller = _controller ?? PageController(viewportFraction: 0.62);

    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: controller,
        itemCount: widget.farms.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
          _notifyChanged(index); // ✅ callback en swipe
        },
        itemBuilder: (context, index) {
          final farm = widget.farms[index];
          final isSelected = index == _currentIndex;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _FarmPillCard(
              farmName: farm.name,
              isSelected: isSelected,
              onTap: () {
                // ✅ callback en tap + animación
                controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                );
                setState(() => _currentIndex = index);
                _notifyChanged(index);
              },
            ),
          );
        },
      ),
    );
  }
}

class _FarmPillCard extends StatelessWidget {
  const _FarmPillCard({
    required this.farmName,
    required this.isSelected,
    required this.onTap,
  });

  final String farmName;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).cardColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),

          // borde sutil + borde activo
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withOpacity(0.65)
                : Colors.black.withOpacity(0.06),
            width: isSelected ? 1.2 : 1,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isSelected ? 0.14 : 0.10),
              blurRadius: isSelected ? 22 : 18,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(AppSvg.farm, width: 20, height: 20),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                farmName.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMediumBold().copyWith(
                  color: isSelected ? AppColors.primary : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
