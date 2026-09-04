import '../constants/kakao_categories.dart';
import '../utils/time_category_recommender.dart';
import '../../data/models/weather_model.dart';

typedef CategorySuggestion = ({String category, String? keyword});

/// 시간대 추천과 날씨 추천을 결합해 최종 추천 카테고리(+키워드)를 결정한다.
///
/// 우선순위:
/// 1. 강수(비/눈) → 음식점 + 비 오는 날 음식 키워드로 시간대를 덮어쓴다.
/// 2. 더위(30도 이상)/추위(5도 이하) → 시간대 카테고리는 유지하되, 그 시간대에 맞는
///    더위/추위용 키워드를 얹는다.
/// 3. 맑고, 시간대 추천이 편의점(그 외 시간대)인 경우 → 카페로 보정한다.
/// 4. 그 외에는 시간대 추천을 그대로 사용한다.
class CategorySuggestionService {
  static const List<String> _rainyComfortFoods = ['칼국수', '파전', '수제비', '부대찌개', '전골'];

  static const List<String> _hotMealFoods = ['냉면', '콩국수', '막국수', '삼계탕', '초계국수'];
  static const List<String> _hotCafeMenus = ['아이스아메리카노', '빙수', '스무디'];
  static const List<String> _hotConvenienceSnacks = ['아이스크림', '냉커피', '슬러시'];

  static const List<String> _coldMealFoods = ['국밥', '찌개', '어묵탕', '닭한마리'];
  static const List<String> _coldCafeMenus = ['따뜻한아메리카노', '초코라떼', '유자차'];
  static const List<String> _coldConvenienceSnacks = ['어묵', '호빵', '즉석국물라면'];

  static CategorySuggestion resolve({required DateTime now, WeatherModel? weather}) {
    final timeCategory = TimeCategoryRecommender.recommend(now);

    if (weather == null) return (category: timeCategory, keyword: null);

    if (weather.isPrecipitating) {
      return (category: KakaoCategories.restaurant, keyword: _pick(_rainyComfortFoods));
    }

    if (weather.isHot) {
      return _withTimeKeyword(
        timeCategory,
        mealFoods: _hotMealFoods,
        cafeMenus: _hotCafeMenus,
        convenienceSnacks: _hotConvenienceSnacks,
      );
    }

    if (weather.isCold) {
      return _withTimeKeyword(
        timeCategory,
        mealFoods: _coldMealFoods,
        cafeMenus: _coldCafeMenus,
        convenienceSnacks: _coldConvenienceSnacks,
      );
    }

    if (weather.isClear && timeCategory == KakaoCategories.convenience) {
      return (category: KakaoCategories.cafe, keyword: null);
    }

    return (category: timeCategory, keyword: null);
  }

  static CategorySuggestion _withTimeKeyword(
    String timeCategory, {
    required List<String> mealFoods,
    required List<String> cafeMenus,
    required List<String> convenienceSnacks,
  }) {
    if (timeCategory == KakaoCategories.restaurant) {
      return (category: KakaoCategories.restaurant, keyword: _pick(mealFoods));
    }
    if (timeCategory == KakaoCategories.cafe) {
      return (category: KakaoCategories.cafe, keyword: _pick(cafeMenus));
    }
    return (category: KakaoCategories.convenience, keyword: _pick(convenienceSnacks));
  }

  static String _pick(List<String> options) => (List<String>.from(options)..shuffle()).first;
}
