import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Top bar on Home featuring brand mark, notifications button, and avatar.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onNotificationTap,
    required this.onAvatarTap,
  });

  final VoidCallback onNotificationTap;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.black,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.storefront_rounded,
            size: 20,
            color: AppColors.white,
          ),
        ),
        KSizedBox.w12,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Curated essentials',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const Spacer(),
        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          showBadge: true,
          onTap: onNotificationTap,
          tooltip: 'Notifications',
        ),
        KSizedBox.w12,
        GestureDetector(
          onTap: onAvatarTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.face_3_rounded,
              size: 24,
              color: AppColors.black,
            ),
          ),
        ),
      ],
    );
  }
}
