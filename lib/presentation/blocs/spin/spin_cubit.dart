import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/category_suggestion_service.dart';
import '../../../data/models/place_model.dart';

part 'spin_state.dart';

/// 홈 화면의 뽑기 조건(반경·카테고리·자동추천)과 뽑기 히스토리를 관리한다.
class SpinCubit extends Cubit<SpinState> {
  SpinCubit() : super(const SpinState());

  void changeRadius(int radius) {
    if (radius == state.radius) return;
    emit(state.copyWith(radius: radius));
  }

  /// 사용자가 카테고리를 직접 고르면 자동추천을 끄고 추천 키워드도 지운다.
  void selectCategory(String categoryCode) {
    emit(state.copyWith(
      categoryCode: categoryCode,
      suggestedKeyword: () => null,
      isAutoSuggestEnabled: false,
    ));
  }

  /// 자동추천을 켜거나 끈다. 켤 때는 이전 추천 키워드를 비워 새로 계산하게 한다.
  /// 끌 때는 지금 선택된 카테고리를 그대로 둔다.
  void toggleAutoSuggest() {
    final enable = !state.isAutoSuggestEnabled;
    emit(state.copyWith(
      isAutoSuggestEnabled: enable,
      suggestedKeyword: enable ? () => null : null,
    ));
  }

  /// 자동추천이 켜져 있을 때만 추천 결과를 반영한다. 반영했으면 true를 반환한다.
  bool applySuggestion(CategorySuggestion suggestion) {
    if (!state.isAutoSuggestEnabled) return false;
    emit(state.copyWith(
      categoryCode: suggestion.category,
      suggestedKeyword: () => suggestion.keyword,
    ));
    return true;
  }

  void addToHistory(PlaceModel place) {
    if (state.history.any((p) => p.id == place.id)) return;
    emit(state.copyWith(history: [...state.history, place]));
  }

  void clearHistory() {
    if (state.history.isEmpty) return;
    emit(state.copyWith(history: const []));
  }
}
