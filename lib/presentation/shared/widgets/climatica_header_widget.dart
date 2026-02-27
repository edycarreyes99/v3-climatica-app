import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class ClimaticaHeaderWidget extends StatelessWidget {
  const ClimaticaHeaderWidget({
    super.key,
    this.logoWidthFactor = 0.55,
    this.heightPadding = 28,
    this.bottomRadius = 32,
  });

  final double logoWidthFactor;
  final double heightPadding;
  final double bottomRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: heightPadding,
        bottom: heightPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.grayHeader,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(bottomRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gray,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: SvgPicture.asset(
          AppSvg.bannerApp,
          width: MediaQuery.of(context).size.width * logoWidthFactor,
        ),
      ),
    );
  }
}
