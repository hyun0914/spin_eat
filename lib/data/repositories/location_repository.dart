import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../core/errors/location_exception.dart';

class LocationRepository {
  static const Duration _timeLimit = Duration(seconds: 10);

  /// 현재 위치를 가져온다. 실패하면 원인별 [LocationException]을 던진다.
  Future<Position> getCurrentPosition() async {
    // 위치 서비스 활성화 여부 확인
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationErrorType.serviceDisabled);
    }

    // 위치 권한 확인 (거부 상태면 한 번 더 요청)
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(LocationErrorType.permissionDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationErrorType.permissionDeniedForever);
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
    } on LocationServiceDisabledException {
      throw const LocationException(LocationErrorType.serviceDisabled);
    } on PermissionDeniedException {
      throw const LocationException(LocationErrorType.permissionDenied);
    } on TimeoutException {
      throw const LocationException(LocationErrorType.unavailable);
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
