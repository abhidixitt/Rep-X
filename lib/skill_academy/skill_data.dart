import 'dart:convert';

import 'package:flutter/services.dart';

const academyLocales = ['en', 'hi', 'hinglish'];

class SkillDemo {
  const SkillDemo({
    this.asset,
    this.credit,
    this.licenseUrl,
    this.url,
    this.provider,
    this.anatomyGif = false,
    this.isReference = false,
  });

  factory SkillDemo.fromJson(Map<String, dynamic> json) => SkillDemo(
        asset: json['asset'] as String?,
        credit: json['credit'] as String?,
        licenseUrl: json['licenseUrl'] as String?,
        url: json['url'] as String?,
        provider: json['provider'] as String?,
        anatomyGif: json['anatomyGif'] == true,
        isReference: json['kind'] == 'reference',
      );

  final String? asset;
  final String? credit;
  final String? licenseUrl;
  final String? url;
  final String? provider;
  final bool anatomyGif;
  final bool isReference;
}

const academyFields = <String>[
  'name',
  'alternative_names',
  'difficulty',
  'intro',
  'appearance',
  'benefits',
  'primary_muscles',
  'supporting_muscles',
  'equipment',
  'alternatives',
  'beginner_start',
  'prerequisites',
  'mobility',
  'control',
  'readiness',
  'progression',
  'steps',
  'breathing',
  'supporting_exercises',
  'warmup',
  'mobility_prep',
  'practice',
  'rest',
  'frequency',
  'mistakes',
  'corrections',
  'advancement',
  'plateau',
  'easier',
  'harder',
  'recovery',
  'safety',
  'stop_signals',
  'tutorials',
  'sources',
];

String _display(dynamic value) {
  if (value == null) return '';
  if (value is List) return value.map((e) => e.toString()).join('\n');
  return value.toString();
}

String _localized(dynamic value, String language) {
  if (value is Map) {
    final selected = value[language] ?? value['en'];
    return _display(selected);
  }
  return _display(value);
}

bool isValidHttpsResource(String? value) {
  if (value == null || value.trim().isEmpty) return false;
  final uri = Uri.tryParse(value.trim());
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}

class SkillStage {
  const SkillStage(this.data);
  final Map<String, dynamic> data;

  String text(String key, String language) => _localized(data[key], language);
  String get id => data['id'] as String? ?? '';
  String get level => data['level'] as String? ?? '';
  String get demo => data['demo'] as String? ?? '';
  String goal(String language) => text('goal', language);
  String unlock(String language) => text('unlock', language);
}

class SkillGuide {
  const SkillGuide(this.data, this.defaults, this.sources,
      [this.demos = const {}]);
  final Map<String, dynamic> data;
  final Map<String, dynamic> defaults;
  final Map<String, Map<String, dynamic>> sources;
  final Map<String, SkillDemo> demos;

  String get id => data['id'] as String? ?? '';
  String get name => data['name'] as String? ?? '';
  String displayName(String language) {
    final localized = _localized(data['displayNames'], language);
    return localized.isEmpty ? name : localized;
  }

  int get order => data['order'] as int? ?? 0;
  int get tier => order <= 14 ? 1 : (order <= 24 ? 2 : 3);
  bool get compact => data['compact'] == true;
  bool get coachLedOnly => data['coachLedOnly'] == true;
  String get category => data['category'] as String? ?? '';
  String get difficulty => data['difficulty'] as String? ?? '';
  String get risk => data['risk'] as String? ?? 'standard';
  String get demoAction => data['demoAction'] as String? ?? '';
  SkillDemo? demonstration([SkillStage? stage]) =>
      demos[stage == null ? demoAction : stage.demo];
  List<String> get alternativeNames =>
      List<String>.from(data['alternativeNames'] as List? ?? const []);
  List<String> get equipment =>
      List<String>.from(data['equipment'] as List? ?? const []);
  List<String> get sourceIds =>
      List<String>.from(data['sourceIds'] as List? ?? const []);
  List<SkillStage> get stages => (data['stages'] as List? ?? const [])
      .map((e) => SkillStage(Map<String, dynamic>.from(e as Map)))
      .toList(growable: false);

  String text(String field, String language) {
    final content = Map<String, dynamic>.from(data['content'] as Map? ?? {});
    final raw = content[field] ?? defaults[field];
    return _localized(raw, language);
  }

  String field(String field, String language) {
    switch (field) {
      case 'name':
        return displayName(language);
      case 'alternative_names':
        return _display(alternativeNames);
      case 'difficulty':
        return difficulty;
      case 'equipment':
        return text('equipment_detail', language).isNotEmpty
            ? text('equipment_detail', language)
            : equipment.join(', ');
      case 'progression':
        return stages
            .map((s) => '${s.text('title', language)} — ${s.level}')
            .join('\n');
      case 'tutorials':
        return sourceIds
            .map((id) => sources[id]?['title']?.toString() ?? id)
            .join('\n');
      case 'sources':
        return sourceIds.map((id) {
          final source = sources[id];
          if (source == null) return id;
          final date = source['published'] ?? 'date not stated';
          return '${source['author'] ?? 'Source'} — ${source['title']} ($date)\n${source['url']}\nSupports: ${source['supports'] ?? ''}\nNotes: ${source['notes'] ?? ''}';
        }).join('\n\n');
      default:
        return text(field, language);
    }
  }

  List<String> searchTokens(String language) => <String>[
        name,
        displayName(language),
        category,
        ...alternativeNames,
        ...equipment,
        for (final stage in stages) ...[
          stage.text('title', language),
          if (language != 'en') stage.text('title', 'en'),
        ],
        field('primary_muscles', language),
        field('supporting_muscles', language),
      ];
}

