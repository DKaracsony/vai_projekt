import 'package:flutter/material.dart';

import '../models/activity.dart';

class SuitabilityBadge extends StatelessWidget {
  final Suitability suitability;

  const SuitabilityBadge({super.key, required this.suitability});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: suitability.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(suitability.icon, size: 17, color: suitability.color),
          const SizedBox(width: 6),
          Text(
            suitability.title,
            style: TextStyle(
              color: suitability.color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
