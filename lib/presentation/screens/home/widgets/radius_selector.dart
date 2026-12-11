import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../blocs/spin/spin_cubit.dart';
import 'section_label.dart';

/// 탐색 반경 선택 칩(300m / 500m / 1km / 2km).
class RadiusSelector extends StatelessWidget {
  const RadiusSelector({super.key});

  static const List<({int meters, String label})> _options = [
    (meters: 300, label: '300m'),
    (meters: 500, label: '500m'),
    (meters: 1000, label: '1km'),
    (meters: 2000, label: '2km'),
  ];

  static String labelOf(int meters) => _options
      .firstWhere(
        (o) => o.meters == meters,
        orElse: () => (meters: meters, label: '${meters}m'),
      )
      .label;

  /// [radius]보다 한 단계 넓은 반경. 이미 가장 넓으면 null.
  static int? nextRadius(int radius) {
    for (final option in _options) {
      if (option.meters > radius) return option.meters;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final radius = context.select((SpinCubit cubit) => cubit.state.radius);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('거리'),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (index, option) in _options.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              _RadiusChip(
                label: option.label,
                selected: radius == option.meters,
                onTap: () =>
                    context.read<SpinCubit>().changeRadius(option.meters),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _RadiusChip extends StatelessWidget {
  const _RadiusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.chipBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
