import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/location_exception.dart';
import '../../../data/repositories/location_repository.dart';

part 'location_event.dart';
part 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository locationRepository;

  /// 같은 원인으로 새로고침이 연속 실패해도 매번 상태가 바뀌도록 붙이는 순번
  int _refreshFailureCount = 0;

  LocationBloc({required this.locationRepository}) : super(const LocationInitial()) {
    on<GetLocation>(_onGetLocation);
  }

  Future<void> _onGetLocation(
    GetLocation event,
    Emitter<LocationState> emit,
  ) async {
    final previous = state;
    // 이미 지도를 보고 있으면 로딩 화면으로 바꾸지 않고 지도를 유지한다.
    if (previous is! LocationWithData) {
      emit(const LocationLoading());
    }

    try {
      final location = await locationRepository.getCurrentPosition();

      if (previous is LocationWithData) {
        emit(LocationUpdate(latitude: location.latitude, longitude: location.longitude));
      } else {
        emit(LocationLoaded(latitude: location.latitude, longitude: location.longitude));
      }
    } catch (e) {
      debugPrint('LocationBloc fetch failed: $e');
      final type = e is LocationException ? e.type : LocationErrorType.unavailable;

      if (previous is LocationWithData) {
        emit(LocationRefreshError(
          latitude: previous.latitude,
          longitude: previous.longitude,
          type: type,
          attempt: ++_refreshFailureCount,
        ));
      } else {
        emit(LocationError(type: type));
      }
    }
  }
}
