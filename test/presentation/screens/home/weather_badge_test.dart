import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spin_eat/data/models/weather_model.dart';
import 'package:spin_eat/presentation/blocs/weather/weather_bloc.dart';
import 'package:spin_eat/presentation/screens/home/widgets/weather_badge.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState> implements WeatherBloc {}

void main() {
  late _MockWeatherBloc bloc;

  setUp(() => bloc = _MockWeatherBloc());

  Future<void> pump(WidgetTester tester, WeatherState state) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: BlocProvider<WeatherBloc>.value(value: bloc, child: const WeatherBadge())),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('날씨를 불러오는 중에는 아무것도 보이지 않는다', (tester) async {
    await pump(tester, const WeatherLoading());
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('날씨를 불러오면 기온을 보여주고, 탭하면 하늘상태 라벨을 펼친다', (tester) async {
    await pump(
      tester,
      const WeatherLoaded(
        weather: WeatherModel(
          temperature: 21.6,
          skyCondition: SkyCondition.clear,
          precipitationType: PrecipitationType.none,
        ),
      ),
    );
    expect(find.text('22°'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
    expect(find.text('맑음'), findsNothing);

    await tester.tap(find.text('22°'));
    await tester.pumpAndSettle();
    expect(find.text('맑음'), findsOneWidget);
  });

  testWidgets('비가 오면 강수 아이콘과 비 라벨', (tester) async {
    await pump(
      tester,
      const WeatherLoaded(
        weather: WeatherModel(
          temperature: 12,
          skyCondition: SkyCondition.overcast,
          precipitationType: PrecipitationType.rain,
        ),
      ),
    );
    expect(find.byIcon(Icons.water_drop_rounded), findsOneWidget);

    await tester.tap(find.text('12°'));
    await tester.pumpAndSettle();
    expect(find.text('비'), findsOneWidget);
  });

  testWidgets('오류면 "날씨 정보 없음"을 보여주고, 탭하면 원인을 보여준다', (tester) async {
    await pump(tester, const WeatherError(message: '네트워크에 연결할 수 없어요.'));
    expect(find.text('날씨 정보 없음'), findsOneWidget);

    await tester.tap(find.text('날씨 정보 없음'));
    await tester.pumpAndSettle();
    expect(find.text('네트워크에 연결할 수 없어요.'), findsOneWidget);
  });
}
