import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/errors/app_exception.dart';

DioException _dio(DioExceptionType type, {int? status}) {
  final options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null ? null : Response(requestOptions: options, statusCode: status),
  );
}

void main() {
  test('DioException 타입별로 사용자용 에러 종류를 매핑한다', () {
    expect(AppException.from(_dio(DioExceptionType.connectionError)).type, AppErrorType.network);
    expect(AppException.from(_dio(DioExceptionType.receiveTimeout)).type, AppErrorType.timeout);
    expect(AppException.from(_dio(DioExceptionType.badResponse, status: 401)).type, AppErrorType.unauthorized);
    expect(AppException.from(_dio(DioExceptionType.badResponse, status: 403)).type, AppErrorType.unauthorized);
    expect(AppException.from(_dio(DioExceptionType.badResponse, status: 429)).type, AppErrorType.rateLimited);
    expect(AppException.from(_dio(DioExceptionType.badResponse, status: 503)).type, AppErrorType.server);
  });

  test('AppException은 그대로, 그 외 예외는 unknown으로 변환한다', () {
    expect(AppException.from(const AppException(AppErrorType.noResult)).type, AppErrorType.noResult);
    expect(AppException.from(Exception('boom')).type, AppErrorType.unknown);
  });

  test('메시지에 원본 예외 문자열이 노출되지 않는다', () {
    final message = AppException.from(_dio(DioExceptionType.badResponse, status: 401)).message;
    expect(message, contains('인증키'));
    expect(message, isNot(contains('DioException')));
  });
}
