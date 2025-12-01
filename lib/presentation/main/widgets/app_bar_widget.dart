import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/alert/alert_screen.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBarWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mainProvider = locator<MainProvider>();

    final locale = Localizations.localeOf(context).toLanguageTag();
    final formattedDate = DateFormat.yMMMMEEEEd(locale).format(DateTime.now());

    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black),
      centerTitle: false,
      toolbarHeight: 60,
      titleSpacing: 0,
      title: Row(
        children: [
          Expanded(
            child: Text(
              l10n.welcomeWidgetText(mainProvider.userName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Text(
            formattedDate,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: SvgPicture.asset(AppIcons.alert, height: 24, width: 24),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlertScreen()),
            );
          },
        ),
      ],
    );
  }
}
