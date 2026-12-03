import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MikoAvatar extends StatelessWidget {
  final double size;
  final double radius;

  const MikoAvatar({super.key, this.size = 40, this.radius = 999});

  @override
  Widget build(BuildContext context) {
    final borderColor = AppTheme.isDark(context)
        ? AppColors.iceCyan.withAlpha(140)
        : AppColors.primary.withAlpha(120);

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1.8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/images/miko_chan.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, _, _) => Container(
            width: size,
            height: size,
            color: AppColors.midnightNavy,
            alignment: Alignment.center,
            child: Icon(
              Icons.smart_toy_rounded,
              color: AppColors.iceCyan,
              size: size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
