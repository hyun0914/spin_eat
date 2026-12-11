import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// 하단 패널의 섹션 제목(거리, 카테고리, 히스토리 등).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }
}
