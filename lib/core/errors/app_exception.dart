import 'package:dio/dio.dart';

enum AppErrorType { network, timeout, unauthorized, rateLimited, noResult, server, unknown }

/// 화면에 그대로 보여줄 수 있는 사용자용 에러.
/// 저장소에서 직접 던지거나, [AppException.from]으로 DioException 등을 변환해 만든다.
class AppException implements Exception {
  final AppErrorType type;

  const AppException(this.type);

  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return AppException(_typeOfDio(error));
    return const AppException(AppErrorType.unknown);
  }

  static AppErrorType _typeOfDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppErrorType.timeout;
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return AppErrorType.network;
      case DioExceptionType.badResponse:
        return _typeOfStatus(e.response?.statusCode);
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return AppErrorType.unknown;
    }
  }

  static AppErrorType _typeOfStatus(int? statusCode) {
    if (statusCode == 401 || statusCode == 403) return AppErrorType.unauthorized;
    if (statusCode == 429) return AppErrorType.rateLimited;
    if (statusCode != null && statusCode >= 500) return AppErrorType.server;
    return AppErrorType.unknown;
  }

  String get message {
    switch (type) {
      case AppErrorType.network:
        return '네트워크에 연결할 수 없어요. 인터넷 연결을 확인해주세요.';
      case AppErrorType.timeout:
        return '응답이 늦어지고 있어요. 잠시 후 다시 시도해주세요.';
      case AppErrorType.unauthorized:
        return 'API 인증키가 올바르지 않아요. 키 설정을 확인해주세요.';
      case AppErrorType.rateLimited:
        return '요청이 너무 많아요. 잠시 후 다시 시도해주세요.';
      case AppErrorType.noResult:
        return '조회된 결과가 없어요.';
      case AppErrorType.server:
        return '서버에 일시적인 문제가 있어요. 잠시 후 다시 시도해주세요.';
      case AppErrorType.unknown:
        return '알 수 없는 오류가 발생했어요. 잠시 후 다시 시도해주세요.';
    }
  }

  @override
  String toString() => 'AppException($type)';
}
