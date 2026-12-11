import 'package:flutter/material.dart';

import 'category_selector.dart';
import 'history_header.dart';
import 'radius_selector.dart';
import 'spin_button.dart';

/// 화면 하단의 뽑기 조건 패널(히스토리 · 거리 · 카테고리 · 뽑기 버튼).
class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const HistoryHeader(),
          const SizedBox(height: 14),
          const RadiusSelector(),
          const SizedBox(height: 14),
          const CategorySelector(),
          const SizedBox(height: 14),
          const SpinButton(),
          const SizedBox(height: 10),
          const Text(
            '기상 정보 제공: 기상청 공공데이터포털 · 지도 제공: Kakao',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Color(0xFFBBBBBB)),
          ),
        ],
      ),
    );
  }
}
