import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/core/errors/location_exception.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/data/models/weather_model.dart';
import 'package:spin_eat/data/repositories/location_repository.dart';
import 'package:spin_eat/data/repositories/place_repository.dart';
import 'package:spin_eat/data/repositories/weather_repository.dart';
import 'package:spin_eat/presentation/blocs/location/location_bloc.dart';
import 'package:spin_eat/presentation/blocs/place/place_bloc.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';
import 'package:spin_eat/presentation/blocs/weather/weather_bloc.dart';
import 'package:spin_eat/presentation/screens/home/home_screen.dart';
import 'package:spin_eat/presentation/screens/home/widgets/place_detail_sheet.dart';
import 'package:spin_eat/presentation/screens/home/widgets/spin_overlay.dart';

class _MockLocationRepository extends Mock implements LocationRepository {}

class _MockPlaceRepository extends Mock implements PlaceRepository {}

class _MockWeatherRepository extends Mock implements WeatherRepository {}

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

final _position = Position(
  latitude: 37.5665,
  longitude: 126.9780,
  timestamp: DateTime(2026, 12, 14),
  accuracy: 0,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

/// 키워드 추천이 붙지 않는 날씨(20도, 맑음)라 시각과 관계없이 스낵바가 뜨지 않는다.
const _mildWeather = WeatherModel(
  temperature: 20,
  skyCondition: SkyCondition.clear,
  precipitationType: PrecipitationType.none,
);

PlaceModel _place(String id) => PlaceModel.fromJson({
      'id': id,
      'place_name': '가게$id',
      'category_name': '음식점 > 한식',
      'distance': '100',
      'x': '126.978',
      'y': '37.566',
    });

/// 슬롯 애니메이션 전체 시간(약 2.5초) + 당첨 스냅(0.4초) + 상세 시트 지연(0.2초)보다 넉넉하게
const _spinDuration = Duration(seconds: 4);

const _mapKey = Key('fake-map');

void main() {
  late _MockLocationRepository locationRepository;
  late _MockPlaceRepository placeRepository;
  late _MockWeatherRepository weatherRepository;
  late SpinCubit spinCubit;

  final places = [_place('a'), _place('b'), _place('c')];

  setUp(() {
    locationRepository = _MockLocationRepository();
    placeRepository = _MockPlaceRepository();
    weatherRepository = _MockWeatherRepository();
    spinCubit = SpinCubit();

    when(() => locationRepository.getCurrentPosition()).thenAnswer((_) async => _position);
    when(() => weatherRepository.getCurrentWeather(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        )).thenAnswer((_) async => _mildWeather);
  });
  tearDown(() => spinCubit.close());

  void stubCategorySearch(Future<List<PlaceModel>> Function() answer) {
    when(() => placeRepository.searchByCategory(
          categoryCode: any(named: 'categoryCode'),
          x: any(named: 'x'),
          y: any(named: 'y'),
          radius: any(named: 'radius'),
        )).thenAnswer((_) => answer());
  }

  Future<void> pumpHome(WidgetTester tester, {bool settle = true}) async {
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LocationBloc(locationRepository: locationRepository)..add(const GetLocation()),
        ),
        BlocProvider(
          create: (_) => PlaceBloc(placeRepository: placeRepository, random: _FixedRandom(1)),
        ),
        BlocProvider.value(value: spinCubit),
        BlocProvider(create: (_) => WeatherBloc(weatherRepository: weatherRepository)),
      ],
      child: MaterialApp(
        home: HomeScreen(
          mapBuilder: (context, center) => const ColoredBox(key: _mapKey, color: Colors.grey),
        ),
      ),
    ));
    if (settle) await tester.pumpAndSettle();
  }

  /// 음식점을 직접 고르고 뽑기 버튼을 누른다.
  Future<void> spinRestaurant(WidgetTester tester) async {
    await tester.tap(find.text('음식점'));
    await tester.pump();
    await tester.tap(find.text('랜덤 가게 선택'));
    await tester.pump();
  }

  testWidgets('위치를 가져오는 동안 로딩 화면을 보여준다', (tester) async {
    final pending = Completer<Position>();
    when(() => locationRepository.getCurrentPosition()).thenAnswer((_) => pending.future);

    await pumpHome(tester, settle: false);
    await tester.pump();

    expect(find.text('위치를 가져오는 중...'), findsOneWidget);
  });

  testWidgets('위치 권한이 거부되면 오류 화면을 보여주고, 권한 허용하기로 다시 요청한다', (tester) async {
    when(() => locationRepository.getCurrentPosition())
        .thenAnswer((_) => Future.error(const LocationException(LocationErrorType.permissionDenied)));

    await pumpHome(tester);

    expect(find.text('위치 권한이 필요해요'), findsOneWidget);
    expect(find.byKey(_mapKey), findsNothing);

    await tester.tap(find.text('권한 허용하기'));
    await tester.pumpAndSettle();

    verify(() => locationRepository.getCurrentPosition()).called(2);
  });

  testWidgets('위치를 가져오면 지도·로고·날씨 배지·하단 패널을 보여준다', (tester) async {
    await pumpHome(tester);

    expect(find.byKey(_mapKey), findsOneWidget);
    expect(find.text('Spin'), findsOneWidget);
    expect(find.text('20°'), findsOneWidget);
    expect(find.text('랜덤 가게 선택'), findsOneWidget);
    expect(find.text('자동추천 ON'), findsOneWidget);
    // 자동추천으로 시간대 카테고리가 정해져 있다.
    expect(spinCubit.state.hasCategory, isTrue);
  });

  testWidgets('뽑기: 슬롯 연출 후 당첨 가게 상세 시트를 띄우고 히스토리에 추가한다', (tester) async {
    stubCategorySearch(() async => places);
    await pumpHome(tester);

    await spinRestaurant(tester);
    await tester.pump();

    expect(find.byType(SpinOverlay), findsOneWidget);
    expect(find.text('뽑는 중...'), findsOneWidget);

    await tester.pump(_spinDuration);
    await tester.pumpAndSettle();

    expect(find.byType(SpinOverlay), findsNothing);
    expect(
      find.descendant(of: find.byType(PlaceDetailSheet), matching: find.text('가게b')),
      findsOneWidget,
    );
    expect(spinCubit.state.history.map((p) => p.id), ['b']);

    verify(() => placeRepository.searchByCategory(
          categoryCode: KakaoCategories.restaurant,
          x: _position.longitude,
          y: _position.latitude,
          radius: 500,
        )).called(1);
  });

  testWidgets('결과가 0개면 반경을 넓혀보라고 안내하고, 넓히기를 누르면 1km로 바뀐다', (tester) async {
    stubCategorySearch(() async => []);
    await pumpHome(tester);

    await spinRestaurant(tester);
    await tester.pumpAndSettle();

    expect(find.text('주변에 가게가 없어요. 반경을 넓혀보세요.'), findsOneWidget);
    expect(find.byType(SpinOverlay), findsNothing);

    await tester.tap(find.text('1km로 넓히기'));
    await tester.pumpAndSettle();

    expect(spinCubit.state.radius, 1000);
  });

  testWidgets('검색에 실패하면 사용자용 오류 메시지를 보여준다', (tester) async {
    stubCategorySearch(() => Future.error(DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.connectionError,
        )));
    await pumpHome(tester);

    await spinRestaurant(tester);
    await tester.pumpAndSettle();

    expect(find.text('네트워크에 연결할 수 없어요. 인터넷 연결을 확인해주세요.'), findsOneWidget);
    expect(find.textContaining('DioException'), findsNothing);
  });

  testWidgets('키워드 결과가 없으면 카테고리 전체에서 고른다고 슬롯에 안내한다', (tester) async {
    when(() => placeRepository.searchByKeyword(
          query: any(named: 'query'),
          x: any(named: 'x'),
          y: any(named: 'y'),
          radius: any(named: 'radius'),
          categoryCode: any(named: 'categoryCode'),
        )).thenAnswer((_) async => []);
    stubCategorySearch(() async => places);
    await pumpHome(tester);

    spinCubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '냉면'));
    await tester.pump();
    await tester.tap(find.text('랜덤 가게 선택'));
    await tester.pump();
    await tester.pump();

    expect(find.text('주변에 냉면 가게가 없어\n음식점 전체에서 골라요'), findsOneWidget);

    await tester.pump(_spinDuration);
    await tester.pumpAndSettle();
  });
}
