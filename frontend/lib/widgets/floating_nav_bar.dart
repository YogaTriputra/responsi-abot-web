import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, Icons.home_outlined, 'Home'),
      (Icons.chat_bubble_rounded, Icons.chat_bubble_outline, 'Chat'),
      (Icons.history_rounded, Icons.history_rounded, 'History'),
      (Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(AppTheme.isDark(context) ? 70 : 20),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final active = i == currentIndex;
              final color = active
                  ? (AppTheme.isDark(context)
                      ? AppColors.iceCyan
                      : AppColors.primary)
                  : AppTheme.textSecondary(context);
              return InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onTap(i),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(active ? items[i].$1 : items[i].$2,
                          color: color, size: 22),
                      const SizedBox(height: 2),
                      Text(items[i].$3, style: AppTheme.labelSm(color: color)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
