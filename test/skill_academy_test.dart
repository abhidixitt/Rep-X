import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_x/skill_academy/skill_academy_screen.dart';
import 'package:rep_x/skill_academy/skill_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('published skill catalog is complete, localised and source-linked',
      () async {
    final catalog = await SkillCatalog.load();
    expect(catalog.version, 3);
    expect(catalog.skills.map((skill) => skill.order),
        List.generate(36, (i) => i + 1));
    expect(catalog.skills.expand((skill) => skill.stages).length, 138);
    expect(catalog.sources.length, greaterThan(40));
    expect(catalog.validate(), isEmpty);
    expect(catalog.skills.map((e) => e.id).toSet().length, 36);
    expect(catalog.skills.every((e) => e.stages.length >= 3), isTrue);
    expect(
      catalog.skills.every((skill) => skill.stages.every((stage) =>
          stage.demo.isNotEmpty &&
          academyLocales.every((locale) =>
              stage.goal(locale).isNotEmpty &&
              stage.unlock(locale).isNotEmpty))),
      isTrue,
    );
    final pushUp = catalog.skills.firstWhere((s) => s.id == 'push_up');
    expect(pushUp.stages.map((stage) => stage.id), [
      'wall',
      'incline',
      'kneeling',
      'floor',
      'diamond',
    ]);
    expect(isValidHttpsResource('https://gmb.io/pull-ups/'), isTrue);
    expect(isValidHttpsResource('javascript:alert(1)'), isFalse);
    expect(isValidHttpsResource('https://'), isFalse);
    for (final skill in catalog.skills) {
      for (final locale in academyLocales) {
        expect(academyFields.length, 35);
        expect(
            academyFields
                .every((field) => skill.field(field, locale).trim().isNotEmpty),
            isTrue,
            reason: '${skill.id} should have all guide sections for $locale');
      }
    }
  });

  test('readiness gates stop symptoms and require coach for elite skills',
      () async {
    final catalog = await SkillCatalog.load();
    final pullUp = catalog.skills.firstWhere((s) => s.id == 'pull_up');
    final base = {
      'pain': false,
      'gear': true,
      'prep': true,
      'exit': true,
      'prior': true,
    };
    expect(assessSkillStart(pullUp, base).stageIndex, 1);
    expect(assessSkillStart(pullUp, {...base, 'pain': true}).stopForSymptoms,
        isTrue);
    expect(assessSkillStart(pullUp, {...base, 'exit': false}).stageIndex, 0);

    final oneArm =
        catalog.skills.firstWhere((s) => s.id == 'one_arm_handstand');
    expect(assessSkillStart(oneArm, {...base, 'coach': false}).stageIndex, 0);
    expect(
        assessSkillStart(oneArm, {...base, 'coach': false}).needsCoach, isTrue);
    expect(assessSkillStart(oneArm, {...base, 'coach': true}).stageIndex, 1);
    final rings = catalog.skills.firstWhere((s) => s.id == 'maltese_victorian');
    expect(rings.coachLedOnly, isTrue);
    expect(assessSkillStart(rings, base).needsCoach, isTrue);
  });

  test('downloaded GIFs decode and demo links use HTTPS', () async {
    final catalog = await SkillCatalog.load();
    final assets = catalog.demos.values
        .map((demo) => demo.asset)
        .whereType<String>()
        .toSet();
    expect(assets, isNotEmpty);
    for (final path in assets) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      ));
      try {
        expect(codec.frameCount, greaterThan(1), reason: path);
        final firstFrame = await codec.getNextFrame();
        expect(firstFrame.image.width, greaterThan(100), reason: path);
        firstFrame.image.dispose();
      } finally {
        codec.dispose();
      }
    }
    expect(catalog.demos['pull_up']!.url,
        'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pull-up.gif');
  });

  testWidgets(
      'Skill Academy search, guide detail and language switch work offline',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final loadedCatalog = await tester.runAsync(SkillCatalog.load);
    expect(loadedCatalog, isNotNull);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.light(),
      builder: (context, child) =>
          TickerMode(enabled: false, child: child ?? const SizedBox.shrink()),
      home: Scaffold(
          body: SkillAcademyScreen(catalogFuture: Future.value(loadedCatalog))),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('academy-home')), findsOneWidget);
    expect(find.text('Skill Academy'), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('skill-search')), 'biceps');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('skill-card-muscle_up')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('skill-card-muscle_up')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('skill-search')));
    await tester.enterText(find.byKey(const ValueKey('skill-search')), '');
    await tester.pumpAndSettle();
    final language = find.byKey(const ValueKey('academy-language'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1800));
    await tester.pumpAndSettle();
    await tester.tap(language);
    await tester.pumpAndSettle();
    await tester.tap(find.text('\u0939\u093f\u0928\u094d\u0926\u0940').last);
    await tester.pumpAndSettle();
    expect(
        find.text(
            '\u0938\u094d\u0915\u093f\u0932 \u0905\u0915\u0948\u0921\u092e\u0940'),
        findsOneWidget);

    final pullUp = loadedCatalog!.skills.firstWhere((s) => s.id == 'pull_up');
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.light(),
      builder: (context, child) =>
          TickerMode(enabled: false, child: child ?? const SizedBox.shrink()),
      home: SkillDetailScreen(skill: pullUp, language: 'en'),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('skill-detail-pull_up')), findsOneWidget);
    expect(find.text('MUSCLES THIS SKILL USES'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('PROGRESSION TREE'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('PROGRESSION TREE'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.light(),
      builder: (context, child) =>
          TickerMode(enabled: false, child: child ?? const SizedBox.shrink()),
      home: SkillStageScreen(
        skill: pullUp,
        stage: pullUp.stages.first,
        index: 0,
        language: 'en',
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Stage details'), findsOneWidget);
    expect(find.text('GOAL'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-source-demo')), findsOneWidget);
  });
}
