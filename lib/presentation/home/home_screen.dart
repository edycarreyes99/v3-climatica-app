import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

import 'package:v3_climatica_app/presentation/start/start_screen.dart';
import 'package:v3_climatica_app/presentation/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onTabChanged;

  const HomeScreen({super.key, this.onTabChanged});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final mainProvider = locator<MainProvider>();

  @override
  Widget build(BuildContext context) {
    final navItems = _buildNavItems(context);

    return AnimatedBuilder(
      animation: mainProvider,
      builder: (context, _) {
        final currentIndex = mainProvider.bottomNavigationSelection.index;

        return Scaffold(
          body: IndexedStack(
            index: mainProvider.currentIndex,
            children: [
              StartScreen(),
              ForecastScreen(),
              LibraryScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            items: navItems,
            currentIndex: currentIndex,
            onTap: (index) {
              mainProvider.updateBottomNavigationSelection(
                BottomNavigationEnum.values[index],
              );
              widget.onTabChanged?.call(index);
              mainProvider.setShowSearchButton(
                mainProvider.bottomNavigationSelection == BottomNavigationEnum.library,
              );
            },
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Theme.of(context).unselectedWidgetColor,
            showUnselectedLabels: true,
          ),
        );
      },
    );
  }

  List<BottomNavigationBarItem> _buildNavItems(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      BottomNavigationBarItem(
        icon: SvgPicture.asset(AppIcons.home, height: 24),
        activeIcon: _activeIconWithIndicator(AppIcons.home),
        label: l10n.mainScreenHomeTab,
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(AppIcons.forecast, height: 24),
        activeIcon: _activeIconWithIndicator(AppIcons.forecast),
        label: l10n.mainScreenForecastTab,
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(AppIcons.library, height: 24),
        activeIcon: _activeIconWithIndicator(AppIcons.library),
        label: l10n.mainScreenLibraryTab,
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(AppIcons.profile, height: 24),
        activeIcon: _activeIconWithIndicator(AppIcons.profile),
        label: l10n.mainScreenProfileTab,
      ),
    ];
  }

  Widget _activeIconWithIndicator(String assetPath) {
    final color = Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 3,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SvgPicture.asset(
          assetPath,
          height: 24,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ],
    );
  }
}
