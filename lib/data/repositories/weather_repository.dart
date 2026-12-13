import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/kma_grid_converter.dart';
import '../models/weather_model.dart';

class WeatherRepository {
  final Dio _dio;

  /// 현재 시각. 테스트에서 기준 시각을 고정할 수 있게 주입받는다.
  final DateTime Function() _clock;

  WeatherRepository({Dio? dio, DateTime Function()? clock})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0',
            )),
        _clock = clock ?? DateTime.now;

  Future<WeatherModel> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final grid = KmaGridConverter.fromLatLon(latitude: latitude, longitude: longitude);
    final baseDateTime = resolveBaseDateTime(_clock());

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

    final items = _parseItems(response.data);
    return WeatherModel.fromKmaItems(items);
  }

  /// 기상청 API는 오류도 HTTP 200으로 내려주는 경우가 많아 resultCode로 판별한다.
  /// 인증키 오류는 JSON 대신 XML(OpenAPI_ServiceResponse)로 오기도 한다.
  List<Map<String, dynamic>> _parseItems(dynamic data) {
    if (data is! Map) {
      final text = data?.toString() ?? '';
      throw AppException(text.contains('SERVICE_KEY') ? AppErrorType.unauthorized : AppErrorType.server);
    }

    final body = data['response'] as Map?;
    final resultCode = (body?['header'] as Map?)?['resultCode']?.toString();
    switch (resultCode) {
      case '00':
        break;
      case '03':
        throw const AppException(AppErrorType.noResult);
      case '22':
        throw const AppException(AppErrorType.rateLimited);
      case '30':
      case '31':
      case '32':
        throw const AppException(AppErrorType.unauthorized);
      default:
        throw const AppException(AppErrorType.server);
    }

    // 데이터가 없으면 items가 빈 문자열("")로 오기도 하므로 타입을 하나씩 확인한다.
    final responseBody = body?['body'];
    final itemsWrapper = responseBody is Map ? responseBody['items'] : null;
    final rawItems = itemsWrapper is Map ? itemsWrapper['item'] : null;
    if (rawItems is! List || rawItems.isEmpty) {
      throw const AppException(AppErrorType.noResult);
    }
    return rawItems.whereType<Map>().map((item) => item.cast<String, dynamic>()).toList();
  }

  /// [now] 기준으로 조회 가능한 가장 최근 초단기예보의 발표 일자·시각을 구한다.
  /// 초단기예보는 매시 30분에 생성되며 45분부터 API로 제공되므로,
  /// 44분까지는 한 시간 전 발표분(자정 직후라면 전날 23:30)을 사용한다.
  @visibleForTesting
  static KmaBaseDateTime resolveBaseDateTime(DateTime now) {
    final base = now.minute >= 45 ? now : now.subtract(const Duration(hours: 1));

    final date = '${base.year.toString().padLeft(4, '0')}'
        '${base.month.toString().padLeft(2, '0')}'
        '${base.day.toString().padLeft(2, '0')}';
    final time = '${base.hour.toString().padLeft(2, '0')}30';

    return KmaBaseDateTime(date: date, time: time);
  }
}

/// 기상청 API의 base_date(yyyyMMdd), base_time(HHmm) 쌍.
class KmaBaseDateTime {
  final String date;
  final String time;

  const KmaBaseDateTime({required this.date, required this.time});
}
