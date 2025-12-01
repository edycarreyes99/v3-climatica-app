import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/presentation/shared/models/tool_item_model.dart';

ToolItem mapServiceToTool(String name, String nameKey) {
  switch (nameKey) {
    case "FORECAST":
      return ToolItem(
        title: name,
        iconPath: AppSvg.forecast,
        onTap: () {},
      );

    case "EARLY_ALERTS":
      return ToolItem(
        title: name,
        iconPath: AppSvg.earlyWarnings,
        onTap: () {},
      );

    case "SOWING_CALENDAR":
      return ToolItem(
        title: name,
        iconPath: AppSvg.sowingCalendar,
        onTap: () {},
      );

    case "LIBRARY":
      return ToolItem(
        title: name,
        iconPath: AppSvg.library,
        onTap: () {},
      );

    case "SOIL_DESCRIPTOR":
      return ToolItem(
        title: name,
        iconPath: AppSvg.descriptionSoil,
        onTap: () {},
      );

    case "CLIMATE_MAP":
      return ToolItem(
        title: name,
        iconPath: AppSvg.climaticaMap,
        onTap: () {},
      );

    case "RISK_SCORE":
      return ToolItem(
        title: name,
        iconPath: AppSvg.riskScore,
        onTap: () {},
      );

    default:
      return ToolItem(
        title: name,
        iconPath: AppSvg.bannerApp, // <-- si tienes uno
        onTap: () {},
      );
  }
}
