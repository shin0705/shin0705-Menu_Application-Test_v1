import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:Menu_Application_Test_v3/main.dart'; // FoodApp이 정의된 main.dart

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // 앱 루트: FoodApp 클래스 사용
    await tester.pumpWidget(const FoodApp());

    // 앱 내에 '0' 텍스트가 있다고 가정 (기본 카운터)
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // '+' 버튼 탭
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // 카운터 증가 확인
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}