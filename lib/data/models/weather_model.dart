/// 기상청 SKY 코드(하늘상태): 1 맑음, 3 구름많음, 4 흐림
enum SkyCondition { clear, mostlyCloudy, overcast, unknown }

/// 기상청 PTY 코드(강수형태): 0 없음, 1 비, 2 비/눈, 3 눈, 4 소나기, 5~7 빗방울/눈날림
enum PrecipitationType { none, rain, rainSnow, snow, shower, unknown }

class WeatherModel {
  final double temperature;
  final SkyCondition skyCondition;
  final PrecipitationType precipitationType;

  const WeatherModel({
    required this.temperature,
    required this.skyCondition,
    required this.precipitationType,
  });

  bool get isPrecipitating => precipitationType != PrecipitationType.none;

  bool get isHot => temperature >= 30;

  bool get isCold => temperature <= 5;

  bool get isClear => skyCondition == SkyCondition.clear && !isPrecipitating;

  factory WeatherModel.fromKmaItems(List<Map<String, dynamic>> items) {
    String? valueOf(String category) {
      for (final item in items) {
        if (item['category'] == category) return item['fcstValue']?.toString();
      }
      return null;
    }

    return WeatherModel(
      temperature: double.tryParse(valueOf('T1H') ?? '') ?? 0,
      skyCondition: _parseSky(valueOf('SKY')),
      precipitationType: _parsePty(valueOf('PTY')),
    );
  }

  static SkyCondition _parseSky(String? code) {
    switch (code) {
      case '1':
        return SkyCondition.clear;
      case '3':
        return SkyCondition.mostlyCloudy;
      case '4':
        return SkyCondition.overcast;
      default:
        return SkyCondition.unknown;
    }
  }

  static PrecipitationType _parsePty(String? code) {
    switch (code) {
      case '0':
        return PrecipitationType.none;
      case '1':
        return PrecipitationType.rain;
      case '2':
        return PrecipitationType.rainSnow;
      case '3':
        return PrecipitationType.snow;
      case '4':
        return PrecipitationType.shower;
      case '5':
      case '6':
      case '7':
        return PrecipitationType.rain;
      default:
        return PrecipitationType.unknown;
    }
  }
}
