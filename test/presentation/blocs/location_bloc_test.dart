import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spin_eat/core/errors/location_exception.dart';
import 'package:spin_eat/data/repositories/location_repository.dart';
import 'package:spin_eat/presentation/blocs/location/location_bloc.dart';

class _MockLocationRepository extends Mock implements LocationRepository {}

Position _position(double latitude, double longitude) => Position(
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime(2026, 12, 11),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

void main() {
  late _MockLocationRepository repository;

  setUp(() => repository = _MockLocationRepository());

  void stubFailure(Object error) =>
      when(() => repository.getCurrentPosition()).thenAnswer((_) => Future.error(error));

  blocTest<LocationBloc, LocationState>(
    '처음 위치를 가져오면 [LocationLoading, LocationLoaded]',
    setUp: () => when(() => repository.getCurrentPosition()).thenAnswer((_) async => _position(37.5, 127.0)),
    build: () => LocationBloc(locationRepository: repository),
    act: (bloc) => bloc.add(const GetLocation()),
    expect: () => [
      const LocationLoading(),
      const LocationLoaded(latitude: 37.5, longitude: 127.0),
    ],
  );

  group('처음 위치를 못 가져오면 원인별 LocationError', () {
    for (final type in LocationErrorType.values) {
      blocTest<LocationBloc, LocationState>(
        '$type',
        setUp: () => stubFailure(LocationException(type)),
        build: () => LocationBloc(locationRepository: repository),
        act: (bloc) => bloc.add(const GetLocation()),
        expect: () => [const LocationLoading(), LocationError(type: type)],
      );
    }

    blocTest<LocationBloc, LocationState>(
      '알 수 없는 예외는 unavailable로 처리한다',
      setUp: () => stubFailure(TimeoutException('timeout')),
      build: () => LocationBloc(locationRepository: repository),
      act: (bloc) => bloc.add(const GetLocation()),
      expect: () => [
        const LocationLoading(),
        const LocationError(type: LocationErrorType.unavailable),
      ],
    );
  });

  blocTest<LocationBloc, LocationState>(
    '오류 화면에서 다시 시도해 성공하면 LocationLoaded',
    setUp: () => when(() => repository.getCurrentPosition()).thenAnswer((_) async => _position(37.5, 127.0)),
    build: () => LocationBloc(locationRepository: repository),
    seed: () => const LocationError(type: LocationErrorType.permissionDenied),
    act: (bloc) => bloc.add(const GetLocation()),
    expect: () => [
      const LocationLoading(),
      const LocationLoaded(latitude: 37.5, longitude: 127.0),
    ],
  );

  blocTest<LocationBloc, LocationState>(
    '지도를 보던 중 새로고침에 성공하면 로딩 없이 LocationUpdate',
    setUp: () => when(() => repository.getCurrentPosition()).thenAnswer((_) async => _position(37.6, 127.1)),
    build: () => LocationBloc(locationRepository: repository),
    seed: () => const LocationUpdate(latitude: 37.5, longitude: 127.0),
    act: (bloc) => bloc.add(const GetLocation()),
    expect: () => [const LocationUpdate(latitude: 37.6, longitude: 127.1)],
  );

  blocTest<LocationBloc, LocationState>(
    '지도를 보던 중 새로고침에 실패하면 마지막 좌표를 유지하고, 연속 실패도 매번 내보낸다',
    setUp: () => stubFailure(const LocationException(LocationErrorType.serviceDisabled)),
    build: () => LocationBloc(locationRepository: repository),
    seed: () => const LocationLoaded(latitude: 37.5, longitude: 127.0),
    act: (bloc) => bloc
      ..add(const GetLocation())
      ..add(const GetLocation()),
    expect: () => [
      const LocationRefreshError(
        latitude: 37.5,
        longitude: 127.0,
        type: LocationErrorType.serviceDisabled,
        attempt: 1,
      ),
      const LocationRefreshError(
        latitude: 37.5,
        longitude: 127.0,
        type: LocationErrorType.serviceDisabled,
        attempt: 2,
      ),
    ],
  );
}
