import '../constants/kakao_categories.dart';

/// 현재 시각을 기준으로 추천 카테고리를 반환한다.
class TimeCategoryRecommender {
  static String recommend(DateTime time) {
    final hour = time.hour;

    if (hour >= 6 && hour <= 10) return KakaoCategories.cafe;
    if (hour >= 11 && hour <= 14) return KakaoCategories.restaurant;
    if (hour >= 15 && hour <= 16) return KakaoCategories.cafe;
    if (hour >= 17 && hour <= 21) return KakaoCategories.restaurant;

    return KakaoCategories.convenience;
  }
}
