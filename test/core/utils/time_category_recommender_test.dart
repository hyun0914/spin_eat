import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/core/utils/time_category_recommender.dart';

void main() {
  const expectations = {
    5: KakaoCategories.convenience,
    6: KakaoCategories.cafe,
    10: KakaoCategories.cafe,
    11: KakaoCategories.restaurant,
    14: KakaoCategories.restaurant,
    15: KakaoCategories.cafe,
    16: KakaoCategories.cafe,
    17: KakaoCategories.restaurant,
    21: KakaoCategories.restaurant,
    22: KakaoCategories.convenience,
  };

  expectations.forEach((hour, category) {
    test('$hour시 → $category', () {
      expect(TimeCategoryRecommender.recommend(DateTime(2026, 12, 11, hour)), category);
      expect(TimeCategoryRecommender.recommend(DateTime(2026, 12, 11, hour, 59)), category);
    });
  });
}
