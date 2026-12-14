class AppConfig {
  static const String kakaoNativeKey = String.fromEnvironment('KAKAO_NATIVE_KEY');
  static const String kakaoRestKey = String.fromEnvironment('KAKAO_REST_KEY');
  static const String kakaoJsKey = String.fromEnvironment('KAKAO_JS_KEY');
  static const String weatherApiKey = String.fromEnvironment('WEATHER_API_KEY');

  /// iOS에서 카카오 지도 웹뷰의 출처로 쓸 주소. 카카오 개발자센터 Web 플랫폼에 등록해야 한다.
  static const String kakaoMapIosBaseUrl = 'http://localhost';
}