import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/constants/kakao_categories.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';
import 'package:spin_eat/presentation/screens/home/widgets/category_selector.dart';

void main() {
  late SpinCubit cubit;

  setUp(() => cubit = SpinCubit());
  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: BlocProvider.value(value: cubit, child: const CategorySelector()),
        ),
      ));

  testWidgets('처음에는 자동추천 ON, 탭하면 OFF', (tester) async {
    await pump(tester);
    expect(find.text('자동추천 ON'), findsOneWidget);

    await tester.tap(find.text('자동추천 ON'));
    await tester.pump();

    expect(find.text('자동추천 OFF'), findsOneWidget);
    expect(cubit.state.isAutoSuggestEnabled, isFalse);
  });

  testWidgets('카테고리를 직접 고르면 OFF가 되고, 토글로 다시 켤 수 있다', (tester) async {
    await pump(tester);

    await tester.tap(find.text('카페'));
    await tester.pump();
    expect(find.text('자동추천 OFF'), findsOneWidget);
    expect(cubit.state.categoryCode, KakaoCategories.cafe);

    await tester.tap(find.text('자동추천 OFF'));
    await tester.pump();
    expect(find.text('자동추천 ON'), findsOneWidget);
    expect(cubit.state.isAutoSuggestEnabled, isTrue);
  });
}
