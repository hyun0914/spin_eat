import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/errors/location_exception.dart';
import 'package:spin_eat/presentation/screens/home/widgets/location_error_view.dart';

void main() {
  Future<({int retry, int settings})> pumpAndTap(
    WidgetTester tester,
    LocationErrorType type,
    String buttonLabel,
  ) async {
    var retry = 0;
    var settings = 0;
    await tester.pumpWidget(MaterialApp(
      home: LocationErrorView(
        type: type,
        onRetry: () => retry++,
        onOpenSettings: () => settings++,
      ),
    ));
    await tester.tap(find.text(buttonLabel));
    return (retry: retry, settings: settings);
  }

  testWidgets('위치 서비스 꺼짐: 위치 설정 열기 + 다시 시도', (tester) async {
    final taps = await pumpAndTap(tester, LocationErrorType.serviceDisabled, '위치 설정 열기');
    expect(find.text('위치 서비스가 꺼져 있어요'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
    expect(taps.settings, 1);
  });

  testWidgets('권한 거부: 권한 허용하기를 누르면 다시 요청한다', (tester) async {
    final taps = await pumpAndTap(tester, LocationErrorType.permissionDenied, '권한 허용하기');
    expect(find.text('위치 권한이 필요해요'), findsOneWidget);
    expect(find.text('다시 시도'), findsNothing);
    expect(taps.retry, 1);
  });

  testWidgets('권한 영구 거부: 앱 설정 열기', (tester) async {
    final taps = await pumpAndTap(tester, LocationErrorType.permissionDeniedForever, '앱 설정 열기');
    expect(find.text('위치 권한이 꺼져 있어요'), findsOneWidget);
    expect(taps.settings, 1);
  });

  testWidgets('위치 못 찾음: 다시 시도', (tester) async {
    final taps = await pumpAndTap(tester, LocationErrorType.unavailable, '다시 시도');
    expect(find.text('현재 위치를 찾지 못했어요'), findsOneWidget);
    expect(taps.retry, 1);
  });
}
