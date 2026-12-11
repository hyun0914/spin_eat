import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/category_suggestion_service.dart';
import '../../../data/models/place_model.dart';
import '../../../data/models/weather_model.dart';
import '../../blocs/location/location_bloc.dart';
import '../../blocs/place/place_bloc.dart';
import '../../blocs/spin/spin_cubit.dart';
import '../../blocs/weather/weather_bloc.dart';
import 'widgets/control_panel.dart';
import 'widgets/map_overlay_controls.dart';
import 'widgets/place_detail_sheet.dart';
import 'widgets/spin_overlay.dart';
import 'widgets/weather_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  KakaoMapController? mapController;

  // 슬롯 애니메이션 전용 로컬 UI 상태. 뽑기 조건·결과·히스토리는 SpinCubit/PlaceBloc이 관리한다.
  bool _isSpinning = false;
  List<PlaceModel> _spinPlaces = [];
  int _spinIndex = 0;
  int _spinStep = 0;
  PlaceModel? _spinWinner;

  static const List<int> _spinDelays = [
    60,
    60,
    60,
    60,
    60,
    60,
    100,
    100,
    100,
    100,
    180,
    180,
    180,
    320,
    320,
    520,
  ];

  static LatLng _latLngOf(PlaceModel place) =>
      LatLng(double.parse(place.y), double.parse(place.x));

  void _updateCircle() {
    final location = context.read<LocationBloc>().state;
    if (location is! LocationWithData) return;
    mapController?.clearCircle();
    _addRadiusCircle(location.latitude, location.longitude);
  }

  void _addRadiusCircle(double latitude, double longitude) {
    mapController?.addCircle(
      circles: [
        Circle(
          circleId: '0',
          center: LatLng(latitude, longitude),
          strokeWidth: 2,
          strokeColor: AppColors.primary,
          strokeOpacity: 0.6,
          strokeStyle: StrokeStyle.solid,
          fillColor: AppColors.primary,
          fillOpacity: 0.08,
          radius: context.read<SpinCubit>().state.radius.toDouble(),
        ),
      ],
    );
  }

  /// 히스토리 상태에 맞춰 지도 위 마커와 이동 경로를 다시 그린다.
  void _syncHistoryOverlay(List<PlaceModel> history) {
    if (history.isEmpty) {
      mapController?.clearMarker();
      mapController?.clearPolyline();
      return;
    }

    mapController?.addMarker(
      markers: [
        for (final (index, place) in history.indexed)
          Marker(markerId: 'marker_$index', latLng: _latLngOf(place)),
      ],
    );

    if (history.length > 1) {
      mapController?.clearPolyline();
      mapController?.addPolyline(
        polylines: [
          Polyline(
            polylineId: 'polyline_${history.length}',
            points: history.map(_latLngOf).toList(),
            strokeColor: AppColors.primary,
            strokeWidth: 4,
          ),
        ],
      );
    }
  }

  /// 탭한 마커에 해당하는 히스토리 가게의 상세 정보를 연다.
  void _onMarkerTap(String markerId) {
    final history = context.read<SpinCubit>().state.history;
    final index = int.tryParse(markerId.replaceFirst('marker_', ''));
    if (index == null || index < 0 || index >= history.length) return;
    PlaceDetailSheet.show(context, history[index]);
  }

  /// 당첨 가게는 PlaceBloc(PickRandomPlace)이 이미 정했고, 여기서는 연출만 담당한다.
  void _startSpinAnimation(List<PlaceModel> places, PlaceModel winner) {
    if (places.isEmpty) return;
    setState(() {
      _isSpinning = true;
      _spinPlaces = places;
      _spinWinner = winner;
      _spinIndex = 0;
      _spinStep = 0;
    });
    _runSpinStep();
  }

  void _runSpinStep() {
    if (_spinStep >= _spinDelays.length) {
      // 슬롯을 당첨 가게 인덱스로 스냅
      final winnerIndex = _spinPlaces.indexOf(_spinWinner!);
      setState(() => _spinIndex = winnerIndex >= 0 ? winnerIndex : _spinIndex);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _revealPlace(_spinWinner!);
      });
      return;
    }
    Future.delayed(Duration(milliseconds: _spinDelays[_spinStep]), () {
      if (!mounted) return;
      setState(() {
        _spinIndex = (_spinIndex + 1) % _spinPlaces.length;
        _spinStep++;
      });
      _runSpinStep();
    });
  }

  void _revealPlace(PlaceModel place) {
    setState(() => _isSpinning = false);
    mapController?.setCenter(_latLngOf(place));
    mapController?.setLevel(3);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) PlaceDetailSheet.show(context, place);
    });
    context.read<SpinCubit>().addToHistory(place);
  }

  void _applySuggestedCategory({WeatherModel? weather}) {
    final spinCubit = context.read<SpinCubit>();
    if (!spinCubit.state.isAutoSuggestEnabled) return;

    final now = DateTime.now();
    final result = CategorySuggestionService.resolve(
      now: now,
      weather: weather,
    );

    if (weather != null) {
      final timeOnly = CategorySuggestionService.resolve(
        now: now,
        weather: null,
      );
      if (result.category != timeOnly.category || result.keyword != null) {
        _showWeatherSuggestionSnackBar(weather, result.keyword);
      }
    }

    spinCubit.applySuggestion(result);
  }

  void _showWeatherSuggestionSnackBar(WeatherModel weather, String? keyword) {
    final String message;
    if (keyword != null) {
      final reason = weather.isPrecipitating
          ? '비 소식이 있어'
          : weather.isHot
              ? '더운 날씨엔'
              : '쌀쌀한 날씨엔';
      message = '$reason $keyword 어때요?';
    } else {
      message = '맑은 날씨엔 카페를 추천해드려요';
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<WeatherBloc, WeatherState>(
          listener: (context, weatherState) {
            if (weatherState is WeatherLoaded) {
              _applySuggestedCategory(weather: weatherState.weather);
            } else if (weatherState is WeatherError) {
              _applySuggestedCategory();
            }
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listener: (context, locationState) {
            if (locationState is LocationWithData) {
              context.read<WeatherBloc>().add(
                    FetchWeather(
                      latitude: locationState.latitude,
                      longitude: locationState.longitude,
                    ),
                  );
            }
            if (locationState is LocationUpdate) {
              _updateCircle();
              mapController?.setCenter(
                LatLng(locationState.latitude, locationState.longitude),
              );
            }
          },
        ),
        BlocListener<SpinCubit, SpinState>(
          listenWhen: (prev, curr) => prev.radius != curr.radius,
          listener: (context, _) => _updateCircle(),
        ),
        BlocListener<SpinCubit, SpinState>(
          listenWhen: (prev, curr) => prev.history != curr.history,
          listener: (context, state) => _syncHistoryOverlay(state.history),
        ),
        BlocListener<PlaceBloc, PlaceState>(
          listener: (context, state) {
            if (state is! PlaceLoaded) return;
            if (state.selectedPlace == null) {
              context.read<PlaceBloc>().add(const PickRandomPlace());
            } else {
              _startSpinAnimation(state.places, state.selectedPlace!);
            }
          },
        ),
      ],
      child: BlocBuilder<LocationBloc, LocationState>(
        builder: (context, locationState) {
          if (locationState is LocationLoading) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.5,
                    ),
                    SizedBox(height: 16),
                    Text(
                      '위치를 가져오는 중...',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (locationState is! LocationWithData) {
            return const SizedBox.shrink();
          }

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Scaffold(
              body: Stack(
                children: [
                  KakaoMap(
                    onMapCreated: (controller) {
                      setState(() => mapController = controller);
                      _addRadiusCircle(
                        locationState.latitude,
                        locationState.longitude,
                      );
                    },
                    onMarkerTap: (markerId, latLng, zoomLevel) =>
                        _onMarkerTap(markerId),
                    center: LatLng(
                      locationState.latitude,
                      locationState.longitude,
                    ),
                  ),
                  const SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: BrandPill(),
                    ),
                  ),
                  const SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 12, left: 16),
                        child: WeatherBadge(),
                      ),
                    ),
                  ),
                  const SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: LocationRefreshButton(),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ZoomControls(mapController: mapController),
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ControlPanel(),
                  ),
                  if (_isSpinning)
                    SpinOverlay(
                      place: _spinPlaces.isNotEmpty
                          ? _spinPlaces[_spinIndex]
                          : null,
                      spinIndex: _spinIndex,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
