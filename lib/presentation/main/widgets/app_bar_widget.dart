import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/alert/alert_screen.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';

class AppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;

  const AppBarWidget({super.key, this.title, this.showBackButton = false});

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(60);
}

class _AppBarWidgetState extends State<AppBarWidget> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mainProvider = locator<MainProvider>();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formattedDate = DateFormat.yMMMMEEEEd(locale).format(DateTime.now());
    final theme = Theme.of(context);

    Widget buildAppBarTitle() {
      String title = widget.title ?? '';
      if (title.isEmpty) {
        switch (mainProvider.bottomNavigationSelection) {
          case BottomNavigationEnum.home:
            title = l10n.mainScreenHomeTab;
            break;
          case BottomNavigationEnum.forecast:
            title = l10n.mainScreenForecastTab;
            break;
          case BottomNavigationEnum.library:
            title = l10n.mainScreenLibraryTab;
            break;
          case BottomNavigationEnum.profile:
            title = l10n.mainScreenProfileTab;
            break;
        }
      }
      return Text(title);
    }

    return AnimatedBuilder(
      animation: mainProvider,
      builder: (context, _) {
        final isHomeScreen = mainProvider.bottomNavigationSelection == BottomNavigationEnum.home;

        return AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: !isHomeScreen,
          toolbarHeight: 60,
          automaticallyImplyLeading: false,

          leadingWidth: isHomeScreen ? 52 : (widget.showBackButton ? 56 : 0),
          leading: isHomeScreen
              ? Builder(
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
                )
              : widget.showBackButton && !mainProvider.showSearchBar
              ? IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.adaptive.arrow_back),
                )
              : null,

          titleSpacing: 0,
          title: isHomeScreen
              ? Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.welcomeWidgetText(mainProvider.userName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formattedDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                )
              : mainProvider.showSearchBar
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                  child: SearchBarFloatingWidget(
                    focusNode: mainProvider.searchFocusNode,
                    hintText: mainProvider.searchBarHintText,
                    controller: mainProvider.searchBarController,
                    onChanged: (value) {},
                    onClose: () {
                      mainProvider.setShowSearchBar(false);
                      FocusScope.of(context).unfocus();
                    },
                  ),
                )
              : buildAppBarTitle(),

          actions: mainProvider.showSearchBar
              ? []
              : [
                  if (mainProvider.showSearchButton)
                    IconButton(
                      onPressed: () => mainProvider.setShowSearchBar(true),
                      icon: const Icon(Icons.search),
                    ),
                  IconButton(
                    padding: isHomeScreen ? const EdgeInsets.only(right: 8.0) : EdgeInsets.zero,
                    icon: SvgPicture.asset(AppIcons.alert, height: 24, width: 24),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AlertScreen()),
                    ),
                  ),
                ],
        );
      },
    );
  }
}
