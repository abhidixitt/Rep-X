import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rep_x/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Hindi selection localizes the app tabs and core screens',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RepXApp());
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.translate_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('कैलेंडर'), findsOneWidget);
    expect(find.text('व्यायाम'), findsOneWidget);
    expect(find.text('कौशल'), findsOneWidget);
    expect(find.text('सेटिंग्स'), findsOneWidget);
    expect(find.text('आज का लक्ष्य'), findsOneWidget);

    await tester.tap(find.text('व्यायाम'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('छाती').first);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('फ्लैट बारबेल बेंच प्रेस'), findsOneWidget);
    expect(find.text('इनक्लाइन बारबेल बेंच प्रेस'), findsOneWidget);
    await tester.tap(find.text('फ्लैट बारबेल बेंच प्रेस'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await tester.scrollUntilVisible(
      find.text('करने का तरीका'),
      420,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('करने का तरीका'), findsOneWidget);
    expect(find.textContaining('वज़न को छाती के मध्य की ओर'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('कौशल'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('स्किल अकैडमी'), findsOneWidget);
    expect(find.text('डेड हैंग और एक्टिव हैंग'), findsOneWidget);

    await tester.tap(find.text('सेटिंग्स'));
    await tester.pumpAndSettle();
    expect(find.text('साप्ताहिक योजना'), findsOneWidget);
    expect(find.text('हल्का · सेज हरा'), findsOneWidget);
    debugPrint('Verified Hindi app shell, exercises, Skills, and Settings.');
  });
}
