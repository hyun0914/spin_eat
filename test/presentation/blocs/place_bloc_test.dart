import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/core/errors/app_exception.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/data/repositories/place_repository.dart';
import 'package:spin_eat/presentation/blocs/place/place_bloc.dart';

class _MockPlaceRepository extends Mock implements PlaceRepository {}

/// nextInt가 항상 정해진 값(범위를 넘으면 나머지)을 돌려주는 Random.
class _FixedRandom implements Random {
  _FixedRandom(this.value);

  final int value;

  @override
  int nextInt(int max) => value % max;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

PlaceModel _place(String id) => PlaceModel.fromJson({'id': id, 'place_name': '가게$id'});

void main() {
  late _MockPlaceRepository repository;
  final a = _place('a');
  final b = _place('b');
  final c = _place('c');

  const fetchByCategory = FetchPlaces(categoryCode: KakaoCategories.restaurant, x: 127, y: 37, radius: 500);

  setUp(() => repository = _MockPlaceRepository());

  void stubCategory(Future<List<PlaceModel>> Function() answer) {
    when(() => repository.searchByCategory(
          categoryCode: any(named: 'categoryCode'),
          x: any(named: 'x'),
          y: any(named: 'y'),
          radius: any(named: 'radius'),
        )).thenAnswer((_) => answer());
  }

  group('FetchPlaces', () {
    blocTest<PlaceBloc, PlaceState>(
      '성공하면 [PlaceLoading, PlaceLoaded]를 내보낸다',
      setUp: () => stubCategory(() async => [a, b]),
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByCategory),
      expect: () => [
        const PlaceLoading(),
        PlaceLoaded(places: [a, b]),
      ],
      verify: (_) {
        verify(() => repository.searchByCategory(
              categoryCode: KakaoCategories.restaurant,
              x: 127,
              y: 37,
              radius: 500,
            )).called(1);
      },
    );

    blocTest<PlaceBloc, PlaceState>(
      '키워드가 있으면 키워드 검색을 사용한다',
      setUp: () => when(() => repository.searchByKeyword(
            query: any(named: 'query'),
            x: any(named: 'x'),
            y: any(named: 'y'),
            radius: any(named: 'radius'),
            categoryCode: any(named: 'categoryCode'),
          )).thenAnswer((_) async => [a]),
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(const FetchPlaces(
        categoryCode: KakaoCategories.restaurant,
        x: 127,
        y: 37,
        radius: 1000,
        keyword: '냉면',
      )),
      expect: () => [
        const PlaceLoading(),
        PlaceLoaded(places: [a]),
      ],
      verify: (_) {
        verify(() => repository.searchByKeyword(
              query: '냉면',
              x: 127,
              y: 37,
              radius: 1000,
              categoryCode: KakaoCategories.restaurant,
            )).called(1);
        verifyNever(() => repository.searchByCategory(
              categoryCode: any(named: 'categoryCode'),
              x: any(named: 'x'),
              y: any(named: 'y'),
              radius: any(named: 'radius'),
            ));
      },
    );

    blocTest<PlaceBloc, PlaceState>(
      '결과가 0개면 [PlaceLoading, PlaceEmpty]를 내보낸다',
      setUp: () => stubCategory(() async => []),
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByCategory),
      expect: () => [const PlaceLoading(), const PlaceEmpty(radius: 500)],
    );

    blocTest<PlaceBloc, PlaceState>(
      '네트워크 오류면 사용자용 메시지로 PlaceError를 내보낸다',
      setUp: () => stubCategory(() => Future.error(DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.connectionError,
          ))),
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByCategory),
      expect: () => [
        const PlaceLoading(),
        PlaceError(message: const AppException(AppErrorType.network).message),
      ],
    );

    blocTest<PlaceBloc, PlaceState>(
      '인증키 오류(401)면 인증키 안내 메시지를 내보낸다',
      setUp: () {
        final options = RequestOptions(path: '/');
        stubCategory(() => Future.error(DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 401),
            )));
      },
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByCategory),
      expect: () => [
        const PlaceLoading(),
        PlaceError(message: const AppException(AppErrorType.unauthorized).message),
      ],
    );
  });

  group('키워드 검색 대체 경로', () {
    const fetchByKeyword = FetchPlaces(
      categoryCode: KakaoCategories.restaurant,
      x: 127,
      y: 37,
      radius: 500,
      keyword: '냉면',
    );

    void stubKeyword(List<PlaceModel> result) {
      when(() => repository.searchByKeyword(
            query: any(named: 'query'),
            x: any(named: 'x'),
            y: any(named: 'y'),
            radius: any(named: 'radius'),
            categoryCode: any(named: 'categoryCode'),
          )).thenAnswer((_) async => result);
    }

    blocTest<PlaceBloc, PlaceState>(
      '키워드 결과가 0개면 같은 카테고리·반경으로 다시 검색하고 대체 키워드를 남긴다',
      setUp: () {
        stubKeyword([]);
        stubCategory(() async => [a, b]);
      },
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByKeyword),
      expect: () => [
        const PlaceLoading(),
        PlaceLoaded(places: [a, b], fallbackKeyword: '냉면'),
      ],
      verify: (_) {
        verify(() => repository.searchByCategory(
              categoryCode: KakaoCategories.restaurant,
              x: 127,
              y: 37,
              radius: 500,
            )).called(1);
      },
    );

    blocTest<PlaceBloc, PlaceState>(
      '키워드와 카테고리 전체 모두 0개면 PlaceEmpty',
      setUp: () {
        stubKeyword([]);
        stubCategory(() async => []);
      },
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByKeyword),
      expect: () => [const PlaceLoading(), const PlaceEmpty(radius: 500)],
    );

    blocTest<PlaceBloc, PlaceState>(
      '키워드 검색이 실패하면 대체 검색 없이 PlaceError',
      setUp: () => when(() => repository.searchByKeyword(
            query: any(named: 'query'),
            x: any(named: 'x'),
            y: any(named: 'y'),
            radius: any(named: 'radius'),
            categoryCode: any(named: 'categoryCode'),
          )).thenAnswer((_) => Future.error(DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.connectionError,
          ))),
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(fetchByKeyword),
      expect: () => [
        const PlaceLoading(),
        PlaceError(message: const AppException(AppErrorType.network).message),
      ],
      verify: (_) => verifyNever(() => repository.searchByCategory(
            categoryCode: any(named: 'categoryCode'),
            x: any(named: 'x'),
            y: any(named: 'y'),
            radius: any(named: 'radius'),
          )),
    );

    blocTest<PlaceBloc, PlaceState>(
      '뽑은 뒤에도 대체 키워드가 유지된다',
      build: () => PlaceBloc(placeRepository: repository, random: _FixedRandom(1)),
      seed: () => PlaceLoaded(places: [a, b], fallbackKeyword: '냉면'),
      act: (bloc) => bloc.add(const PickRandomPlace()),
      expect: () => [
        PlaceLoaded(places: [a, b], selectedPlace: b, fallbackKeyword: '냉면'),
      ],
    );
  });

  group('PickRandomPlace', () {
    blocTest<PlaceBloc, PlaceState>(
      '주입한 Random이 고른 가게를 selectedPlace로 내보낸다',
      build: () => PlaceBloc(placeRepository: repository, random: _FixedRandom(2)),
      seed: () => PlaceLoaded(places: [a, b, c]),
      act: (bloc) => bloc.add(const PickRandomPlace()),
      expect: () => [PlaceLoaded(places: [a, b, c], selectedPlace: c)],
    );

    blocTest<PlaceBloc, PlaceState>(
      '직전에 뽑힌 가게는 다시 뽑지 않는다',
      build: () => PlaceBloc(placeRepository: repository, random: _FixedRandom(0)),
      seed: () => PlaceLoaded(places: [a, b, c]),
      act: (bloc) => bloc
        ..add(const PickRandomPlace())
        ..add(const PickRandomPlace()),
      expect: () => [
        PlaceLoaded(places: [a, b, c], selectedPlace: a),
        PlaceLoaded(places: [a, b, c], selectedPlace: b),
      ],
    );

    blocTest<PlaceBloc, PlaceState>(
      '새로 검색한 뒤에도 직전 당첨 가게는 제외한다',
      setUp: () => stubCategory(() async => [a, b]),
      build: () => PlaceBloc(placeRepository: repository, random: _FixedRandom(0)),
      seed: () => PlaceLoaded(places: [a, b]),
      act: (bloc) async {
        bloc.add(const PickRandomPlace());
        bloc.add(fetchByCategory);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PickRandomPlace());
      },
      expect: () => [
        PlaceLoaded(places: [a, b], selectedPlace: a),
        const PlaceLoading(),
        PlaceLoaded(places: [a, b]),
        PlaceLoaded(places: [a, b], selectedPlace: b),
      ],
    );

    blocTest<PlaceBloc, PlaceState>(
      '후보가 하나뿐이면 직전 가게라도 다시 뽑는다',
      build: () => PlaceBloc(placeRepository: repository, random: _FixedRandom(0)),
      seed: () => PlaceLoaded(places: [a]),
      act: (bloc) => bloc
        ..add(const PickRandomPlace())
        ..add(const PickRandomPlace()),
      // 두 번째 결과는 첫 번째와 같은 상태라 다시 내보내지 않는다. 예외 없이 a가 유지되면 된다.
      expect: () => [PlaceLoaded(places: [a], selectedPlace: a)],
      errors: () => isEmpty,
      verify: (bloc) => expect((bloc.state as PlaceLoaded).selectedPlace, a),
    );

    blocTest<PlaceBloc, PlaceState>(
      '목록을 불러오기 전에는 아무것도 내보내지 않는다',
      build: () => PlaceBloc(placeRepository: repository),
      act: (bloc) => bloc.add(const PickRandomPlace()),
      expect: () => <PlaceState>[],
    );
  });
}
