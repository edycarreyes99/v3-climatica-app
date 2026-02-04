import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class DrawerUserCardWidget extends StatelessWidget {
  final VoidCallback? onTap;

  const DrawerUserCardWidget({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final userProvider = locator<UserProvider>();

    return AnimatedBuilder(
      animation: userProvider,
      builder: (_, __) {
        final user = userProvider.currentUser;

        final fullName =
            '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
        final hasName = fullName.isNotEmpty;

        final imageUrl = user?.profileImageUrl;
        final hasImage = imageUrl != null && imageUrl.startsWith('http');

        return InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppDimens.radius),
                bottomRight: Radius.circular(AppDimens.radius),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  backgroundImage: hasImage
                      ? CachedNetworkImageProvider(imageUrl)
                      : null,
                  child: !hasImage
                      ? const Icon(Icons.person,
                          color: AppColors.gray, size: 36)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person,
                              size: 16, color: Colors.white70),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hasName ? fullName : '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium()
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.local_phone_rounded,
                              size: 16, color: Colors.white70),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              user?.phoneNumber ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium()
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
