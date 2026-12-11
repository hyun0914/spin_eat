import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/place_model.dart';
import '../../../data/repositories/place_repository.dart';

part 'place_event.dart';
part 'place_state.dart';

class PlaceBloc extends Bloc<PlaceEvent, PlaceState> {
  final PlaceRepository placeRepository;
  final Random _random;

  /// 직전에 뽑힌 가게 id. 다시 뽑을 때 가능하면 제외한다.
  String? _lastPickedId;

  PlaceBloc({required this.placeRepository, Random? random})
      : _random = random ?? Random(),
        super(const PlaceInitial()) {
    on<FetchPlaces>(_onFetchPlaces);
    on<PickRandomPlace>(_onPickRandomPlace);
    on<SelectPlace>(_onSelectPlace);
  }

  Future<void> _onFetchPlaces(
      FetchPlaces event,
      Emitter<PlaceState> emit,
      ) async {
    emit(const PlaceLoading());
    try {
      final keyword = event.keyword;
      var places = <PlaceModel>[];
      String? fallbackKeyword;

      if (keyword != null) {
        places = await placeRepository.searchByKeyword(
          query: keyword,
          x: event.x,
          y: event.y,
          radius: event.radius,
          categoryCode: event.categoryCode,
        );
      }

      // 키워드가 없거나, 키워드 결과가 0개면 같은 카테고리 전체에서 찾는다.
      if (places.isEmpty) {
        fallbackKeyword = keyword;
        places = await placeRepository.searchByCategory(
          categoryCode: event.categoryCode,
          x: event.x,
          y: event.y,
          radius: event.radius,
        );
      }

      if (places.isEmpty) {
        emit(PlaceEmpty(radius: event.radius));
      } else {
        emit(PlaceLoaded(places: places, fallbackKeyword: fallbackKeyword));
      }
    } catch (e) {
      debugPrint('PlaceBloc fetch failed: $e');
      emit(PlaceError(message: AppException.from(e).message));
    }
  }

  void _onPickRandomPlace(
      PickRandomPlace event,
      Emitter<PlaceState> emit,
      ) {
    final current = state;
    if (current is! PlaceLoaded || current.places.isEmpty) return;

    // 후보가 2개 이상이면 직전에 뽑힌 가게는 제외해 연속 중복을 피한다.
    final withoutLast = current.places.where((p) => p.id != _lastPickedId).toList();
    final candidates = withoutLast.isNotEmpty ? withoutLast : current.places;
    final picked = candidates[_random.nextInt(candidates.length)];

    _lastPickedId = picked.id;
    emit(PlaceLoaded(
      places: current.places,
      selectedPlace: picked,
      fallbackKeyword: current.fallbackKeyword,
    ));
  }

  void _onSelectPlace(
      SelectPlace event,
      Emitter<PlaceState> emit,
      ) {
    if (state is PlaceLoaded) {
      final current = state as PlaceLoaded;
      emit(PlaceLoaded(
        places: current.places,
        selectedPlace: event.place,
        fallbackKeyword: current.fallbackKeyword,
      ));
    }
  }
}