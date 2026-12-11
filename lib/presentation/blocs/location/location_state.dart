part of 'location_bloc.dart';

sealed class LocationState extends Equatable {
  const LocationState();
}

final class LocationInitial extends LocationState {
  const LocationInitial();

  @override
  List<Object> get props => [];
}

final class LocationLoading extends LocationState {
  const LocationLoading();

  @override
  List<Object> get props => [];
}

final class LocationWithData extends LocationState {
  final double latitude;
  final double longitude;

  const LocationWithData({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object> get props => [latitude, longitude];
}

final class LocationLoaded extends LocationWithData {

  const LocationLoaded({
    required super.latitude,
    required super.longitude,
  });

  @override
  List<Object> get props => [latitude, longitude];
}

final class LocationUpdate extends LocationWithData {

  const LocationUpdate({
    required super.latitude,
    required super.longitude,
  });

  @override
  List<Object> get props => [latitude, longitude];
}

/// 지도를 보던 중 위치 새로고침에 실패한 상태. 마지막 좌표는 그대로 유지한다.
final class LocationRefreshError extends LocationWithData {
  final LocationErrorType type;

  /// 같은 원인으로 연속 실패해도 서로 다른 상태로 취급하기 위한 순번
  final int attempt;

  const LocationRefreshError({
    required super.latitude,
    required super.longitude,
    required this.type,
    required this.attempt,
  });

  @override
  List<Object> get props => [latitude, longitude, type, attempt];
}

/// 처음 위치를 가져오지 못한 상태. 지도 대신 오류 화면을 보여준다.
final class LocationError extends LocationState {
  final LocationErrorType type;

  const LocationError({required this.type});

  @override
  List<Object> get props => [type];
}
