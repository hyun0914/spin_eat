part of 'place_bloc.dart';

sealed class PlaceState extends Equatable {
  const PlaceState();
}

final class PlaceInitial extends PlaceState {
  const PlaceInitial();

  @override
  List<Object> get props => [];
}

final class PlaceLoading extends PlaceState {
  const PlaceLoading();

  @override
  List<Object> get props => [];
}

final class PlaceLoaded extends PlaceState {
  final List<PlaceModel> places;
  final PlaceModel? selectedPlace;

  /// 키워드 검색 결과가 없어 카테고리 전체 검색으로 대체했을 때, 원래 검색한 키워드
  final String? fallbackKeyword;

  const PlaceLoaded({
    required this.places,
    this.selectedPlace,
    this.fallbackKeyword,
  });

  @override
  List<Object?> get props => [places, selectedPlace, fallbackKeyword];
}

/// 반경 안에 검색 결과가 하나도 없는 상태.
final class PlaceEmpty extends PlaceState {
  final int radius;

  const PlaceEmpty({required this.radius});

  @override
  List<Object> get props => [radius];
}

final class PlaceError extends PlaceState {
  final String message;

  const PlaceError({required this.message});

  @override
  List<Object> get props => [message];
}