class SkillCatalog {
  const SkillCatalog({
    required this.version,
    required this.defaults,
    required this.skills,
    required this.sources,
    required this.demos,
  });

  final int version;
  final Map<String, dynamic> defaults;
  final List<SkillGuide> skills;
  final Map<String, Map<String, dynamic>> sources;
  final Map<String, SkillDemo> demos;

  static Future<SkillCatalog> load() async {
    Future<Map<String, dynamic>> loadJson(String name) async =>
        jsonDecode(await rootBundle.loadString('assets/data/$name.json'))
            as Map<String, dynamic>;
    final [mediaJson, skillJson, sourceJson, library] = await Future.wait([
      loadJson('skill_demos'),
      loadJson('skill_academy_v1'),
      loadJson('skill_sources'),
      loadJson('skill_library'),
    ]);
    final demos = {
      ...mediaJson,
      ...(library['demos'] as Map<String, dynamic>),
    }.map((id, value) =>
        MapEntry(id, SkillDemo.fromJson(value as Map<String, dynamic>)));
    final sourceMap = <String, Map<String, dynamic>>{
      for (final raw in sourceJson['sources'] as List)
        (raw as Map<String, dynamic>)['id'] as String:
            Map<String, dynamic>.from(raw),
      ...(library['sources'] as Map<String, dynamic>)
          .cast<String, Map<String, dynamic>>(),
    };
    final defaults = Map<String, dynamic>.from(skillJson['defaults'] as Map);
    return SkillCatalog(
      version: library['version'] as int,
      defaults: defaults,
      sources: sourceMap,
      demos: demos,
      skills: (library['skills'] as List)
          .map((raw) => SkillGuide(
                Map<String, dynamic>.from(raw as Map),
                defaults,
                sourceMap,
                demos,
              ))
          .toList(growable: false),
    );
  }

  List<String> validate() {
    final issues = <String>[];
    for (final entry in demos.entries) {
      final demo = entry.value;
      if (demo.asset != null &&
          (!demo.asset!.startsWith('assets/sourced_skill_gifs/') ||
              demo.credit == null ||
              !isValidHttpsResource(demo.licenseUrl))) {
        issues.add('${entry.key} has an invalid asset or missing attribution.');
      }
      if (demo.url != null &&
          (!isValidHttpsResource(demo.url) || demo.provider == null)) {
        issues.add('${entry.key} has an invalid demo link or provider.');
      }
    }
    final ids = skills.map((s) => s.id).toSet();
    if (ids.length != skills.length) issues.add('Duplicate skill identifiers.');
    for (final entry in sources.entries) {
      final source = entry.value;
      if (!isValidHttpsResource(source['url']?.toString())) {
        issues.add('${entry.key} has an invalid or non-HTTPS URL.');
      }
      for (final field in ['title', 'author', 'supports']) {
        if ((source[field]?.toString() ?? '').trim().isEmpty) {
          issues.add('${entry.key} has no $field attribution.');
        }
      }
    }
    for (final skill in skills) {
      if (skill.sourceIds.isEmpty) issues.add('${skill.id} needs a source.');
      if (skill.demonstration() == null) {
        issues.add('${skill.id} has no demonstration entry.');
      }
      for (final sourceId in skill.sourceIds) {
        if (!sources.containsKey(sourceId)) {
          issues.add('${skill.id} references missing source $sourceId.');
        }
      }
      for (final language in academyLocales) {
        for (final field in academyFields) {
          if (skill.field(field, language).trim().isEmpty) {
            issues.add('${skill.id} has empty $field for $language.');
          }
        }
      }
      if (skill.stages.length < 2) {
        issues.add('${skill.id} needs at least two progression stages.');
      }
      final stageIds = skill.stages.map((e) => e.id).toSet();
      if (stageIds.length != skill.stages.length) {
        issues.add('${skill.id} has duplicate stage identifiers.');
      }
      for (final stage in skill.stages) {
        if (skill.demonstration(stage) == null) {
          issues.add('${skill.id}/${stage.id} has no movement demonstration.');
        }
        for (final language in academyLocales) {
          for (final field in [
            'title',
            'focus',
            'steps',
            'mistake',
            'criteria',
            'goal',
            'unlock'
          ]) {
            if (stage.text(field, language).trim().isEmpty) {
              issues.add(
                  '${skill.id}/${stage.id} has empty $field for $language.');
            }
          }
        }
      }
    }
    return issues;
  }
}

class StartingRecommendation {
  const StartingRecommendation({
    required this.stageIndex,
    required this.stopForSymptoms,
    required this.needsCoach,
  });

  final int stageIndex;
  final bool stopForSymptoms;
  final bool needsCoach;
}

StartingRecommendation assessSkillStart(
  SkillGuide skill,
  Map<String, bool> answers,
) {
  final stopForSymptoms = answers['pain'] == true;
  final needsCoach =
      (skill.risk == 'elite' || skill.coachLedOnly) && answers['coach'] != true;
  final hasFoundation = answers['gear'] == true &&
      answers['prep'] == true &&
      answers['exit'] == true &&
      answers['prior'] == true;
  var stageIndex = hasFoundation ? 1 : 0;
  if (skill.risk == 'high' && answers['coach'] != true) stageIndex = 0;
  if (needsCoach) stageIndex = 0;
  if (stopForSymptoms) stageIndex = 0;
  return StartingRecommendation(
    stageIndex: stageIndex.clamp(0, skill.stages.length - 1),
    stopForSymptoms: stopForSymptoms,
    needsCoach: needsCoach,
  );
}
