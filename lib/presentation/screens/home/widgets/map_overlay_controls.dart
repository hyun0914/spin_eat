import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../blocs/location/location_bloc.dart';

List<BoxShadow> get _floatingShadow => [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.10),
        blurRadius: 16,
        offset: const Offset(0, 2),
      ),
    ];

/// 지도 상단 중앙의 SpinEat 로고 필.
class BrandPill extends StatelessWidget {
  const BrandPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _floatingShadow,
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Spin',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.primary,
            ),
          ),
          Text(
            'Eat',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// 현재 위치를 다시 가져오는 버튼.
class LocationRefreshButton extends StatelessWidget {
  const LocationRefreshButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<LocationBloc>().add(const GetLocation()),
      child: Container(
        margin: const EdgeInsets.only(top: 12, right: 16),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: _floatingShadow,
        ),
        child: const Icon(
          Icons.my_location_rounded,
          size: 20,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// 지도 확대/축소 버튼.
class ZoomControls extends StatelessWidget {
  const ZoomControls({super.key, required this.mapController});

  final KakaoMapController? mapController;

  Future<void> _zoom(int delta) async {
    final level = await mapController?.getLevel() ?? 3;
    mapController?.setLevel(level + delta);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _floatingShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(icon: Icons.add_rounded, onTap: () => _zoom(-1)),
          Container(width: 24, height: 1, color: const Color(0xFFEEEEEE)),
          _ZoomButton(icon: Icons.remove_rounded, onTap: () => _zoom(1)),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, size: 22, color: AppColors.textDark),
      ),
    );
  }
}
