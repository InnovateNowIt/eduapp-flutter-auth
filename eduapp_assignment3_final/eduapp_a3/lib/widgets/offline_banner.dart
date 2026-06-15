// lib/widgets/offline_banner.dart
// A slim banner shown when the app is displaying cached (offline) data.

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.warningColor.withOpacity(0.15),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              size: 16, color: AppTheme.warningColor),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'You\'re offline — showing cached data',
              style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.warningColor,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
