import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/data/models/place_model.dart';
import 'package:spin_eat/presentation/blocs/spin/spin_cubit.dart';
import 'package:spin_eat/presentation/screens/home/widgets/history_header.dart';

PlaceModel _place(String id) => PlaceModel.fromJson({'id': id, 'place_name': '가게$id'});

void main() {
  late SpinCubit cubit;

  setUp(() => cubit = SpinCubit());
  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: Scaffold(body: BlocProvider.value(value: cubit, child: const HistoryHeader())),
      ));

  testWidgets('히스토리가 비었으면 개수와 초기화 버튼을 숨긴다', (tester) async {
    await pump(tester);

    expect(find.text('히스토리'), findsOneWidget);
    expect(find.text('초기화'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('뽑은 가게 수를 보여주고, 초기화를 누르면 비운다', (tester) async {
    await pump(tester);

    cubit
      ..addToHistory(_place('1'))
      ..addToHistory(_place('2'));
    await tester.pump();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('초기화'), findsOneWidget);

    await tester.tap(find.text('초기화'));
    await tester.pump();

    expect(cubit.state.history, isEmpty);
    expect(find.text('초기화'), findsNothing);
  });
}
