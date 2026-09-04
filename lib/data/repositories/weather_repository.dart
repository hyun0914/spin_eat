import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/kma_grid_converter.dart';
import '../models/weather_model.dart';

class WeatherRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0',
  ));

  Future<WeatherModel> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final grid = KmaGridConverter.fromLatLon(latitude: latitude, longitude: longitude);
    final baseDateTime = _resolveBaseDateTime(DateTime.now());

    final response = await _dio.get(
      '/getUltraSrtFcst',
      queryParameters: {
        // 공공데이터포털 인증키는 이미 URL 인코딩된 채로 발급되는 경우가 있어,
        // Dio가 queryParameters를 다시 인코딩하면서 깨지는 것을 방지하기 위해 디코딩 후 전달한다.
        'serviceKey': Uri.decodeComponent(AppConfig.weatherApiKey),
        'numOfRows': 60,
        'pageNo': 1,
        'dataType': 'JSON',
        'base_date': baseDateTime.date,
        'base_time': baseDateTime.time,
        'nx': grid.nx,
        'ny': grid.ny,
      },
    );

    final body = response.data['response']['body'];
    final items = (body['items']['item'] as List).cast<Map<String, dynamic>>();

    return WeatherModel.fromKmaItems(items);
  }

  _KmaBaseDateTime _resolveBaseDateTime(DateTime now) {
    // 초단기예보는 매시 30분에 생성되며 45분부터 API로 제공된다.
    final base = now.minute >= 45 ? now : now.subtract(const Duration(hours: 1));

    final date = '${base.year.toString().padLeft(4, '0')}'
        '${base.month.toString().padLeft(2, '0')}'
        '${base.day.toString().padLeft(2, '0')}';
    final time = '${base.hour.toString().padLeft(2, '0')}30';

    return _KmaBaseDateTime(date: date, time: time);
  }
}

class _KmaBaseDateTime {
  final String date;
  final String time;

  const _KmaBaseDateTime({required this.date, required this.time});
}
