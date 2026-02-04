import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/locale_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileSettingsList extends StatelessWidget {
  final VoidCallback onNotifications;
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;

  const ProfileSettingsList({
    super.key,
    required this.onNotifications,
    required this.onPrivacy,
    required this.onTerms,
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
    return FutureBuilder<AuthPreferences>(
      future: AuthPreferences.getInstance(),
      builder: (context, snap) {
        final prefs = snap.data;

        // ✅ Ajusta esto a tu regla real:
        // demoMode = prefs?.getIsGlobalAPP() == true;  (o al revés, según tu lógica)
        final demoMode = (prefs?.getIsGlobalAPP() == true);

        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(AppDimens.radius),
          ),
          child: Column(
            children: [
              _item(
                icon: Icons.settings_outlined,
                title: 'Configurar notificaciones',
                onTap: onNotifications,
              ),
              const Divider(height: 1),

              _item(
                icon: Icons.privacy_tip_outlined,
                title: 'Política y privacidad',
                onTap: onPrivacy,
              ),
              const Divider(height: 1),

              _item(
                icon: Icons.description_outlined,
                title: 'Términos y condiciones',
                onTap: onTerms,
              ),

              // ✅ Visualizador (solo demo o debug)
              if (kDebugMode || demoMode) ...[
                const Divider(height: 1),
                _item(
                  icon: Icons.data_object,
                  title: 'Visualizador',
                  onTap: () =>
                      Navigator.of(context).pushNamed('/databaseviewer'),
                ),
              ],

              // ✅ Logout SIEMPRE AL FINAL
              const Divider(height: 1),
              _item(
                icon: Icons.logout,
                title: 'Cerrar sesión',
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
