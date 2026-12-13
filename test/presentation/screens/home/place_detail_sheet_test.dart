import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/presentation/screens/home/widgets/place_detail_sheet.dart';

PlaceModel _place({String road = '서울 중구 세종대로 110', String phone = '02-120'}) => PlaceModel.fromJson({
      'id': '1',
      'place_name': '시청 칼국수',
      'category_name': '음식점 > 한식 > 국수',
      'road_address_name': road,
      'address_name': '서울 중구 태평로1가 31',
      'phone': phone,
      'distance': '120',
      'place_url': 'http://place.map.kakao.com/1',
    });

void main() {
  Future<void> pump(WidgetTester tester, PlaceModel place) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: PlaceDetailSheet(place: place))));

  testWidgets('가게 이름·카테고리·도로명 주소·전화·거리를 보여준다', (tester) async {
    await pump(tester, _place());

    expect(find.text('시청 칼국수'), findsOneWidget);
    expect(find.text('음식점 > 한식 > 국수'), findsOneWidget);
    expect(find.text('서울 중구 세종대로 110'), findsOneWidget);
    expect(find.text('02-120'), findsOneWidget);
    expect(find.text('120m 거리'), findsOneWidget);
    expect(find.text('카카오맵에서 보기'), findsOneWidget);
  });

  testWidgets('도로명 주소가 없으면 지번 주소를, 전화번호가 없으면 그 줄을 숨긴다', (tester) async {
    await pump(tester, _place(road: '', phone: ''));

    expect(find.text('서울 중구 태평로1가 31'), findsOneWidget);
    expect(find.byIcon(Icons.phone_outlined), findsNothing);
  });

  testWidgets('show로 바텀시트를 띄운다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => PlaceDetailSheet.show(context, _place()),
          child: const Text('열기'),
        ),
      ),
    ));

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaceDetailSheet), findsOneWidget);
    expect(find.text('시청 칼국수'), findsOneWidget);
  });
}
