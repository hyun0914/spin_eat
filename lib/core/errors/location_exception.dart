enum LocationErrorType {
  /// 기기의 위치 서비스(GPS)가 꺼져 있음
  serviceDisabled,

  /// 위치 권한이 거부됨(다시 요청 가능)
  permissionDenied,

  /// 위치 권한이 영구적으로 거부됨(앱 설정에서만 변경 가능)
  permissionDeniedForever,

  /// 시간초과 등으로 위치를 가져오지 못함
  unavailable,
}

class LocationException implements Exception {
  final LocationErrorType type;

  const LocationException(this.type);

  /// 사용자가 기기/앱 설정 화면에서 직접 해결해야 하는 오류인지
  bool get needsSettings =>
      type == LocationErrorType.serviceDisabled || type == LocationErrorType.permissionDeniedForever;

  @override
  String toString() => 'LocationException($type)';
}
