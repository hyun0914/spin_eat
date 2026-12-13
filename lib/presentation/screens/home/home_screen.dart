import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/errors/location_exception.dart';
import '../../../core/services/category_suggestion_service.dart';
import '../../../data/models/place_model.dart';
import '../../../data/models/weather_model.dart';
import '../../blocs/location/location_bloc.dart';
import '../../blocs/place/place_bloc.dart';
import '../../blocs/spin/spin_cubit.dart';
import '../../blocs/weather/weather_bloc.dart';
import 'widgets/app_snack_bar.dart';
import 'widgets/category_selector.dart';
import 'widgets/control_panel.dart';
import 'widgets/location_error_view.dart';
import 'widgets/map_overlay_controls.dart';
import 'widgets/place_detail_sheet.dart';
import 'widgets/radius_selector.dart';
import 'widgets/spin_overlay.dart';
import 'widgets/weather_badge.dart';

/// 지도 영역을 그리는 함수. 테스트에서 카카오맵(웹뷰) 대신 다른 위젯을 넣을 때 쓴다.
typedef HomeMapBuilder = Widget Function(BuildContext context, LatLng center);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, @visibleForTesting this.mapBuilder});

  /// null이면 카카오맵을 사용한다.
  final HomeMapBuilder? mapBuilder;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  KakaoMapController? mapController;

  /// 위치 설정 화면으로 보냈는지. 앱으로 돌아오면 위치를 다시 가져온다.
  /// (권한 팝업도 앱을 잠시 비활성화시키므로, 설정으로 보낸 경우에만 재시도해 팝업 반복을 막는다.)
  bool _awaitingSettingsReturn = false;

  // 슬롯 애니메이션 전용 로컬 UI 상태. 뽑기 조건·결과·히스토리는 SpinCubit/PlaceBloc이 관리한다.
  bool _isSpinning = false;
  List<PlaceModel> _spinPlaces = [];
  int _spinIndex = 0;
  int _spinStep = 0;
  PlaceModel? _spinWinner;
  String? _spinNotice;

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awaitingSettingsReturn) {
      _awaitingSettingsReturn = false;
      _retryLocation();
    }
  }

  void _retryLocation() =>
      context.read<LocationBloc>().add(const GetLocation());

  Future<void> _openLocationSettings(LocationErrorType type) async {
    final repository = context.read<LocationBloc>().locationRepository;
    _awaitingSettingsReturn = true;
    final opened = type == LocationErrorType.serviceDisabled
        ? await repository.openLocationSettings()
        : await repository.openAppSettings();
    if (!opened) _awaitingSettingsReturn = false;
  }

  /// 지도를 보던 중 새로고침에 실패하면 지도는 그대로 두고 스낵바로만 알린다.
  void _showLocationRefreshErrorSnackBar(LocationErrorType type) {
    final copy = LocationErrorCopy.of(type);
    final settingsLabel = copy.settingsLabel;
    showAppSnackBar(
      context,
      switch (type) {
        LocationErrorType.permissionDenied => '위치 권한이 없어 위치를 새로 가져오지 못했어요',
        LocationErrorType.unavailable => '위치를 새로 가져오지 못했어요',
        _ => '위치를 새로 가져오지 못했어요. ${copy.description}',
      },
      icon: copy.icon,
      action: settingsLabel == null
          ? null
          : SnackBarAction(
              label: '설정 열기',
              textColor: AppColors.primary,
              onPressed: () => _openLocationSettings(type),
            ),
    );
  }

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
  void _startSpinAnimation(
    List<PlaceModel> places,
    PlaceModel winner, {
    String? fallbackKeyword,
  }) {
    if (places.isEmpty) return;
    final categoryLabel = CategorySelector.labelOf(
      context.read<SpinCubit>().state.categoryCode,
    );
    setState(() {
      _isSpinning = true;
      _spinNotice = fallbackKeyword == null
          ? null
          : '주변에 $fallbackKeyword 가게가 없어\n$categoryLabel 전체에서 골라요';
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

  /// [announceAlways]가 true면 날씨 키워드가 없어도 추천 결과를 스낵바로 알린다.
  /// (자동추천을 다시 켰을 때 무엇으로 바뀌었는지 보여주기 위함)
  void _applySuggestedCategory({
    WeatherModel? weather,
    bool announceAlways = false,
  }) {
    final spinCubit = context.read<SpinCubit>();
    if (!spinCubit.state.isAutoSuggestEnabled) return;

    final now = DateTime.now();
    final result = CategorySuggestionService.resolve(
      now: now,
      weather: weather,
    );

    final keyword = result.keyword;
    if (weather != null && keyword != null) {
      _showWeatherSuggestionSnackBar(weather, keyword);
    } else if (announceAlways) {
      final label = CategorySelector.labelOf(result.category);
      showAppSnackBar(
        context,
        '지금 시간엔 $label${_objectParticle(label)} 추천해요',
        icon: Icons.auto_awesome_rounded,
      );
    }

    spinCubit.applySuggestion(result);
  }

  /// 받침 유무에 따라 '을/를'을 고른다.
  static String _objectParticle(String word) {
    final last = word.codeUnitAt(word.length - 1);
    if (last < 0xAC00 || last > 0xD7A3) return '를';
    return (last - 0xAC00) % 28 == 0 ? '를' : '을';
  }

  /// 자동추천을 다시 켰을 때 현재 시간과 (불러왔다면) 날씨로 바로 추천한다.
  void _onAutoSuggestEnabled() {
    final weatherState = context.read<WeatherBloc>().state;
    _applySuggestedCategory(
      weather: weatherState is WeatherLoaded ? weatherState.weather : null,
      announceAlways: true,
    );
  }

  void _showWeatherSuggestionSnackBar(WeatherModel weather, String keyword) {
    final reason = weather.isPrecipitating
        ? '비 소식이 있어'
        : weather.isHot
        ? '더운 날씨엔'
        : '쌀쌀한 날씨엔';
    showAppSnackBar(context, '$reason $keyword 어때요?');
  }

  void _showEmptyResultSnackBar(int radius) {
    final nextRadius = RadiusSelector.nextRadius(radius);
    if (nextRadius == null) {
      showAppSnackBar(
        context,
        '2km 안에 가게가 없어요. 다른 카테고리를 골라보세요.',
        icon: Icons.search_off_rounded,
      );
      return;
    }
    showAppSnackBar(
      context,
      '주변에 가게가 없어요. 반경을 넓혀보세요.',
      icon: Icons.search_off_rounded,
      action: SnackBarAction(
        label: '${RadiusSelector.labelOf(nextRadius)}로 넓히기',
        textColor: AppColors.primary,
        onPressed: () => context.read<SpinCubit>().changeRadius(nextRadius),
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
            if (locationState is LocationRefreshError) {
              _showLocationRefreshErrorSnackBar(locationState.type);
              return;
            }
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
          listenWhen: (prev, curr) =>
              !prev.isAutoSuggestEnabled && curr.isAutoSuggestEnabled,
          listener: (context, _) => _onAutoSuggestEnabled(),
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
            switch (state) {
              case PlaceLoaded(selectedPlace: null):
                context.read<PlaceBloc>().add(const PickRandomPlace());
              case PlaceLoaded(
                :final places,
                :final selectedPlace?,
                :final fallbackKeyword,
              ):
                _startSpinAnimation(
                  places,
                  selectedPlace,
                  fallbackKeyword: fallbackKeyword,
                );
              case PlaceEmpty(:final radius):
                _showEmptyResultSnackBar(radius);
              case PlaceError(:final message):
                showAppSnackBar(
                  context,
                  message,
                  icon: Icons.error_outline_rounded,
                );
              case PlaceInitial() || PlaceLoading():
                break;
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

          if (locationState is LocationError) {
            return LocationErrorView(
              type: locationState.type,
              onRetry: _retryLocation,
              onOpenSettings: () => _openLocationSettings(locationState.type),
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
                  widget.mapBuilder?.call(
                        context,
                        LatLng(locationState.latitude, locationState.longitude),
                      ) ??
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
                      notice: _spinNotice,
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
