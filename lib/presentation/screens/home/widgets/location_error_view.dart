import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/location_exception.dart';

/// 위치 오류 종류별 안내 문구와 아이콘.
class LocationErrorCopy {
  final IconData icon;
  final String title;
  final String description;

  /// 설정 화면으로 보내야 하는 경우의 버튼 문구. null이면 설정 버튼 없음.
  final String? settingsLabel;

  const LocationErrorCopy._({
    required this.icon,
    required this.title,
    required this.description,
    this.settingsLabel,
  });

  factory LocationErrorCopy.of(LocationErrorType type) {
    switch (type) {
      case LocationErrorType.serviceDisabled:
        return const LocationErrorCopy._(
          icon: Icons.location_disabled_rounded,
          title: '위치 서비스가 꺼져 있어요',
          description: '기기 설정에서 위치를 켜주세요',
          settingsLabel: '위치 설정 열기',
        );
      case LocationErrorType.permissionDenied:
        return const LocationErrorCopy._(
          icon: Icons.location_off_rounded,
          title: '위치 권한이 필요해요',
          description: '주변 가게를 찾으려면 현재 위치가 필요해요',
        );
      case LocationErrorType.permissionDeniedForever:
        return const LocationErrorCopy._(
          icon: Icons.location_off_rounded,
          title: '위치 권한이 꺼져 있어요',
          description: '앱 설정에서 위치 권한을 허용해주세요',
          settingsLabel: '앱 설정 열기',
        );
      case LocationErrorType.unavailable:
        return const LocationErrorCopy._(
          icon: Icons.wrong_location_rounded,
          title: '현재 위치를 찾지 못했어요',
          description: '잠시 후 다시 시도해주세요',
        );
    }
  }
}

/// 처음 위치를 가져오지 못했을 때 지도 대신 보여주는 화면.
class LocationErrorView extends StatelessWidget {
  const LocationErrorView({
    super.key,
    required this.type,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final LocationErrorType type;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final copy = LocationErrorCopy.of(type);
    final settingsLabel = copy.settingsLabel;
    final primaryLabel = settingsLabel ??
        (type == LocationErrorType.permissionDenied ? '권한 허용하기' : '다시 시도');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(copy.icon, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              Text(
                copy.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                copy.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: settingsLabel != null ? onOpenSettings : onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(primaryLabel),
                ),
              ),
              if (settingsLabel != null) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('다시 시도'),
                ),
              ] else
                const SizedBox(height: 52),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
