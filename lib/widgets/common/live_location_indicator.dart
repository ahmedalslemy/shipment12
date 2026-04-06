// lib/widgets/common/live_location_indicator.dart

import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// A widget to indicate live location tracking status
class LiveLocationIndicator extends StatelessWidget {
  final bool isTracking;
  final String driverName;
  final String? statusText;

  const LiveLocationIndicator({
    super.key,
    required this.isTracking,
    required this.driverName,
    this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isTracking
            ? AppColors.success.withOpacity(0.1)
            : AppColors.error.withOpacity(0.1),
        border: Border.all(
          color: isTracking ? AppColors.success : AppColors.error,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTracking ? Icons.location_on : Icons.location_off,
            color: isTracking ? AppColors.success : AppColors.error,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            isTracking
                ? 'Live Tracking: $driverName'
                : 'Location Tracking Off',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isTracking ? AppColors.success : AppColors.error,
            ),
          ),
          if (statusText != null) ...[
            const SizedBox(width: 8),
            Text(
              statusText!,
              style: TextStyle(
                fontSize: 10,
                color: isTracking
                    ? AppColors.success
                    : AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A widget to show location accuracy and signal strength
class LocationQualityIndicator extends StatelessWidget {
  final double accuracy; // in meters
  final int satelliteCount;

  const LocationQualityIndicator({
    super.key,
    this.accuracy = 0.0,
    this.satelliteCount = 0,
  });

  String _getAccuracyText() {
    if (accuracy <= 5.0) return 'Excellent';
    if (accuracy <= 10.0) return 'Good';
    if (accuracy <= 20.0) return 'Fair';
    return 'Poor';
  }

  Color _getAccuracyColor() {
    if (accuracy <= 5.0) return AppColors.success;
    if (accuracy <= 10.0) return AppColors.info;
    if (accuracy <= 20.0) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GPS Accuracy: ${accuracy.toStringAsFixed(0)}m',
          style: TextStyle(
            fontSize: 10,
            color: _getAccuracyColor(),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Satellites: $satelliteCount',
          style: TextStyle(
            fontSize: 10,
            color: satelliteCount > 4
                ? AppColors.success
                : satelliteCount > 2
                    ? AppColors.warning
                    : AppColors.error,
          ),
        ),
      ],
    );
  }
}