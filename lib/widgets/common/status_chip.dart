// lib/widgets/common/status_chip.dart

import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// A reusable status chip widget with different variants
class StatusChip extends StatelessWidget {
  final String label;
  final StatusVariant variant;
  final bool outlined;

  const StatusChip({
    super.key,
    required this.label,
    this.variant = StatusVariant.info,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color foregroundColor;
    final Color borderColor;

    switch (variant) {
      case StatusVariant.success:
        backgroundColor = AppColors.success.withOpacity(0.1);
        foregroundColor = AppColors.success;
        borderColor = AppColors.success;
        break;
      case StatusVariant.warning:
        backgroundColor = AppColors.warning.withOpacity(0.1);
        foregroundColor = AppColors.warning;
        borderColor = AppColors.warning;
        break;
      case StatusVariant.error:
        backgroundColor = AppColors.error.withOpacity(0.1);
        foregroundColor = AppColors.error;
        borderColor = AppColors.error;
        break;
      case StatusVariant.info:
      default:
        backgroundColor = AppColors.info.withOpacity(0.1);
        foregroundColor = AppColors.info;
        borderColor = AppColors.info;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : backgroundColor,
        border: Border.all(
          color: borderColor,
          width: outlined ? 1 : 0,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

enum StatusVariant {
  success,
  warning,
  error,
  info,
}