import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../models/place_model.dart';

class PlaceRepository {
  /// 카카오 로컬 API의 페이지당 최대 결과 수.
  static const int pageSize = 15;

  /// 카카오 로컬 API가 제공하는 최대 페이지 수(15개 × 3페이지 = 45개).
  static const int maxPages = 3;

  final Dio _dio;

  PlaceRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://dapi.kakao.com',
              headers: {'Authorization': 'KakaoAK ${AppConfig.kakaoRestKey}'},
            ));

  Future<List<PlaceModel>> searchByCategory({
    required String categoryCode,
    required double x,
    required double y,
    required int radius,
  }) {
    return _fetchAllPages(
      '/v2/local/search/category.json',
      {
        'category_group_code': categoryCode,
        'x': x,
        'y': y,
        'radius': radius,
      },
    );
  }

  Future<List<PlaceModel>> searchByKeyword({
    required String query,
    required double x,
    required double y,
    required int radius,
    String? categoryCode,
  }) {
    return _fetchAllPages(
      '/v2/local/search/keyword.json',
      {
        'query': query,
        'x': x,
        'y': y,
        'radius': radius,
        'category_group_code': ?categoryCode,
      },
    );
  }

  /// 반경 내 결과를 가까운 순으로만 뽑지 않도록 정확도순으로 정렬하고,
  /// `meta.is_end`가 true가 되거나 [maxPages]에 도달할 때까지 페이지를 모은다.
  /// 페이지 사이에 같은 장소가 섞여 나올 수 있어 id 기준으로 중복을 제거한다.
  Future<List<PlaceModel>> _fetchAllPages(
    String path,
    Map<String, dynamic> query,
  ) async {
    final places = <PlaceModel>[];
    final seenIds = <String>{};

    for (var page = 1; page <= maxPages; page++) {
      final response = await _dio.get(
        path,
        queryParameters: {
          ...query,
          'sort': 'accuracy',
          'size': pageSize,
          'page': page,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final documents = (data['documents'] as List).cast<Map<String, dynamic>>();
      for (final json in documents) {
        final place = PlaceModel.fromJson(json);
        if (seenIds.add(place.id)) places.add(place);
      }

      final isEnd = (data['meta'] as Map<String, dynamic>?)?['is_end'] as bool? ?? true;
      if (isEnd) break;
    }

    return places;
  }
}
