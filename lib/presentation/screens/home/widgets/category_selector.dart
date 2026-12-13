import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/kakao_categories.dart';
import '../../../blocs/spin/spin_cubit.dart';
import 'section_label.dart';

/// 카테고리 선택 칩. 직접 선택하면 자동추천이 꺼지고, 제목 줄의 토글로 다시 켤 수 있다.
class CategorySelector extends StatelessWidget {
  const CategorySelector({super.key});

  static const List<({String code, String label, IconData icon})> _options = [
    (
      code: KakaoCategories.restaurant,
      label: '음식점',
      icon: Icons.restaurant_rounded,
    ),
    (code: KakaoCategories.cafe, label: '카페', icon: Icons.local_cafe_rounded),
    (
      code: KakaoCategories.convenience,
      label: '편의점',
      icon: Icons.store_rounded,
    ),
    (code: KakaoCategories.mart, label: '대형마트', icon: Icons.shopping_cart),
  ];

  /// 카테고리 코드의 화면 표시 이름(예: FD6 → 음식점)
  static String labelOf(String code) => _options
      .firstWhere(
        (o) => o.code == code,
        orElse: () => (code: code, label: '가게', icon: Icons.place),
      )
      .label;

  @override
  Widget build(BuildContext context) {
    final categoryCode = context.select(
      (SpinCubit cubit) => cubit.state.categoryCode,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [SectionLabel('카테고리'), _AutoSuggestToggle()],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (index, option) in _options.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              _CategoryChip(
                label: option.label,
                icon: option.icon,
                selected: categoryCode == option.code,
                onTap: () =>
                    context.read<SpinCubit>().selectCategory(option.code),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// 시간대·날씨 기반 자동추천 ON/OFF 토글 칩.
class _AutoSuggestToggle extends StatelessWidget {
  const _AutoSuggestToggle();

  @override
  Widget build(BuildContext context) {
    final enabled = context.select(
      (SpinCubit cubit) => cubit.state.isAutoSuggestEnabled,
    );
    final foreground = enabled ? AppColors.primary : AppColors.textMuted;

    return Semantics(
      button: true,
      toggled: enabled,
      label: '자동추천',
      child: GestureDetector(
        onTap: () => context.read<SpinCubit>().toggleAutoSuggest(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: enabled
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.chipBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 13, color: foreground),
              const SizedBox(width: 4),
              Text(
                enabled ? '자동추천 ON' : '자동추천 OFF',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.textMuted;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.chipBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: foreground),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
