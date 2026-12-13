import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/presentation/blocs/location/location_bloc.dart';
import 'package:spin_eat/presentation/blocs/place/place_bloc.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';
import 'package:spin_eat/presentation/screens/home/widgets/spin_button.dart';

class _MockLocationBloc extends MockBloc<LocationEvent, LocationState> implements LocationBloc {}

class _MockPlaceBloc extends MockBloc<PlaceEvent, PlaceState> implements PlaceBloc {}

void main() {
  late _MockLocationBloc locationBloc;
  late _MockPlaceBloc placeBloc;
  late SpinCubit spinCubit;

  setUp(() {
    locationBloc = _MockLocationBloc();
    placeBloc = _MockPlaceBloc();
    spinCubit = SpinCubit();
    when(() => locationBloc.state).thenReturn(const LocationLoaded(latitude: 37.5, longitude: 127.0));
    when(() => placeBloc.state).thenReturn(const PlaceInitial());
  });
  tearDown(() => spinCubit.close());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<LocationBloc>.value(value: locationBloc),
              BlocProvider<PlaceBloc>.value(value: placeBloc),
              BlocProvider.value(value: spinCubit),
            ],
            child: const SpinButton(),
          ),
        ),
      ));

  ElevatedButton button(WidgetTester tester) => tester.widget(find.byType(ElevatedButton));

  testWidgets('카테고리가 정해지기 전에는 비활성', (tester) async {
    await pump(tester);

    expect(find.text('랜덤 가게 선택'), findsOneWidget);
    expect(button(tester).onPressed, isNull);
  });

  testWidgets('검색 중이면 비활성 + 로딩 표시', (tester) async {
    spinCubit.selectCategory(KakaoCategories.cafe);
    when(() => placeBloc.state).thenReturn(const PlaceLoading());
    await pump(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('랜덤 가게 선택'), findsNothing);
    expect(button(tester).onPressed, isNull);
  });

  testWidgets('누르면 현재 위치·반경·카테고리·키워드로 검색을 요청한다', (tester) async {
    spinCubit
      ..applySuggestion((category: KakaoCategories.restaurant, keyword: '국밥'))
      ..changeRadius(1000);
    await pump(tester);

    await tester.tap(find.text('랜덤 가게 선택'));

    verify(() => placeBloc.add(const FetchPlaces(
          categoryCode: KakaoCategories.restaurant,
          x: 127.0,
          y: 37.5,
          radius: 1000,
          keyword: '국밥',
        ))).called(1);
  });
}
