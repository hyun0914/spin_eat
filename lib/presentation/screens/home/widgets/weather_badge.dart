import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/weather_model.dart';
import '../../../blocs/weather/weather_bloc.dart';

/// 지도 좌상단의 날씨 배지. 날씨를 불러오면 기온·하늘상태를 보여준다.
class WeatherBadge extends StatelessWidget {
  const WeatherBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: switch (state) {
          WeatherLoaded(:final weather) => _WeatherPill(
              key: const ValueKey('weather-pill'),
              weather: weather,
            ),
          WeatherError(:final message) => _WeatherErrorPill(
              key: const ValueKey('weather-error'),
              message: message,
            ),
          _ => const SizedBox.shrink(key: ValueKey('weather-empty')),
        },
      ),
    );
  }
}

class _WeatherPill extends StatefulWidget {
  const _WeatherPill({super.key, required this.weather});

  final WeatherModel weather;

  @override
  State<_WeatherPill> createState() => _WeatherPillState();
}

class _WeatherPillState extends State<_WeatherPill> {
  bool _expanded = false;

  IconData get _icon {
    final weather = widget.weather;
    if (weather.precipitationType == PrecipitationType.snow ||
        weather.precipitationType == PrecipitationType.rainSnow) {
      return Icons.ac_unit_rounded;
    }
    if (weather.isPrecipitating) {
      return Icons.water_drop_rounded;
    }
    switch (weather.skyCondition) {
      case SkyCondition.clear:
        return Icons.wb_sunny_rounded;
      case SkyCondition.mostlyCloudy:
        return Icons.wb_cloudy_rounded;
      case SkyCondition.overcast:
        return Icons.cloud_rounded;
      case SkyCondition.unknown:
        return Icons.cloud_outlined;
    }
  }

  String get _label {
    final weather = widget.weather;
    switch (weather.precipitationType) {
      case PrecipitationType.snow:
        return '눈';
      case PrecipitationType.rainSnow:
        return '진눈깨비';
      case PrecipitationType.rain:
      case PrecipitationType.shower:
        return '비';
      case PrecipitationType.none:
      case PrecipitationType.unknown:
        break;
    }
    switch (weather.skyCondition) {
      case SkyCondition.clear:
        return '맑음';
      case SkyCondition.mostlyCloudy:
        return '구름많음';
      case SkyCondition.overcast:
        return '흐림';
      case SkyCondition.unknown:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              '${widget.weather.temperature.round()}°',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: _expanded && _label.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        _label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : const SizedBox(width: 0, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}

/// 날씨를 불러오지 못했을 때의 배지. 탭하면 원인을 펼쳐 보여준다.
class _WeatherErrorPill extends StatefulWidget {
  const _WeatherErrorPill({super.key, required this.message});

  final String message;

  @override
  State<_WeatherErrorPill> createState() => _WeatherErrorPillState();
}

class _WeatherErrorPillState extends State<_WeatherErrorPill> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _expanded ? widget.message : '날씨 정보 없음',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
