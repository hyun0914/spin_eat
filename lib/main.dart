import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';
import 'package:spin_eat/presentation/blocs/place/place_bloc.dart';
import 'core/config/app_config.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/place_repository.dart';
import 'data/repositories/weather_repository.dart';
import 'presentation/blocs/location/location_bloc.dart';
import 'presentation/blocs/spin/spin_cubit.dart';
import 'presentation/blocs/weather/weather_bloc.dart';
import 'presentation/screens/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AuthRepository.initialize(
    appKey: AppConfig.kakaoJsKey,
    // iOS 웹뷰는 baseUrl 없이 HTML을 띄우면 출처가 비어 카카오 지도 SDK가 도메인 검증에서 막는다.
    // 카카오 개발자센터 > 플랫폼 > Web 사이트 도메인에 같은 주소(http://localhost)를 등록해야 한다.
    baseUrl: defaultTargetPlatform == TargetPlatform.iOS ? AppConfig.kakaoMapIosBaseUrl : null,
  );
  runApp(const SpinEatApp());
}

class SpinEatApp extends StatelessWidget {
  const SpinEatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => LocationBloc(
            locationRepository: LocationRepository(),
          )..add(const GetLocation()),
        ),
        BlocProvider(
          create: (context) => PlaceBloc(
            placeRepository: PlaceRepository(),
          ),
        ),
        BlocProvider(create: (context) => SpinCubit()),
        BlocProvider(
          create: (context) => WeatherBloc(
            weatherRepository: WeatherRepository(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF5722),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'SF Pro Display',
        ),
        home: const HomeScreen(),
      ),
    );
  }
}


