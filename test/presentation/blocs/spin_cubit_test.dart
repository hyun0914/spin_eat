import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';

PlaceModel _place(String id) => PlaceModel.fromJson({'id': id, 'place_name': '가게$id'});

void main() {
  late SpinCubit cubit;

  setUp(() => cubit = SpinCubit());
  tearDown(() => cubit.close());

  test('초기 상태는 반경 500m, 카테고리 미선택, 자동추천 켜짐', () {
    expect(cubit.state.radius, 500);
    expect(cubit.state.hasCategory, isFalse);
    expect(cubit.state.isAutoSuggestEnabled, isTrue);
  });

  test('자동추천이 켜져 있으면 추천 카테고리와 키워드를 반영한다', () {
    final applied = cubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '냉면'));

    expect(applied, isTrue);
    expect(cubit.state.categoryCode, KakaoCategories.restaurant);
    expect(cubit.state.suggestedKeyword, '냉면');
  });

  test('카테고리를 직접 고르면 자동추천이 꺼지고 이후 추천은 무시된다', () {
    cubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '냉면'));
    cubit.selectCategory(KakaoCategories.cafe);

    expect(cubit.state.categoryCode, KakaoCategories.cafe);
    expect(cubit.state.suggestedKeyword, isNull);
    expect(cubit.state.isAutoSuggestEnabled, isFalse);

    final applied = cubit.applySuggestion((category: KakaoCategories.convenience, keyword: null));
    expect(applied, isFalse);
    expect(cubit.state.categoryCode, KakaoCategories.cafe);
  });

  group('toggleAutoSuggest', () {
    test('켜져 있으면 끄고, 지금 선택된 카테고리와 키워드는 유지한다', () {
      cubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '냉면'));
      cubit.toggleAutoSuggest();

      expect(cubit.state.isAutoSuggestEnabled, isFalse);
      expect(cubit.state.categoryCode, KakaoCategories.restaurant);
      expect(cubit.state.suggestedKeyword, '냉면');
    });

    test('끈 뒤에는 추천을 무시한다', () {
      cubit.toggleAutoSuggest();
      final applied = cubit.applySuggestion((category: KakaoCategories.cafe, keyword: null));

      expect(applied, isFalse);
      expect(cubit.state.hasCategory, isFalse);
    });

    test('직접 선택으로 꺼진 뒤 다시 켜면 추천이 반영된다', () {
      cubit.selectCategory(KakaoCategories.mart);
      cubit.toggleAutoSuggest();

      expect(cubit.state.isAutoSuggestEnabled, isTrue);

      final applied = cubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '국밥'));
      expect(applied, isTrue);
      expect(cubit.state.categoryCode, KakaoCategories.restaurant);
      expect(cubit.state.suggestedKeyword, '국밥');
    });

    test('다시 켤 때 이전 추천 키워드를 비운다', () {
      cubit.applySuggestion((category: KakaoCategories.restaurant, keyword: '냉면'));
      cubit.toggleAutoSuggest();
      cubit.toggleAutoSuggest();

      expect(cubit.state.isAutoSuggestEnabled, isTrue);
      expect(cubit.state.suggestedKeyword, isNull);
    });
  });

  test('히스토리는 같은 가게를 중복 추가하지 않고, 초기화하면 비워진다', () {
    cubit.addToHistory(_place('1'));
    cubit.addToHistory(_place('2'));
    cubit.addToHistory(_place('1'));

    expect(cubit.state.history.map((p) => p.id), ['1', '2']);

    cubit.clearHistory();
    expect(cubit.state.history, isEmpty);
  });

  test('반경을 바꾼다', () {
    cubit.changeRadius(2000);
    expect(cubit.state.radius, 2000);
  });
}
