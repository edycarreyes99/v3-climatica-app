import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/alert/alert_screen.dart';
import 'package:v3_climatica_app/presentation/library_search/library_search_screen.dart';
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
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
    final navProvider = locator<NavigationProvider>();
    final userProvider = locator<UserProvider>();

    return AnimatedBuilder(
      animation: Listenable.merge([navProvider, userProvider]),
      builder: (_, __) {
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);

        final tab = navProvider.selection;

        final isHome = tab == BottomNavigationEnum.home;
        final isForecast = tab == BottomNavigationEnum.forecast;

        final resolvedTitle = (title != null && title!.trim().isNotEmpty)
            ? title!.trim()
            : _titleForTab(l10n, tab);

        return AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 60,
          titleSpacing: 0,
          automaticallyImplyLeading: false,
          leading: null,
          centerTitle: !isHome,
          title: isHome
              ? _buildHomeTitle(
                  theme,
                  l10n,
                  userProvider.userName,
                  _formattedDate(context),
                )
              : Text(resolvedTitle, style: AppTextStyles.titleLarge()),
          actions: _buildActions(context, isHome, isForecast),
        );
      },
    );
  }

  Widget _buildHomeTitle(
    ThemeData theme,
    AppLocalizations l10n,
    String userName,
    String formattedDate,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.welcomeWidgetText(userName),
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
      ),
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    bool isHome,
    bool isForecast,
  ) {
    return [
      if (!isForecast) ...[
        IconButton(
          padding: isHome ? const EdgeInsets.only(right: 8.0) : EdgeInsets.zero,
          icon: const Icon(Icons.search),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LibrarySearchScreen()),
          ),
        ),
      ],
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
