part of 'spin_cubit.dart';

final class SpinState extends Equatable {
  /// 탐색 반경(m)
  final int radius;

  /// 선택된 카카오 카테고리 코드. 아직 정해지지 않았으면 빈 문자열.
  final String categoryCode;

  /// 날씨 기반으로 추천된 메뉴 키워드. 있으면 키워드 검색을 사용한다.
  final String? suggestedKeyword;

  /// 시간대·날씨 기반 카테고리 자동추천 사용 여부
  final bool isAutoSuggestEnabled;

  /// 뽑기 히스토리(지도 마커와 경로의 순서)
  final List<PlaceModel> history;

  const SpinState({
    this.radius = 500,
    this.categoryCode = '',
    this.suggestedKeyword,
    this.isAutoSuggestEnabled = true,
    this.history = const [],
  });

  bool get hasCategory => categoryCode.isNotEmpty;

  SpinState copyWith({
    int? radius,
    String? categoryCode,
    String? Function()? suggestedKeyword,
    bool? isAutoSuggestEnabled,
    List<PlaceModel>? history,
  }) {
    return SpinState(
      radius: radius ?? this.radius,
      categoryCode: categoryCode ?? this.categoryCode,
      suggestedKeyword: suggestedKeyword != null ? suggestedKeyword() : this.suggestedKeyword,
      isAutoSuggestEnabled: isAutoSuggestEnabled ?? this.isAutoSuggestEnabled,
      history: history ?? this.history,
    );
  }

  @override
  List<Object?> get props => [radius, categoryCode, suggestedKeyword, isAutoSuggestEnabled, history];
}
