import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MikoAvatar extends StatelessWidget {
  final double size;
  final double radius;

  const MikoAvatar({super.key, this.size = 40, this.radius = 999});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/images/miko_chan.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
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
    );
  }
}
