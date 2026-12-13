import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/constants/app_colors.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';
import 'package:spin_eat/presentation/screens/home/widgets/radius_selector.dart';

void main() {
  late SpinCubit cubit;

  setUp(() => cubit = SpinCubit());
  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: Scaffold(body: BlocProvider.value(value: cubit, child: const RadiusSelector())),
      ));

  /// 선택된 칩은 글자가 흰색이다.
  bool isSelected(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color == Colors.white;

  testWidgets('4개 반경을 보여주고 기본값 500m가 선택되어 있다', (tester) async {
    await pump(tester);

    for (final label in ['300m', '500m', '1km', '2km']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(isSelected(tester, '500m'), isTrue);
    expect(isSelected(tester, '2km'), isFalse);
  });

  testWidgets('2km를 탭하면 반경이 바뀌고 선택 표시가 옮겨간다', (tester) async {
    await pump(tester);

    await tester.tap(find.text('2km'));
    await tester.pumpAndSettle();

    expect(cubit.state.radius, 2000);
    expect(isSelected(tester, '2km'), isTrue);
    expect(tester.widget<Text>(find.text('500m')).style?.color, AppColors.textMuted);
  });

  test('nextRadius는 한 단계 넓은 반경을, 가장 넓으면 null을 돌려준다', () {
    expect(RadiusSelector.nextRadius(300), 500);
    expect(RadiusSelector.nextRadius(500), 1000);
    expect(RadiusSelector.nextRadius(1000), 2000);
    expect(RadiusSelector.nextRadius(2000), isNull);
    expect(RadiusSelector.labelOf(1000), '1km');
  });
}
