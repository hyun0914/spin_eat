import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/data/repositories/place_repository.dart';

Map<String, dynamic> _doc(String id) => {
      'id': id,
      'place_name': '가게$id',
      'distance': '100',
      'x': '127.0',
      'y': '37.0',
    };

/// 페이지 번호별 응답을 돌려주고, 받은 요청 쿼리를 기록하는 가짜 Dio.
Dio _fakeDio(
  Map<int, Map<String, dynamic>> pages,
  List<Map<String, dynamic>> requests,
) {
  final dio = Dio();
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      requests.add(options.queryParameters);
      final page = options.queryParameters['page'] as int;
      handler.resolve(Response(requestOptions: options, statusCode: 200, data: pages[page]));
    },
  ));
  return dio;
}

void main() {
  test('is_end가 될 때까지 페이지를 모으고 id 기준으로 중복을 제거한다', () async {
    final requests = <Map<String, dynamic>>[];
    final repository = PlaceRepository(
      dio: _fakeDio({
        1: {
          'documents': [_doc('1'), _doc('2')],
          'meta': {'is_end': false},
        },
        2: {
          'documents': [_doc('2'), _doc('3')],
          'meta': {'is_end': true},
        },
      }, requests),
    );

    final places = await repository.searchByCategory(
      categoryCode: 'FD6',
      x: 127,
      y: 37,
      radius: 2000,
    );

    expect(places.map((p) => p.id), ['1', '2', '3']);
    expect(requests.length, 2);
    expect(requests.first['sort'], 'accuracy');
    expect(requests.first['size'], 15);
    expect(requests.map((q) => q['page']), [1, 2]);
  });

  test('is_end가 오지 않아도 최대 3페이지까지만 요청한다', () async {
    final requests = <Map<String, dynamic>>[];
    Map<String, dynamic> page(String prefix) => {
          'documents': [_doc('${prefix}a'), _doc('${prefix}b')],
          'meta': {'is_end': false},
        };
    final repository = PlaceRepository(
      dio: _fakeDio({1: page('1'), 2: page('2'), 3: page('3'), 4: page('4')}, requests),
    );

    final places = await repository.searchByKeyword(
      query: '냉면',
      x: 127,
      y: 37,
      radius: 2000,
      categoryCode: 'FD6',
    );

    expect(requests.length, PlaceRepository.maxPages);
    expect(places.length, 6);
    expect(requests.first['query'], '냉면');
    expect(requests.first['category_group_code'], 'FD6');
  });
}
