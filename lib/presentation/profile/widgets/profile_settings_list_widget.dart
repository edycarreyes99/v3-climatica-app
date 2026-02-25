import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/locale_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileSettingsList extends StatelessWidget {
  final VoidCallback onNotifications;
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;
  final VoidCallback onUpdatePhone;

  const ProfileSettingsList({
    super.key,
    required this.onNotifications,
    required this.onPrivacy,
    required this.onTerms,
    required this.onUpdatePhone,
  });

  Future<void> _logout(BuildContext context) async {
    final notif = locator<NotificationService>();
    final localeProvider = locator<LocaleProvider>();
    final l10n = notif.l10n;

    final confirmed = await notif.showConfirmDialog(
      title: l10n.titlelogout,
      message: l10n.confirmLogout,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
      onConfirm: () {},
    );

    if (confirmed == true) {
      final prefs = await AuthPreferences.getInstance();
      await prefs.clearSession();
      localeProvider.loadlocale();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/phoneregistration', (route) => false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<AuthPreferences>(
      future: AuthPreferences.getInstance(),
      builder: (context, snap) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(AppDimens.radius),
          ),
          child: Column(
            children: [
              _item(
                icon: Icons.settings_outlined,
                title: l10n.profileScreenSettingsNotifications,
                onTap: onNotifications,
              ),
              const Divider(height: 1),

              _item(
                icon: Icons.phone_outlined,
                title: l10n.profileUpdatePhoneNumberScreenTitle,
                onTap: onUpdatePhone,
              ),
              const Divider(height: 1),

              _item(
                icon: Icons.privacy_tip_outlined,
                title: l10n.profileScreenSettingsPrivacy,
                onTap: onPrivacy,
              ),
              const Divider(height: 1),

              _item(
                icon: Icons.description_outlined,
                title: l10n.profileScreenSettingsTerms,
                onTap: onTerms,
              ),

              if (kDebugMode) ...[
                const Divider(height: 1),
                _item(
                  icon: Icons.data_object,
                  title: l10n.profileScreenSettingsViewer,
                  onTap: () =>
                      Navigator.of(context).pushNamed('/databaseviewer'),
                ),
              ],
              const Divider(height: 1),
              _item(
                icon: Icons.logout,
                title: l10n.profileScreenSettingsLogout,
                danger: true,
                onTap: () => _logout(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: danger ? AppColors.error : AppColors.primary),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium().copyWith(
          color: danger ? AppColors.error : null,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: danger ? AppColors.error : AppColors.muted,
      ),
      onTap: onTap,
    );
  }
}
