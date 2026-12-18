import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rep_x/skill_academy/skill_academy_screen.dart';
import 'package:rep_x/skill_academy/skill_data.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Open every skill and stage from the Android catalog',
      (tester) async {
    final catalog = await SkillCatalog.load();
    expect(catalog.skills.length, 36);
    expect(catalog.validate(), isEmpty);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: Scaffold(
        body: SafeArea(
          child: SkillAcademyScreen(catalogFuture: Future.value(catalog)),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    var checkedStages = 0;
    for (final skill in catalog.skills) {
      final renderable = SkillGuide(skill.data, skill.defaults, skill.sources);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light(),
        home: SkillDetailScreen(skill: renderable, language: 'en'),
      ));
      await tester.pumpAndSettle();

      final detail = find.byKey(ValueKey('skill-detail-${skill.id}'));
      expect(detail, findsOneWidget, reason: skill.id);
      for (final stage in skill.stages) {
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData.light(),
          home: SkillStageScreen(
            skill: renderable,
            stage: stage,
            index: skill.stages.indexOf(stage),
            language: 'en',
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('stage-detail-${skill.id}-${stage.id}')),
            findsOneWidget,
            reason: '${skill.id}/${stage.id}');
        expect(tester.takeException(), isNull);
        checkedStages++;
      }
      debugPrint('Rendered ${skill.id} (${skill.stages.length} stages).');
    }
    expect(checkedStages, 138);
    debugPrint(
        'Verified Android navigation for 36 skill paths and 138 stages.');
  });
}
