import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/errors/app_exception.dart';
import 'package:spin_eat/data/models/weather_model.dart';
import 'package:spin_eat/data/repositories/weather_repository.dart';

/// 서울시청 좌표(격자 nx=60, ny=127)
const _lat = 37.5665;
const _lon = 126.9780;

Map<String, dynamic> _kmaResponse({String resultCode = '00', Object? items}) => {
      'response': {
        'header': {'resultCode': resultCode, 'resultMsg': 'TEST'},
        'body': {'dataType': 'JSON', 'items': items ?? '', 'totalCount': 0},
      },
    };

Map<String, dynamic> _item(String category, String fcstTime, String value) => {
      'baseDate': '20261214',
      'baseTime': '1330',
      'category': category,
      'fcstDate': '20261214',
      'fcstTime': fcstTime,
      'fcstValue': value,
      'nx': 60,
      'ny': 127,
    };

/// 정해진 응답(또는 오류)을 돌려주고, 받은 쿼리를 기록하는 가짜 Dio.
Dio _fakeDio({
  Object? data,
  DioException Function(RequestOptions options)? error,
  List<Map<String, dynamic>>? requests,
}) {
  final dio = Dio();
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      requests?.add(options.queryParameters);
      if (error != null) return handler.reject(error(options));
      handler.resolve(Response(requestOptions: options, statusCode: 200, data: data));
    },
  ));
  return dio;
}

WeatherRepository _repository(Dio dio) =>
    WeatherRepository(dio: dio, clock: () => DateTime(2026, 12, 14, 14, 20));

/// getCurrentWeather가 던진 오류를 화면에 보여줄 AppErrorType으로 바꿔 돌려준다.
Future<AppErrorType> _errorTypeOf(WeatherRepository repository) async {
  try {
    await repository.getCurrentWeather(latitude: _lat, longitude: _lon);
  } catch (e) {
    return AppException.from(e).type;
  }
  fail('예외가 발생해야 합니다');
}

void main() {
  group('getCurrentWeather 성공', () {
    test('기준 시각·격자 좌표로 요청하고, 가장 가까운 예보 시각의 값을 읽는다', () async {
      final requests = <Map<String, dynamic>>[];
      final repository = _repository(_fakeDio(
        requests: requests,
        data: _kmaResponse(items: {
          'item': [
            _item('T1H', '1400', '31'),
            _item('T1H', '1500', '29'),
            _item('SKY', '1400', '1'),
            _item('SKY', '1500', '4'),
            _item('PTY', '1400', '0'),
            _item('PTY', '1500', '1'),
          ],
        }),
      ));

      final weather = await repository.getCurrentWeather(latitude: _lat, longitude: _lon);

      expect(weather.temperature, 31);
      expect(weather.skyCondition, SkyCondition.clear);
      expect(weather.precipitationType, PrecipitationType.none);
      expect(weather.isHot, isTrue);

      final query = requests.single;
      expect(query['base_date'], '20261214');
      expect(query['base_time'], '1330');
      expect(query['nx'], 60);
      expect(query['ny'], 127);
      expect(query['dataType'], 'JSON');
    });
  });

  group('기상청이 HTTP 200으로 내려주는 오류', () {
    const cases = {
      '03': AppErrorType.noResult, // NO_DATA
      '22': AppErrorType.rateLimited, // 일일 트래픽 초과
      '30': AppErrorType.unauthorized, // 등록되지 않은 서비스키
      '31': AppErrorType.unauthorized, // 기한 만료된 서비스키
      '32': AppErrorType.unauthorized, // 등록되지 않은 IP
      '99': AppErrorType.server, // 기타 에러
    };

    cases.forEach((code, type) {
      test('resultCode $code → $type', () async {
        final repository = _repository(_fakeDio(data: _kmaResponse(resultCode: code)));
        expect(await _errorTypeOf(repository), type);
      });
    });

    test('정상 코드인데 items가 빈 문자열이면 결과 없음', () async {
      final repository = _repository(_fakeDio(data: _kmaResponse(items: '')));
      expect(await _errorTypeOf(repository), AppErrorType.noResult);
    });

    test('정상 코드인데 item 목록이 비어 있으면 결과 없음', () async {
      final repository = _repository(_fakeDio(data: _kmaResponse(items: {'item': []})));
      expect(await _errorTypeOf(repository), AppErrorType.noResult);
    });

    test('인증키 오류가 XML로 오면 인증키 오류', () async {
      const xml = '<OpenAPI_ServiceResponse><cmmMsgHeader>'
          '<errMsg>SERVICE ERROR</errMsg>'
          '<returnAuthMsg>SERVICE_KEY_IS_NOT_REGISTERED_ERROR</returnAuthMsg>'
          '<returnReasonCode>30</returnReasonCode>'
          '</cmmMsgHeader></OpenAPI_ServiceResponse>';
      final repository = _repository(_fakeDio(data: xml));
      expect(await _errorTypeOf(repository), AppErrorType.unauthorized);
    });

    test('알 수 없는 문자열 응답은 서버 오류', () async {
      final repository = _repository(_fakeDio(data: 'Unexpected errors'));
      expect(await _errorTypeOf(repository), AppErrorType.server);
    });
  });

  group('HTTP·네트워크 오류', () {
    test('401 응답은 인증키 오류', () async {
      final repository = _repository(_fakeDio(
        error: (options) => DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 401),
        ),
      ));
      expect(await _errorTypeOf(repository), AppErrorType.unauthorized);
    });

    test('연결 실패는 네트워크 오류', () async {
      final repository = _repository(_fakeDio(
        error: (options) => DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ));
      expect(await _errorTypeOf(repository), AppErrorType.network);
    });
  });

  group('resolveBaseDateTime', () {
    test('44분까지는 한 시간 전 30분 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 14, 44));
      expect(base.date, '20261211');
      expect(base.time, '1330');
    });

    test('45분부터는 같은 시각 30분 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 14, 45));
      expect(base.date, '20261211');
      expect(base.time, '1430');
    });

    test('자정 직후에는 전날 23:30 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 0, 10));
      expect(base.date, '20261210');
      expect(base.time, '2330');
    });

    test('1월 1일 자정 직후에는 전년도 12월 31일 23:30이 된다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2027, 1, 1, 0, 44));
      expect(base.date, '20261231');
      expect(base.time, '2330');
    });

    test('00:45부터는 당일 00:30 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 0, 45));
      expect(base.date, '20261211');
      expect(base.time, '0030');
    });
  });
}
