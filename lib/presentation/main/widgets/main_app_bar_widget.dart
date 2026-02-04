import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/alert/alert_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class MainAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;

  const MainAppBarWidget({super.key, this.title});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  String _formattedDate(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.yMMMMEEEEd(locale).format(DateTime.now());
  }

  String _titleForTab(AppLocalizations l10n, BottomNavigationEnum tab) {
    switch (tab) {
      case BottomNavigationEnum.home:
        return l10n.mainScreenHomeTab;
      case BottomNavigationEnum.forecast:
        return l10n.mainScreenForecastTab;
      case BottomNavigationEnum.library:
        return l10n.mainScreenLibraryTab;
      case BottomNavigationEnum.profile:
        return l10n.mainScreenProfileTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainProvider = locator<MainProvider>();
    final userProvider = locator<UserProvider>();


    return AnimatedBuilder(
      animation: mainProvider,
      builder: (_, __) {
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);

        final isHome =
            mainProvider.bottomNavigationSelection == BottomNavigationEnum.home;

        final resolvedTitle = (title != null && title!.trim().isNotEmpty)
            ? title!.trim()
            : _titleForTab(l10n, mainProvider.bottomNavigationSelection);

        return AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 60,
          titleSpacing: 0,
          automaticallyImplyLeading: false,
          leading: isHome ? _buildMenuButton(context) : null,
          centerTitle: !isHome,
          title: isHome
              ? _buildHomeTitle(
                  theme,
                  l10n,
                  userProvider.userName,
                  _formattedDate(context),
                )
              : mainProvider.showSearchBar
              ? _buildSearchTitle(context, mainProvider)
              : Text(resolvedTitle, style: AppTextStyles.titleLarge()),
          actions: _buildActions(context, mainProvider, isHome),
        );
      },
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
    );
  }

  Widget _buildHomeTitle(
    ThemeData theme,
    AppLocalizations l10n,
    String userName,
    String formattedDate,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.welcomeWidgetText(''),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium(),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          formattedDate,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium(),
        ),
      ],
    );
  }

  Widget _buildSearchTitle(BuildContext context, MainProvider mainProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      child: SearchBarFloatingWidget(
        focusNode: mainProvider.searchFocusNode,
        hintText: mainProvider.searchBarHintText,
        controller: mainProvider.searchBarController,
        onChanged: (_) {},
        onClose: () {
          mainProvider.setShowSearchBar(false);
          FocusScope.of(context).unfocus();
        },
      ),
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    MainProvider mainProvider,
    bool isHome,
  ) {
    if (mainProvider.showSearchBar) return const [];

    return [
      if (!isHome && mainProvider.showSearchButton)
        IconButton(
          onPressed: () => mainProvider.setShowSearchBar(true),
          icon: const Icon(Icons.search),
        ),

      IconButton(
        padding: isHome ? const EdgeInsets.only(right: 8.0) : EdgeInsets.zero,
        icon: SvgPicture.asset(AppIcons.alert, height: 24, width: 24),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AlertScreen()),
        ),
      ),
    ];
  }
}
