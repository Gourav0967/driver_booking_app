import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppButtonType { primary, secondary }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isPrimary = type == AppButtonType.primary;

    final disabled = onPressed == null && !isLoading;
    final style = ElevatedButton.styleFrom(
      backgroundColor: isPrimary ? AppColors.primary : AppColors.surface,
      foregroundColor: isPrimary ? Colors.white : AppColors.primary,
      disabledBackgroundColor: isLoading && isPrimary
          ? AppColors.primary
          : AppColors.background,
      disabledForegroundColor: AppColors.textSecondary,
      elevation: isPrimary ? 2 : 0,
      shadowColor: isPrimary
          ? AppColors.primary.withValues(alpha: 0.35)
          : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: isPrimary
          ? BorderSide.none
          : BorderSide(
              color: disabled
                  ? AppColors.border
                  : AppColors.primary.withValues(alpha: 0.5),
              width: 1.3,
            ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );

    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isPrimary ? Colors.white : AppColors.primary,
              semanticsLabel: label,
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: isPrimary
          ? ElevatedButton(
              style: style,
              onPressed: isLoading ? null : onPressed,
              child: child,
            )
          : OutlinedButton(
              style: style,
              onPressed: isLoading ? null : onPressed,
              child: child,
            ),
    );
  }
}
