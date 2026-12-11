import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// 하단 패널 위에 떠 있는 홈 화면 공통 스낵바.
void showAppSnackBar(
  BuildContext context,
  String message, {
  IconData? icon,
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Colors.white70),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message)),
        ],
      ),
      action: action,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
    ),
  );
}
