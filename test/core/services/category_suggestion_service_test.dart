import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/core/services/category_suggestion_service.dart';
import 'package:spin_eat/data/models/weather_model.dart';

WeatherModel _weather({
  double temperature = 20,
  SkyCondition sky = SkyCondition.clear,
  PrecipitationType precipitation = PrecipitationType.none,
}) =>
    WeatherModel(temperature: temperature, skyCondition: sky, precipitationType: precipitation);

DateTime _at(int hour) => DateTime(2026, 12, 11, hour);

void main() {
  const rainyFoods = ['칼국수', '파전', '수제비', '부대찌개', '전골'];

  group('비/눈', () {
    test('비가 오면 시간대와 관계없이 음식점 + 비 오는 날 메뉴', () {
      for (final hour in [8, 12, 15, 23]) {
        final result = CategorySuggestionService.resolve(
          now: _at(hour),
          weather: _weather(sky: SkyCondition.overcast, precipitation: PrecipitationType.rain),
        );
        expect(result.category, KakaoCategories.restaurant);
        expect(result.keyword, isIn(rainyFoods));
      }
    });

    test('눈이 와도 음식점 + 비 오는 날 메뉴', () {
      final result = CategorySuggestionService.resolve(
        now: _at(8),
        weather: _weather(temperature: -3, precipitation: PrecipitationType.snow),
      );
      expect(result.category, KakaoCategories.restaurant);
      expect(result.keyword, isIn(rainyFoods));
    });
  });

  group('더움(30도 이상)', () {
    final hot = _weather(temperature: 30);

    test('밥시간 → 음식점 + 시원한 메뉴', () {
      final result = CategorySuggestionService.resolve(now: _at(12), weather: hot);
      expect(result.category, KakaoCategories.restaurant);
      expect(result.keyword, isIn(['냉면', '콩국수', '막국수', '삼계탕', '초계국수']));
    });

    test('카페시간 → 카페 + 시원한 음료', () {
      final result = CategorySuggestionService.resolve(now: _at(15), weather: hot);
      expect(result.category, KakaoCategories.cafe);
      expect(result.keyword, isIn(['아이스아메리카노', '빙수', '스무디']));
    });

    test('야간 → 편의점 + 시원한 간식', () {
      final result = CategorySuggestionService.resolve(now: _at(23), weather: hot);
      expect(result.category, KakaoCategories.convenience);
      expect(result.keyword, isIn(['아이스크림', '냉커피', '슬러시']));
    });
  });

  group('추움(5도 이하)', () {
    final cold = _weather(temperature: 5);

    test('밥시간 → 음식점 + 따뜻한 메뉴', () {
      final result = CategorySuggestionService.resolve(now: _at(18), weather: cold);
      expect(result.category, KakaoCategories.restaurant);
      expect(result.keyword, isIn(['국밥', '찌개', '어묵탕', '닭한마리']));
    });

    test('카페시간 → 카페 + 따뜻한 음료', () {
      final result = CategorySuggestionService.resolve(now: _at(8), weather: cold);
      expect(result.category, KakaoCategories.cafe);
      expect(result.keyword, isIn(['따뜻한아메리카노', '초코라떼', '유자차']));
    });

    test('야간 → 편의점 + 따뜻한 간식', () {
      final result = CategorySuggestionService.resolve(now: _at(2), weather: cold);
      expect(result.category, KakaoCategories.convenience);
      expect(result.keyword, isIn(['어묵', '호빵', '즉석국물라면']));
    });
  });

  group('맑음 + 야간', () {
    test('22시~새벽 5시에는 카페로 바꾸지 않고 편의점을 유지한다', () {
      for (final hour in [22, 23, 0, 3, 5]) {
        final result = CategorySuggestionService.resolve(now: _at(hour), weather: _weather());
        expect(result.category, KakaoCategories.convenience, reason: '$hour시');
        expect(result.keyword, isNull);
      }
    });

    test('21시(저녁)는 시간대 기본값인 음식점 그대로', () {
      final result = CategorySuggestionService.resolve(now: _at(21), weather: _weather());
      expect(result.category, KakaoCategories.restaurant);
      expect(result.keyword, isNull);
    });
  });

  test('날씨가 null이면 시간대 추천만 사용하고 키워드는 없다', () {
    expect(CategorySuggestionService.resolve(now: _at(8)), (category: KakaoCategories.cafe, keyword: null));
    expect(CategorySuggestionService.resolve(now: _at(12)), (category: KakaoCategories.restaurant, keyword: null));
    expect(CategorySuggestionService.resolve(now: _at(23)), (category: KakaoCategories.convenience, keyword: null));
  });
}
