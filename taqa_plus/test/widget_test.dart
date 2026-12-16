import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqa_plus/widgets/taqa_logo.dart';

void main() {
  testWidgets('TaqaLogo widget renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: TaqaLogo(size: 100, showGlow: true),
          ),
        ),
      ),
    );
    expect(find.byType(TaqaLogo), findsOneWidget);
  });
}
