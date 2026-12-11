import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/presentation/screens/home/widgets/spin_overlay.dart';

void main() {
  final place = PlaceModel.fromJson({'id': '1', 'place_name': '가게1'});

  testWidgets('대체 안내가 있으면 슬롯 위에 보여준다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SpinOverlay(place: place, spinIndex: 0, notice: '주변에 냉면 가게가 없어\n음식점 전체에서 골라요'),
    ));
    expect(find.text('주변에 냉면 가게가 없어\n음식점 전체에서 골라요'), findsOneWidget);
    expect(find.text('가게1'), findsOneWidget);
  });

  testWidgets('대체 안내가 없으면 안내 줄을 그리지 않는다', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SpinOverlay(place: place, spinIndex: 0)));
    expect(find.textContaining('전체에서 골라요'), findsNothing);
  });
}
