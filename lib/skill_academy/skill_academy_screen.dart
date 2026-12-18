import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'skill_data.dart';

const _ink = Color(0xFFF6F7F4);
const _panel = Color(0xFFFFFFFF);
const _raised = Color(0xFFEEF2ED);
const _blue = Color(0xFF587461);
const _cyan = Color(0xFF587461);
const _muted = Color(0xFF6B746C);
const _channel = MethodChannel('com.repx.personal/skill_academy');

const _muscleMaps = <String, List<String>>{
  'pull_up': [
    'assets/anatomy/muscle_maps/upper-back__plus__biceps__trapezius.svg'
  ],
  'push_up': ['assets/anatomy/muscle_maps/chest__plus__deltoids__triceps.svg'],
  'planche': ['assets/anatomy/muscle_maps/chest__plus__deltoids__triceps.svg'],
  'muscle_up': [
    'assets/anatomy/muscle_maps/trapezius__upper-back__plus__abs__biceps__deltoids.svg',
    'assets/anatomy/muscle_maps/triceps__plus__chest__deltoids.svg',
  ],
  'elbow_lever': [
    'assets/anatomy/muscle_maps/chest__plus__abs__deltoids__triceps.svg'
  ],
  'handstand': [
    'assets/anatomy/muscle_maps/deltoids__plus__trapezius__triceps.svg'
  ],
  'one_arm_handstand': [
    'assets/anatomy/muscle_maps/deltoids__plus__trapezius__triceps.svg',
    'assets/anatomy/muscle_maps/abs__plus__obliques.svg',
  ],
};

String _ui(String language, String key) {
  const values = <String, Map<String, String>>{
    'difficulty': {
      'en': 'Difficulty',
      'hi': 'कठिनाई',
      'hinglish': 'Difficulty'
    },
    'demoTitle': {
      'en': 'Exercise demo',
      'hi': 'अभ्यास का प्रदर्शन',
      'hinglish': 'Exercise demo'
    },
    'originalGif': {
      'en': 'View the anatomy GIF',
      'hi': 'मांसपेशियों वाली चलती तस्वीर देखें',
      'hinglish': 'Anatomy GIF dekho'
    },
    'coachDemo': {
      'en': 'View the source demonstration',
      'hi': 'मूल प्रदर्शन देखें',
      'hinglish': 'Original demo dekho'
    },
    'opensOnline': {
      'en': 'Opens online',
      'hi': 'इंटरनेट की ज़रूरत है',
      'hinglish': 'Online khulega'
    },
    'positionReference': {
      'en': 'View the position reference',
      'hi': 'मुद्रा का संदर्भ देखें',
      'hinglish': 'Position reference dekho'
    },
    'tier1': {
      'en': 'Foundations',
      'hi': 'बुनियादी कौशल',
      'hinglish': 'Buniyadi skills'
    },
    'tier2': {
      'en': 'Intermediate',
      'hi': 'मध्य स्तर',
      'hinglish': 'Intermediate'
    },
    'tier3': {
      'en': 'Advanced & elite',
      'hi': 'उन्नत और एलीट',
      'hinglish': 'Advanced aur elite'
    },
    'noSkills': {
      'en': 'No skills match these filters.',
      'hi': 'इस खोज में कोई कौशल नहीं मिला।',
      'hinglish': 'In filters mein koi skill nahi mila.'
    },
    'demoMissing': {
      'en': 'A verified clip is unavailable for this movement.',
      'hi': 'इस अभ्यास की पुष्टि की गई चलती तस्वीर उपलब्ध नहीं है।',
      'hinglish': 'Is movement ka verified clip available nahi hai.'
    },
    'demoUnavailable': {
      'en': 'The demo could not be loaded.',
      'hi': 'डेमो लोड नहीं हो पाया।',
      'hinglish': 'Demo load nahi hua.'
    },
    'playDemo': {'en': 'Play', 'hi': 'चलाएँ', 'hinglish': 'Chalao'},
    'pauseDemo': {'en': 'Pause', 'hi': 'रोकें', 'hinglish': 'Roko'},
    'replayDemo': {
      'en': 'Replay',
      'hi': 'फिर चलाएँ',
      'hinglish': 'Phir chalao'
    },
    'stageGoal': {'en': 'GOAL', 'hi': 'लक्ष्य', 'hinglish': 'GOAL'},
    'unlockNext': {
      'en': 'MOVE ON WHEN',
      'hi': 'आगे तब बढ़ें',
      'hinglish': 'AAGE TAB BADHO'
    },
    'stageExercise': {'en': 'EXERCISE', 'hi': 'अभ्यास', 'hinglish': 'EXERCISE'},
    'yourPath': {
      'en': 'Your progression',
      'hi': 'आपका प्रोग्रेशन',
      'hinglish': 'Aapka progression'
    },
    'title': {
      'en': 'Skill Academy',
      'hi': 'स्किल अकैडमी',
      'hinglish': 'Skill Academy'
    },
    'tagline': {
      'en': 'Learn the movement. Earn the next step.',
      'hi': 'मूवमेंट सीखें। अगला स्तर पाएँ।',
      'hinglish': 'Movement seekho. Agla step earn karo.'
    },
    'featured': {
      'en': 'FEATURED PATHWAYS',
      'hi': 'खास प्रोग्रेशन',
      'hinglish': 'FEATURED PATHWAYS'
    },
    'categories': {
      'en': 'SKILL CATEGORIES',
      'hi': 'स्किल कैटेगरी',
      'hinglish': 'SKILL CATEGORIES'
    },
    'search': {
      'en': 'Search skills, muscles or equipment',
      'hi': 'स्किल, मसल या उपकरण खोजें',
      'hinglish': 'Skill, muscle ya equipment search karo'
    },
    'filters': {
      'en': 'Filter by level',
      'hi': 'लेवल से फ़िल्टर',
      'hinglish': 'Level filter'
    },
    'gear': {'en': 'Equipment', 'hi': 'उपकरण', 'hinglish': 'Equipment'},
    'all': {'en': 'All', 'hi': 'सभी', 'hinglish': 'All'},
    'beginner': {
      'en': 'Beginner picks',
      'hi': 'शुरुआती सुझाव',
      'hinglish': 'Beginner picks'
    },
    'assessment': {
      'en': 'Find Your Starting Level',
      'hi': 'अपना शुरुआती स्तर जानें',
      'hinglish': 'Apna starting level jaan lo'
    },
    'assessmentSub': {
      'en': 'A short offline check for each skill',
      'hi': 'हर स्किल के लिए छोटा ऑफलाइन चेक',
      'hinglish': 'Har skill ke liye short offline check'
    },
    'library': {
      'en': 'ALL VERIFIED SKILLS',
      'hi': 'सभी सत्यापित स्किल',
      'hinglish': 'ALL VERIFIED SKILLS'
    },
    'resources': {
      'en': 'TRUSTED RESOURCES',
      'hi': 'विश्वसनीय गाइड',
      'hinglish': 'TRUSTED RESOURCES'
    },
    'chooseSkill': {
      'en': 'Choose a skill',
      'hi': 'स्किल चुनें',
      'hinglish': 'Skill chuno'
    },
    'primary': {
      'en': 'PRIMARY TARGET',
      'hi': 'मुख्य मसल',
      'hinglish': 'PRIMARY TARGET'
    },
    'supporting': {
      'en': 'SUPPORTING',
      'hi': 'सहायक मसल',
      'hinglish': 'SUPPORTING'
    },
    'riskHigh': {
      'en': 'HIGH LOAD Â· COACHING ADVISED',
      'hi': 'अधिक लोड · कोच की सलाह',
      'hinglish': 'HIGH LOAD Â· COACH recommended'
    },
    'riskElite': {
      'en': 'ELITE SKILL Â· QUALIFIED COACH REQUIRED',
      'hi': 'एलीट स्किल · योग्य कोच ज़रूरी',
      'hinglish': 'ELITE SKILL Â· Qualified coach zaroori'
    },
    'guide': {
      'en': 'SKILL OVERVIEW',
      'hi': 'स्किल परिचय',
      'hinglish': 'SKILL OVERVIEW'
    },
    'muscles': {
      'en': 'MUSCLES THIS SKILL USES',
      'hi': 'इस स्किल में काम करने वाली मसल',
      'hinglish': 'IS SKILL MEIN KAAM KARNE WALI MUSCLES'
    },
    'setup': {
      'en': 'EQUIPMENT & OPTIONS',
      'hi': 'उपकरण और विकल्प',
      'hinglish': 'EQUIPMENT AUR OPTIONS'
    },
    'starting': {
      'en': 'WHERE TO START',
      'hi': 'कहाँ से शुरू करें',
      'hinglish': 'KAHAN SE START KAREIN'
    },
    'steps': {
      'en': 'HOW TO PRACTISE',
      'hi': 'अभ्यास कैसे करें',
      'hinglish': 'PRACTICE KAISE KAREIN'
    },
    'train': {
      'en': 'PRACTICE PLAN',
      'hi': 'अभ्यास योजना',
      'hinglish': 'PRACTICE PLAN'
    },
    'form': {
      'en': 'FORM CHECKS',
      'hi': 'फॉर्म जाँच',
      'hinglish': 'FORM CHECKS'
    },
    'variations': {
      'en': 'EASIER & HARDER OPTIONS',
      'hi': 'आसान और कठिन विकल्प',
      'hinglish': 'EASY AUR HARD OPTIONS'
    },
    'recoverySafety': {
      'en': 'RECOVERY & KEY NOTES',
      'hi': 'रिकवरी और ज़रूरी बातें',
      'hinglish': 'RECOVERY AUR ZAROORI BAATEIN'
    },
    'progression': {
      'en': 'PROGRESSION TREE',
      'hi': 'प्रोग्रेशन ट्री',
      'hinglish': 'PROGRESSION TREE'
    },
    'resourcesSection': {
      'en': 'SOURCES & INSTRUCTION',
      'hi': 'स्रोत और निर्देश',
      'hinglish': 'SOURCES AUR INSTRUCTION'
    },
    'listen': {
      'en': 'Listen to guide',
      'hi': 'गाइड सुनें',
      'hinglish': 'Guide suno'
    },
    'play': {'en': 'Play', 'hi': 'चलाएँ', 'hinglish': 'Play'},
    'repeat': {'en': 'Repeat', 'hi': 'दोहराएँ', 'hinglish': 'Repeat'},
    'stop': {'en': 'Stop', 'hi': 'रोकें', 'hinglish': 'Stop'},
    'speed': {'en': 'Speed', 'hi': 'गति', 'hinglish': 'Speed'},
    'voiceNote': {
      'en':
          'Uses an installed device voice. Hinglish uses the closest available Hindi or en-IN voice.',
      'hi':
          'डिवाइस में मौजूद आवाज़ उपयोग होती है। Hinglish के लिए उपलब्ध Hindi या en-IN आवाज़ चुनी जाती है।',
      'hinglish':
          'Device ki installed voice use hoti hai. Hinglish ke liye closest Hindi ya en-IN voice use hoti hai.'
    },
    'voiceMissing': {
      'en':
          'No compatible voice is available on this device. Install an offline voice in Android text-to-speech settings.',
      'hi':
          'इस डिवाइस पर सही आवाज़ उपलब्ध नहीं है। Android टेक्स्ट-टू-स्पीच सेटिंग में ऑफलाइन आवाज़ जोड़ें।',
      'hinglish':
          'Is device par compatible voice nahi hai. Android TTS settings mein offline voice install karo.'
    },
    'open': {
      'en': 'Open trusted guide',
      'hi': 'विश्वसनीय गाइड खोलें',
      'hinglish': 'Trusted guide kholo'
    },
    'language': {
      'en': 'Guide language',
      'hi': 'गाइड की भाषा',
      'hinglish': 'Guide language'
    },
    'risk': {
      'en': 'Risk & coaching',
      'hi': 'जोखिम और कोचिंग',
      'hinglish': 'Risk aur coaching'
    },
    'startTest': {
      'en': 'Check my starting level',
      'hi': 'मेरा स्तर जाँचें',
      'hinglish': 'Mera level check karo'
    },
    'questionTitle': {
      'en': 'Starting level check',
      'hi': 'शुरुआती स्तर जाँच',
      'hinglish': 'Starting level check'
    },
    'painQ': {
      'en': 'Do you have pain or concerning symptoms during these movements?',
      'hi': 'क्या इन मूवमेंट में दर्द या चिंताजनक लक्षण हैं?',
      'hinglish': 'Kya in movements mein pain ya concerning symptoms hain?'
    },
    'gearQ': {
      'en': 'Do you have the required equipment or a safe listed alternative?',
      'hi': 'क्या सही उपकरण या सुरक्षित विकल्प उपलब्ध है?',
      'hinglish': 'Required equipment ya safe alternative hai?'
    },
    'prepQ': {
      'en':
          'Can you practise the foundation exercises with control and no pain?',
      'hi': 'क्या फाउंडेशन अभ्यास कंट्रोल से और बिना दर्द कर सकते हैं?',
      'hinglish': 'Foundation exercises control aur pain-free kar sakte ho?'
    },
    'exitQ': {
      'en': 'Can you enter and leave this practice position safely?',
      'hi': 'क्या इस पोज़िशन में सुरक्षित आ और बाहर जा सकते हैं?',
      'hinglish': 'Is position mein safely enter aur exit kar sakte ho?'
    },
    'priorQ': {
      'en': 'Have you practised the prerequisite movements before?',
      'hi': 'क्या आपने पहले तैयारी वाले मूवमेंट किए हैं?',
      'hinglish': 'Kya prerequisites pehle practice kiye hain?'
    },
    'coachQ': {
      'en':
          'Do you have a qualified coach or spotter for this high-risk skill?',
      'hi': 'क्या इस कठिन स्किल के लिए योग्य कोच या स्पॉटर है?',
      'hinglish': 'Is high-risk skill ke liye qualified coach/spotter hai?'
    },
    'yes': {'en': 'Yes', 'hi': 'हाँ', 'hinglish': 'Haan'},
    'no': {'en': 'Not yet', 'hi': 'अभी नहीं', 'hinglish': 'Abhi nahi'},
    'check': {
      'en': 'Show recommendation',
      'hi': 'सुझाव दिखाएँ',
      'hinglish': 'Recommendation dekho'
    },
    'result': {
      'en': 'YOUR STARTING POINT',
      'hi': 'आपका शुरुआती स्टेप',
      'hinglish': 'AAPKA STARTING POINT'
    },
    'painResult': {
      'en':
          'Do not practise this skill now. Stop the movement that causes symptoms. This tool cannot assess or diagnose you; seek a qualified health professional if symptoms persist or concern you.',
      'hi':
          'अभी इस स्किल का अभ्यास न करें। जिस मूवमेंट से लक्षण हों उसे रोकें। यह टूल जाँच या निदान नहीं करता; लक्षण बने रहें या चिंता हो तो योग्य स्वास्थ्य विशेषज्ञ से बात करें।',
      'hinglish':
          'Abhi yeh skill practice mat karo. Symptoms wala movement roko. Yeh tool diagnosis nahi karta; symptoms rahein ya concern ho to qualified health professional se baat karo.'
    },
    'recommend': {
      'en':
          'Based on your answers, begin here. Reps alone do not establish readiness. Move one stage at a time and stop if symptoms appear.',
      'hi':
          'आपके जवाबों के आधार पर यहाँ से शुरू करें। सिर्फ रेप से तैयारी तय नहीं होती। एक बार में एक स्टेज बढ़ें और लक्षण हों तो रुकें।',
      'hinglish':
          'Answers ke basis par yahan se start karo. Sirf reps readiness nahi batate. Ek stage at a time aur symptoms par stop.'
    },
    'coachNeeded': {
      'en':
          'Without a qualified coach, stay with the foundation stage. Do not attempt the advanced skill.',
      'hi':
          'योग्य कोच न हो तो फाउंडेशन स्टेज पर रहें। कठिन स्किल का प्रयास न करें।',
      'hinglish':
          'Qualified coach na ho to foundation par raho. Advanced skill attempt mat karo.'
    },
    'stage': {
      'en': 'Stage details',
      'hi': 'स्टेज की जानकारी',
      'hinglish': 'Stage details'
    },
    'purpose': {'en': 'Purpose', 'hi': 'उद्देश्य', 'hinglish': 'Purpose'},
    'execution': {'en': 'Steps', 'hi': 'स्टेप', 'hinglish': 'Steps'},
    'commonMistake': {
      'en': 'Common mistake',
      'hi': 'आम गलती',
      'hinglish': 'Common mistake'
    },
    'advanceWhen': {
      'en': 'Advance when',
      'hi': 'आगे कब बढ़ें',
      'hinglish': 'Kab advance karein'
    },
    'offline': {
      'en':
          'Core guides and progression are stored on this device. External guides need internet.',
      'hi':
          'मुख्य गाइड और प्रोग्रेशन डिवाइस में हैं। बाहरी गाइड के लिए इंटरनेट चाहिए।',
      'hinglish':
          'Core guides/progression device par hain. External guides ke liye internet chahiye.'
    },
    'artNote': {
      'en':
          'Anatomy map: Anatome Apache-2.0 artwork with MIT-licensed anatomy paths. It shows muscle regions, not a movement demonstration.',
      'hi':
          'एनाटॉमी मैप: Anatome Apache-2.0 कला और MIT लाइसेंस वाली मसल आकृतियाँ। यह मसल क्षेत्र दिखाता है, मूवमेंट डेमो नहीं।',
      'hinglish':
          'Anatomy map: Anatome Apache-2.0 art aur MIT-licensed anatomy paths. Yeh muscle area dikhata hai, movement demo nahi.'
    },
    'notPublished': {
      'en':
          'More skills are still being researched. They are hidden until their progression and sources are verified.',
      'hi':
          'बाकी स्किल पर शोध जारी है। प्रोग्रेशन और स्रोत जाँचने तक वे छिपी रहेंगी।',
      'hinglish':
          'Baaki skills par research chal rahi hai. Progression/source verify hone tak hidden hain.'
    },
    'resourceTitle': {
      'en': 'Verified coaching and learning resources',
      'hi': 'सत्यापित कोचिंग और सीखने के संसाधन',
      'hinglish': 'Verified coaching aur learning resources'
    },
    'resourceBody': {
      'en':
          'Each skill page lists sources, access dates, supported claims and notes.',
      'hi':
          'हर स्किल पेज पर स्रोत, देखने की तारीख, समर्थित जानकारी और नोट दिए गए हैं।',
      'hinglish':
          'Har skill page par sources, access date, supported claims aur notes diye hain.'
    },
    'invalidLink': {
      'en': 'This resource link is invalid.',
      'hi': 'इस संसाधन का लिंक सही नहीं है।',
      'hinglish': 'Is resource ka link valid nahi hai.'
    },
    'visualDemo': {
      'en': 'VISUAL INSTRUCTION',
      'hi': 'दृश्य निर्देश',
      'hinglish': 'VISUAL INSTRUCTION'
    },
    'visualNote': {
      'en':
          'The muscle map is available offline. Open a verified coaching resource below for movement footage or illustrated setup; external pages need internet.',
      'hi':
          'मसल मैप ऑफलाइन है। मूवमेंट वीडियो या चित्रों वाले सेटअप के लिए नीचे सत्यापित कोचिंग गाइड खोलें; बाहरी पेज के लिए इंटरनेट चाहिए।',
      'hinglish':
          'Muscle map offline hai. Movement footage/illustrated setup ke liye neeche verified guide kholo; external page ko internet chahiye.'
    },
  };
  return values[key]?[language] ?? values[key]?['en'] ?? key;
}

String _categoryLabel(String value, String language) {
  if (language == 'en') return value;
  const hindi = {
    'Pulling': 'पुलिंग',
    'Pushing': 'पुशिंग',
    'Muscle-Up': 'मसल-अप',
    'Handstand': 'हैंडस्टैंड',
    'Lever & Balance': 'लीवर और बैलेंस',
    'Balance': 'संतुलन',
    'Core': 'कोर',
    'Legs': 'पैर',
    'Rings': 'रिंग',
    'Levers': 'लीवर',
  };
  const hinglish = {
    'Pulling': 'Pulling',
    'Pushing': 'Pushing',
    'Muscle-Up': 'Muscle-Up',
    'Handstand': 'Handstand',
    'Lever & Balance': 'Lever aur Balance',
  };
  return (language == 'hi' ? hindi : hinglish)[value] ?? value;
}

String _difficultyLabel(String value, String language) {
  if (language == 'hi') {
    return const {
          'Beginner': 'शुरुआती',
          'Intermediate': 'मध्यम',
          'Advanced': 'एडवांस्ड',
          'Elite': 'एलीट',
        }[value] ??
        value;
  }
  return value;
}

String _stageLevelLabel(String value, String language) {
  if (language == 'hi') {
    return const {
          'Foundation': 'आधार',
          'Foundation gate': 'आधार जाँच',
          'Building': 'बनाने का स्तर',
          'Skill': 'स्किल',
          'Advanced': 'एडवांस्ड',
          'Elite': 'एलीट',
        }[value] ??
        value;
  }
  return value;
}

String _gearLabel(String value, String language) {
  if (language == 'en') return value;
  const hindi = {
    'Pull-up bar': 'पुल-अप बार',
    'Optional band': 'वैकल्पिक बैंड',
    'Floor': 'फर्श',
    'Stable parallettes optional': 'स्थिर पैरेलट्स वैकल्पिक',
    'Rated high bar': 'रेटेड हाई बार',
    'Low bar or band for assisted practice':
        'सहायता अभ्यास के लिए लो बार या बैंड',
    'Flat non-slip floor': 'समतल न फिसलने वाला फर्श',
    'Optional towel': 'वैकल्पिक तौलिया',
    'Clear floor': 'खाली फर्श',
    'Wall': 'दीवार',
    'Coach recommended': 'कोच की सलाह',
    'Clear firm floor': 'खाली सख्त फर्श',
    'Qualified handstand coach': 'योग्य हैंडस्टैंड कोच',
    'Stable bench': 'स्थिर बेंच',
    'Low bar': 'निचला बार',
    'Parallel bars': 'पैरेलल बार',
    'Rings': 'रिंग',
    'Parallettes': 'पैरेललेट',
    'Vertical pole': 'खड़ा पोल',
    'Mat': 'मैट',
  };
  return language == 'hi' ? (hindi[value] ?? value) : value;
}

String _languageName(String code) => switch (code) {
      'hi' => 'हिन्दी',
      'hinglish' => 'Hinglish',
      _ => 'English',
    };

class SkillAcademyScreen extends StatefulWidget {
  const SkillAcademyScreen(
      {super.key, this.catalogFuture, this.language, this.onLanguageChanged});

  final Future<SkillCatalog>? catalogFuture;
  final String? language;
  final ValueChanged<String>? onLanguageChanged;

  @override
  State<SkillAcademyScreen> createState() => _SkillAcademyScreenState();
}

class _SkillAcademyScreenState extends State<SkillAcademyScreen> {
  late final Future<SkillCatalog> _catalog;
  final _search = TextEditingController();
  String _language = 'en';
  String _category = 'All';
  String _difficulty = 'All';
  String _equipment = 'All';

  @override
  void initState() {
    super.initState();
    _catalog = widget.catalogFuture ?? SkillCatalog.load();
    if (widget.language == null) {
      _loadLanguage();
    } else {
      _language = widget.language!;
    }
    _search.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant SkillAcademyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.language != null && widget.language != oldWidget.language) {
      _language = widget.language!;
    }
  }

  Future<void> _loadLanguage() async {
    try {
      final value = await _channel.invokeMethod<String>('readSkillLanguage');
      if (mounted && academyLocales.contains(value)) {
        setState(() => _language = value!);
      }
    } on PlatformException catch (_) {
      // Widget previews and unit tests use English until the Android host exists.
    } on MissingPluginException catch (_) {}
  }

  Future<void> _setLanguage(String? value) async {
    if (value == null || !academyLocales.contains(value)) return;
    setState(() => _language = value);
    widget.onLanguageChanged?.call(value);
    try {
      await _channel
          .invokeMethod<bool>('writeSkillLanguage', {'language': value});
    } on PlatformException catch (_) {
      // Language remains selected for this session if the host is unavailable.
    } on MissingPluginException catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SkillCatalog>(
        future: _catalog,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    'Could not load offline Skill Academy: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: _cyan));
          }
          return _buildCatalog(snapshot.data!);
        },
      );

  Widget _buildCatalog(SkillCatalog catalog) {
    final categories = <String>{
      'All',
      ...catalog.skills.map((e) => e.category)
    };
    final levels = <String>{'All', ...catalog.skills.map((e) => e.difficulty)};
    final gear = <String>{'All', ...catalog.skills.expand((e) => e.equipment)};
    final query = _search.text.trim().toLowerCase();
    final filtered = catalog.skills.where((skill) {
      final matchesQuery = query.isEmpty ||
          skill
              .searchTokens(_language)
              .any((e) => e.toLowerCase().contains(query));
      final matchesCategory = _category == 'All' || skill.category == _category;
      final matchesLevel =
          _difficulty == 'All' || skill.difficulty == _difficulty;
      final matchesEquipment =
          _equipment == 'All' || skill.equipment.contains(_equipment);
      return matchesQuery &&
          matchesCategory &&
          matchesLevel &&
          matchesEquipment;
    }).toList();
    return CustomScrollView(
      key: const ValueKey('academy-home'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          sliver: SliverList.list(children: [
            Row(children: [
              Expanded(
                  child: Text(_ui(_language, 'title'),
                      style: const TextStyle(
                          fontSize: 27, fontWeight: FontWeight.w900))),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const ValueKey('academy-language'),
                  value: _language,
                  icon: const Icon(Icons.translate_rounded, color: _cyan),
                  items: [
                    for (final code in academyLocales)
                      DropdownMenuItem(
                          value: code, child: Text(_languageName(code)))
                  ],
                  onChanged: _setLanguage,
                ),
              ),
            ]),
            const SizedBox(height: 3),
            Text(_ui(_language, 'tagline'),
                style: const TextStyle(color: _muted, fontSize: 14)),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('skill-search'),
              controller: _search,
              decoration: InputDecoration(
                hintText: _ui(_language, 'search'),
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: _panel,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE1E7E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE1E7E1)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _heading(_ui(_language, 'categories')),
            const SizedBox(height: 6),
            SizedBox(
              height: 38,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final item in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(item == 'All'
                          ? _ui(_language, 'all')
                          : _categoryLabel(item, _language)),
                      selected: _category == item,
                      side: BorderSide(
                          color: _category == item
                              ? _blue
                              : const Color(0xFFDDE5DD)),
                      onSelected: (_) => setState(() => _category = item),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ]),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(_ui(_language, 'filters'),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_ui(_language, 'difficulty'),
                        style: const TextStyle(color: _muted, fontSize: 12))),
                const SizedBox(height: 5),
                _filterRow(levels.toList(), _difficulty,
                    (value) => setState(() => _difficulty = value)),
                const SizedBox(height: 7),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_ui(_language, 'gear'),
                        style: const TextStyle(color: _muted, fontSize: 12))),
                const SizedBox(height: 5),
                _filterRow(gear.toList(), _equipment,
                    (value) => setState(() => _equipment = value)),
              ],
            ),
            _actionCard(
              icon: Icons.route_rounded,
              title: _ui(_language, 'assessment'),
              subtitle: _ui(_language, 'assessmentSub'),
              onTap: () => _chooseAssessment(catalog),
            ),
            const SizedBox(height: 16),
            _heading(_ui(_language, 'library')),
            const SizedBox(height: 6),
            if (filtered.isEmpty)
              Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(_ui(_language, 'noSkills'),
                      style: const TextStyle(color: _muted))),
            for (final tier in [1, 2, 3])
              if (filtered.any((skill) => skill.tier == tier)) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 8),
                  child: Text(_ui(_language, 'tier$tier'),
                      key: ValueKey('skill-tier-$tier'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      )),
                ),
                for (final skill
                    in filtered.where((skill) => skill.tier == tier))
                  _skillCard(context, skill),
              ],
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _showResourceSummary(catalog),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(_ui(_language, 'resources')),
              style: TextButton.styleFrom(foregroundColor: _blue),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _filterRow(
          List<String> options, String selected, ValueChanged<String> onPick) =>
      SizedBox(
        height: 38,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final item in options)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(item == 'All'
                    ? _ui(_language, 'all')
                    : (options.any((o) => [
                              'Beginner',
                              'Intermediate',
                              'Advanced',
                              'Elite'
                            ].contains(o))
                        ? _difficultyLabel(item, _language)
                        : _gearLabel(item, _language))),
                selected: selected == item,
                side: BorderSide(
                    color: selected == item ? _blue : const Color(0xFFDDE5DD)),
                onSelected: (_) => onPick(item),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ]),
      );

  Widget _skillCard(BuildContext context, SkillGuide skill) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE1E7E1))),
        child: InkWell(
          key: ValueKey('skill-card-${skill.id}'),
          borderRadius: BorderRadius.circular(17),
          onTap: () => _openGuide(context, skill),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(skill.displayName(_language),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800))),
                _pill(_difficultyLabel(skill.difficulty, _language),
                    const Color(0xFFE8EFE9), _blue),
                if (skill.risk != 'standard') ...[
                  const SizedBox(width: 6),
                  _pill(skill.risk == 'elite' ? 'ELITE' : 'COACH',
                      const Color(0xFFF7E9E2), const Color(0xFF98563D)),
                ],
              ]),
              const SizedBox(height: 7),
              Text(skill.field('primary_muscles', _language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: _blue, fontWeight: FontWeight.w700, fontSize: 12)),
              const SizedBox(height: 7),
              Text(
                  '${skill.stages.first.text('title', _language)}  Â·  ${skill.stages.first.goal(_language)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: _muted, fontSize: 11, height: 1.35)),
              const SizedBox(height: 4),
              Text(
                  '${skill.stages.length} stages Â· ${skill.equipment.map((e) => _gearLabel(e, _language)).join(' Â· ')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 10)),
            ]),
          ),
        ),
      );

  void _openGuide(BuildContext context, SkillGuide skill) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
            builder: (_) =>
                SkillDetailScreen(skill: skill, language: _language)),
      );

  Future<void> _chooseAssessment(SkillCatalog catalog) async {
    final selected = await showModalBottomSheet<SkillGuide>(
      context: context,
      backgroundColor: _panel,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              Text(_ui(_language, 'chooseSkill'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 8),
              for (final skill in catalog.skills)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(skill.displayName(_language)),
                  subtitle: Text(
                      '${skill.difficulty} Â· ${skill.field('primary_muscles', _language)}'),
                  trailing:
                      const Icon(Icons.chevron_right_rounded, color: _cyan),
                  onTap: () => Navigator.pop(context, skill),
                ),
            ]),
      ),
    );
    if (selected != null && mounted) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: _panel,
        showDragHandle: true,
        builder: (_) => ReadinessSheet(skill: selected, language: _language),
      );
    }
  }

  Future<void> _showResourceSummary(SkillCatalog catalog) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: _panel,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(padding: const EdgeInsets.all(17), children: [
            Text(_ui(_language, 'resources'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Text(
                '${catalog.sources.length} references checked on 8 Dec 2026. Open any skill to see its sources and limits.',
                style: const TextStyle(color: _muted)),
            const SizedBox(height: 10),
            for (final skill in catalog.skills)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(skill.displayName(_language)),
                subtitle: Text(skill.sourceIds
                    .map((id) => catalog.sources[id]?['author'] ?? id)
                    .join(' Â· ')),
                onTap: () {
                  Navigator.pop(context);
                  _openGuide(context, skill);
                },
              ),
          ]),
        ),
      );
}

class SkillDetailScreen extends StatelessWidget {
  const SkillDetailScreen(
      {super.key, required this.skill, required this.language});
  final SkillGuide skill;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(skill.displayName(language)), actions: [
        IconButton(
            tooltip: _ui(language, 'startTest'),
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: _panel,
                showDragHandle: true,
                builder: (_) =>
                    ReadinessSheet(skill: skill, language: language))),
      ]),
      body: ListView(
          key: ValueKey('skill-detail-${skill.id}'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            _MotionPlayer(
              demo: skill.demonstration(),
              title: skill.displayName(language),
              language: language,
            ),
            const SizedBox(height: 10),
            _topCard(skill, language),
            const SizedBox(height: 12),
            if (skill.risk != 'standard')
              _notice(
                  _ui(language,
                      skill.risk == 'elite' ? 'riskElite' : 'riskHigh'),
                  Icons.warning_amber_rounded),
            if (skill.risk != 'standard') const SizedBox(height: 12),
            _muscleMapPanel(skill, language),
            const SizedBox(height: 12),
            _section(_ui(language, 'progression'), [
              for (var index = 0; index < skill.stages.length; index++)
                _stageNode(
                    context, skill, skill.stages[index], index, language),
            ]),
            _ListenPanel(skill: skill, language: language),
            const SizedBox(height: 12),
            if (skill.compact)
              _section(_ui(language, 'setup'), [
                _field(skill, 'equipment', language),
                _field(skill, 'practice', language),
                _field(skill, 'safety', language),
              ]),
            if (!skill.compact) ...[
              _section(_ui(language, 'guide'), [
                _field(skill, 'intro', language),
                _field(skill, 'appearance', language),
                _field(skill, 'benefits', language),
              ]),
              _section(_ui(language, 'setup'), [
                _field(skill, 'equipment', language),
                _field(skill, 'alternatives', language),
              ]),
              _section(
                  _ui(language, 'starting'),
                  [
                    _field(skill, 'beginner_start', language),
                    _field(skill, 'prerequisites', language),
                    _field(skill, 'mobility', language),
                    _field(skill, 'control', language),
                    _field(skill, 'readiness', language),
                  ],
                  action: _actionCard(
                      icon: Icons.route_rounded,
                      title: _ui(language, 'startTest'),
                      subtitle: _ui(language, 'assessmentSub'),
                      onTap: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: _panel,
                          showDragHandle: true,
                          builder: (_) => ReadinessSheet(
                              skill: skill, language: language)))),
              _section(_ui(language, 'steps'), [
                _field(skill, 'steps', language),
                _field(skill, 'breathing', language),
              ]),
              _section(_ui(language, 'train'), [
                _field(skill, 'supporting_exercises', language),
                _field(skill, 'warmup', language),
                _field(skill, 'mobility_prep', language),
                _field(skill, 'practice', language),
                _field(skill, 'rest', language),
                _field(skill, 'frequency', language),
              ]),
              _section(_ui(language, 'form'), [
                _field(skill, 'mistakes', language),
                _field(skill, 'corrections', language),
                _field(skill, 'advancement', language),
                _field(skill, 'plateau', language),
              ]),
              _section(_ui(language, 'variations'), [
                _field(skill, 'easier', language),
                _field(skill, 'harder', language),
              ]),
              _section(_ui(language, 'recoverySafety'), [
                _field(skill, 'recovery', language),
                _field(skill, 'safety', language),
                _field(skill, 'stop_signals', language),
              ]),
            ],
            _section(_ui(language, 'resourcesSection'), [
              Text(_ui(language, 'offline'),
                  style: const TextStyle(color: _muted, fontSize: 11)),
              const SizedBox(height: 8),
              for (final sourceId in skill.sourceIds)
                _sourceTile(context, skill.sources[sourceId]!, language),
            ]),
          ]),
    );
  }
}

Widget _topCard(SkillGuide skill, String language) => Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: _panel,
        border: Border.all(color: _blue.withValues(alpha: .5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _pill(_categoryLabel(skill.category, language).toUpperCase(),
              const Color(0xFFE8EFE9), _cyan),
          const SizedBox(width: 7),
          _pill(_difficultyLabel(skill.difficulty, language).toUpperCase(),
              const Color(0xFFE8EFE9), const Color(0xFF28332B)),
        ]),
        const SizedBox(height: 11),
        Text(skill.displayName(language),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        if (skill.alternativeNames.isNotEmpty && language != 'hi')
          Text(skill.alternativeNames.join(' Â· '),
              style: const TextStyle(color: Color(0xFF5E695F), fontSize: 12)),
        const SizedBox(height: 8),
        Text(skill.field('intro', language),
            style: const TextStyle(color: Color(0xFF28332B), height: 1.35)),
      ]),
    );

Widget _muscleMapPanel(SkillGuide skill, String language) {
  final maps = _muscleMaps[skill.id] ?? const <String>[];
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1E7E1))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_ui(language, 'muscles'),
          style: const TextStyle(
              color: _cyan, fontWeight: FontWeight.w900, letterSpacing: .5)),
      const SizedBox(height: 9),
      if (maps.isNotEmpty)
        SizedBox(
            height: 155,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final map in maps)
                Expanded(
                    child: SvgPicture.asset(map,
                        fit: BoxFit.contain,
                        semanticsLabel:
                            'Anatomical map of muscles used by ${skill.name}')),
            ])),
      const SizedBox(height: 6),
      LayoutBuilder(builder: (context, constraints) {
        final primary = _muscleList(_ui(language, 'primary'),
            skill.field('primary_muscles', language), const Color(0xFFFF765E));
        final supporting = _muscleList(
            _ui(language, 'supporting'),
            skill.field('supporting_muscles', language),
            const Color(0xFFFFBB52));
        if (constraints.maxWidth < 340) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [primary, const SizedBox(height: 9), supporting]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: primary),
          const SizedBox(width: 13),
          Expanded(child: supporting),
        ]);
      }),
      if (maps.isNotEmpty) ...[
        const SizedBox(height: 5),
        Text(_ui(language, 'artNote'),
            style: const TextStyle(color: _muted, fontSize: 9)),
      ],
    ]),
  );
}

Widget _muscleList(String title, String text, Color color) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w900, fontSize: 11)),
      const SizedBox(height: 3),
      Text(text, style: const TextStyle(fontSize: 12, height: 1.3)),
    ]);

Widget _section(String title, List<Widget> children, {Widget? action}) =>
    Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE1E7E1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: .55)),
        const SizedBox(height: 7),
        ...children,
        if (action != null) ...[const SizedBox(height: 10), action],
      ]),
    );

String _fieldTitle(String key, String language) {
  const keys = [
    'intro',
    'appearance',
    'benefits',
    'equipment',
    'alternatives',
    'beginner_start',
    'prerequisites',
    'mobility',
    'control',
    'readiness',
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
  ];
  const en = [
    'INTRODUCTION',
    'WHAT IT LOOKS LIKE',
    'BENEFITS',
    'REQUIRED EQUIPMENT',
    'HOME OR GYM OPTIONS',
    'BEGINNER START',
    'PREREQUISITE STRENGTH',
    'MOBILITY',
    'BALANCE & CONTROL',
    'READINESS CHECK',
    'STEP-BY-STEP',
    'BREATHING',
    'SUPPORTING EXERCISES',
    'WARM-UP',
    'MOBILITY PREP',
    'SUGGESTED PRACTICE',
    'REST',
    'FREQUENCY',
    'COMMON MISTAKES',
    'HOW TO CORRECT THEM',
    'WHEN TO ADVANCE',
    'IF PROGRESS STOPS',
    'EASIER OPTION',
    'HARDER OPTION',
    'RECOVERY',
    'SAFETY NOTES',
    'WHEN TO STOP',
  ];
  const hi = [
    'परिचय',
    'यह कैसा दिखता है',
    'फायदे',
    'ज़रूरी उपकरण',
    'घर या जिम के विकल्प',
    'शुरुआती शुरुआत',
    'तैयारी की ताकत',
    'मोबिलिटी',
    'बैलेंस और कंट्रोल',
    'तैयारी जाँच',
    'स्टेप-बाय-स्टेप',
    'साँस',
    'सहायक अभ्यास',
    'वार्म-अप',
    'मोबिलिटी तैयारी',
    'अभ्यास सुझाव',
    'आराम',
    'आवृत्ति',
    'आम गलतियाँ',
    'सुधार कैसे करें',
    'आगे कब बढ़ें',
    'प्रगति रुकने पर',
    'आसान विकल्प',
    'कठिन विकल्प',
    'रिकवरी',
    'सुरक्षा की जानकारी',
    'कब रोकें',
  ];
  const hinglish = [
    'INTRODUCTION',
    'Yeh kaisa dikhta hai',
    'Benefits',
    'Required equipment',
    'Home ya gym options',
    'Beginner start',
    'Prerequisite strength',
    'Mobility',
    'Balance aur control',
    'Readiness check',
    'Step-by-step',
    'Breathing',
    'Supporting exercises',
    'Warm-up',
    'Mobility prep',
    'Suggested practice',
    'Rest',
    'Frequency',
    'Common mistakes',
    'Corrections',
    'Kab advance karein',
    'Progress rukne par',
    'Easy option',
    'Hard option',
    'Recovery',
    'Safety notes',
    'Kab stop karein',
  ];
  final index = keys.indexOf(key);
  if (index < 0) return '';
  return switch (language) {
    'hi' => hi[index],
    'hinglish' => hinglish[index],
    _ => en[index],
  };
}

Widget _field(SkillGuide skill, String key, String language) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_fieldTitle(key, language).isNotEmpty) ...[
          Text(_fieldTitle(key, language),
              style: const TextStyle(
                  color: _cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .45)),
          const SizedBox(height: 3),
        ],
        Text(skill.field(key, language),
            style: const TextStyle(
                color: Color(0xFF5E695F), height: 1.4, fontSize: 13)),
      ]),
    );

Widget _stageNode(BuildContext context, SkillGuide skill, SkillStage stage,
        int index, String language) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: _raised,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          key: ValueKey('stage-${skill.id}-${stage.id}'),
          borderRadius: BorderRadius.circular(13),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SkillStageScreen(
              skill: skill,
              stage: stage,
              index: index,
              language: language,
            ),
          )),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration:
                    const BoxDecoration(color: _blue, shape: BoxShape.circle),
                child: Text('${index + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12)),
              ),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Expanded(
                          child: Text(stage.text('title', language),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800))),
                      _pill(_stageLevelLabel(stage.level, language),
                          const Color(0xFFE2EBE4), _blue),
                    ]),
                    const SizedBox(height: 4),
                    Text(stage.text('focus', language),
                        style: const TextStyle(
                            color: _muted, height: 1.3, fontSize: 12)),
                    const SizedBox(height: 7),
                    Text(
                        '${_ui(language, 'stageGoal')}: ${stage.goal(language).isEmpty ? stage.text('criteria', language) : stage.goal(language)}',
                        style: const TextStyle(
                            color: _blue,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            fontSize: 12)),
                  ])),
              const SizedBox(width: 3),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ]),
          ),
        ),
      ),
    );

class SkillStageScreen extends StatelessWidget {
  const SkillStageScreen(
      {super.key,
      required this.skill,
      required this.stage,
      required this.index,
      required this.language});
  final SkillGuide skill;
  final SkillStage stage;
  final int index;
  final String language;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(stage.text('title', language))),
        body: ListView(
            key: ValueKey('stage-detail-${skill.id}-${stage.id}'),
            padding: const EdgeInsets.all(16),
            children: [
              _MotionPlayer(
                demo: skill.demonstration(stage),
                title: stage.text('title', language),
                language: language,
              ),
              const SizedBox(height: 10),
              _goalCard(stage, language),
              _section(_ui(language, 'stage'), [
                _stageField(
                    _ui(language, 'purpose'), stage.text('focus', language)),
                _stageField(_ui(language, 'stageExercise'),
                    stage.text('title', language)),
                _stageField(
                    _ui(language, 'execution'), stage.text('steps', language)),
                _stageField(_ui(language, 'commonMistake'),
                    stage.text('mistake', language)),
                _stageField(
                    _ui(language, 'advanceWhen'),
                    stage.unlock(language).isEmpty
                        ? stage.text('criteria', language)
                        : stage.unlock(language)),
              ]),
              if (stage.demo == skill.demoAction)
                _muscleMapPanel(skill, language),
              _section(_ui(language, 'train'), [
                _field(skill, 'supporting_exercises', language),
                _field(skill, 'warmup', language),
                _field(skill, 'practice', language),
              ]),
              _section(_ui(language, 'recoverySafety'), [
                _field(skill, 'safety', language),
                _field(skill, 'stop_signals', language),
              ]),
              _section(_ui(language, 'resourcesSection'), [
                for (final sourceId in skill.sourceIds)
                  _sourceTile(context, skill.sources[sourceId]!, language),
              ]),
            ]),
      );
}

Widget _goalCard(SkillStage stage, String language) => Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EFE9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_ui(language, 'stageGoal'),
            style: const TextStyle(
                color: _blue, fontWeight: FontWeight.w800, fontSize: 11)),
        const SizedBox(height: 3),
        Text(
            stage.goal(language).isEmpty
                ? stage.text('criteria', language)
                : stage.goal(language),
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 17, height: 1.3)),
        const SizedBox(height: 12),
        Text(_ui(language, 'unlockNext'),
            style: const TextStyle(
                color: _blue, fontWeight: FontWeight.w800, fontSize: 11)),
        const SizedBox(height: 3),
        Text(
            stage.unlock(language).isEmpty
                ? stage.text('criteria', language)
                : stage.unlock(language),
            style: const TextStyle(
                color: Color(0xFF465248), fontSize: 13, height: 1.4)),
      ]),
    );

class _MotionPlayer extends StatefulWidget {
  const _MotionPlayer(
      {required this.demo, required this.title, required this.language});
  final SkillDemo? demo;
  final String title;
  final String language;

  @override
  State<_MotionPlayer> createState() => _MotionPlayerState();
}

class _MotionPlayerState extends State<_MotionPlayer> {
  bool _playing = true;
  int _playback = 0;

  Future<void> _replay(AssetImage image) async {
    await image.evict();
    if (!mounted) return;
    setState(() {
      _playback++;
      _playing = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final demo = widget.demo;
    final asset = demo?.asset;
    final image = asset == null ? null : AssetImage(asset);
    final url = demo?.url;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E7E1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              _ui(widget.language, 'demoTitle'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          if (image != null)
            IconButton(
              tooltip:
                  _ui(widget.language, _playing ? 'pauseDemo' : 'playDemo'),
              onPressed: () => setState(() => _playing = !_playing),
              icon: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: _blue,
              ),
            ),
          if (image != null)
            IconButton(
              tooltip: _ui(widget.language, 'replayDemo'),
              onPressed: () => _replay(image),
              icon: const Icon(Icons.replay_rounded, color: _blue),
            ),
        ]),
        if (url != null)
          Material(
            type: MaterialType.transparency,
            child: ListTile(
              key: const ValueKey('open-source-demo'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.play_circle_outline, color: _blue),
              title: Text(_ui(
                  widget.language,
                  demo!.anatomyGif
                      ? 'originalGif'
                      : demo.isReference
                          ? 'positionReference'
                          : 'coachDemo')),
              subtitle: Text(
                  '${demo.provider} Â· ${_ui(widget.language, 'opensOnline')}'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => _openAcademyResource(context, url, widget.language),
            ),
          ),
        if (image != null)
          ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 330),
              child: AspectRatio(
                aspectRatio: 7 / 6,
                child: TickerMode(
                  enabled: _playing,
                  child: Image(
                    key: ValueKey((asset, _playback)),
                    image: image,
                    fit: BoxFit.contain,
                    semanticLabel: widget.title,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Text(_ui(widget.language, 'demoUnavailable')),
                    ),
                  ),
                ),
              )),
        if (demo?.credit case final String credit)
          TextButton(
            key: const ValueKey('demo-credit'),
            onPressed: () => _openAcademyResource(
                context, demo?.licenseUrl, widget.language),
            child: Text(credit, textAlign: TextAlign.start),
          ),
        if (image == null && url == null)
          Text(_ui(widget.language, 'demoMissing'),
              style: const TextStyle(color: _muted, fontSize: 11)),
      ]),
    );
  }
}

Future<void> _openAcademyResource(
    BuildContext context, String? url, String language) async {
  if (!isValidHttpsResource(url)) {
    _snack(context, _ui(language, 'invalidLink'));
    return;
  }
  try {
    final opened =
        await _channel.invokeMethod<bool>('openResource', {'url': url});
    if (opened == true) return;
  } on PlatformException {
    // Show the same message when Android cannot resolve a browser.
  } on MissingPluginException {
    // The Android channel is unavailable on other platforms.
  }
  if (context.mounted) _snack(context, _ui(language, 'invalidLink'));
}

Widget _stageField(String title, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: _cyan, fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 3),
        Text(text,
            style: const TextStyle(color: Color(0xFF5E695F), height: 1.35)),
      ]),
    );

Widget _sourceTile(
        BuildContext context, Map<String, dynamic> source, String language) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading:
              const Icon(Icons.open_in_new_rounded, color: _cyan, size: 18),
          title: Text(source['title']?.toString() ?? 'Instructional resource',
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          subtitle: Text(
              '${source['author'] ?? ''} Â· ${source['published'] ?? 'date not stated'}\n${source['supports'] ?? ''}\n${source['notes'] ?? ''}',
              style: const TextStyle(color: _muted, fontSize: 10, height: 1.3)),
          onTap: () => _openAcademyResource(
              context, source['url']?.toString(), language),
        ),
      ),
    );

class _ListenPanel extends StatefulWidget {
  const _ListenPanel({required this.skill, required this.language});
  final SkillGuide skill;
  final String language;

  @override
  State<_ListenPanel> createState() => _ListenPanelState();
}

class _ListenPanelState extends State<_ListenPanel> {
  double _rate = 1;
  String get _text => [
        widget.skill.field('intro', widget.language),
        widget.skill.field('steps', widget.language),
        widget.skill.field('mistakes', widget.language),
        widget.skill.field('safety', widget.language),
      ].join('. ');

  Future<void> _speak() async {
    try {
      final ok = await _channel.invokeMethod<bool>('speakGuide', {
        'text': _text,
        'language': widget.language,
        'rate': _rate,
      });
      if (ok != true && mounted) {
        _snack(context, _ui(widget.language, 'voiceMissing'));
      }
    } on PlatformException catch (_) {
      if (mounted) _snack(context, _ui(widget.language, 'voiceMissing'));
    } on MissingPluginException catch (_) {
      if (mounted) _snack(context, _ui(widget.language, 'voiceMissing'));
    }
  }

  Future<void> _stop() async {
    try {
      await _channel.invokeMethod<bool>('stopGuide');
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE1E7E1))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.volume_up_rounded, color: _cyan),
            const SizedBox(width: 8),
            Text(_ui(widget.language, 'listen'),
                style: const TextStyle(fontWeight: FontWeight.w800))
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 5, children: [
            FilledButton.tonalIcon(
                onPressed: _speak,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(_ui(widget.language, 'play'))),
            OutlinedButton.icon(
                onPressed: _speak,
                icon: const Icon(Icons.replay_rounded),
                label: Text(_ui(widget.language, 'repeat'))),
            OutlinedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop_rounded),
                label: Text(_ui(widget.language, 'stop'))),
            DropdownButton<double>(
                value: _rate,
                onChanged: (v) => setState(() => _rate = v ?? 1),
                items: const [
                  DropdownMenuItem(value: .8, child: Text('0.8Ã—')),
                  DropdownMenuItem(value: 1, child: Text('1.0Ã—')),
                  DropdownMenuItem(value: 1.2, child: Text('1.2Ã—')),
                ]),
          ]),
          Text(_ui(widget.language, 'voiceNote'),
              style: const TextStyle(color: _muted, fontSize: 10)),
        ]),
      );
}

class ReadinessSheet extends StatefulWidget {
  const ReadinessSheet(
      {super.key, required this.skill, required this.language});
  final SkillGuide skill;
  final String language;

  @override
  State<ReadinessSheet> createState() => _ReadinessSheetState();
}

class _ReadinessSheetState extends State<ReadinessSheet> {
  final Map<String, bool> _answers = {};
  SkillStage? _recommended;
  bool _painStop = false;
  bool _coachNeeded = false;
  String get l => widget.language;

  List<(String, String)> get _questions => [
        ('pain', 'painQ'),
        ('gear', 'gearQ'),
        ('prep', 'prepQ'),
        ('exit', 'exitQ'),
        ('prior', 'priorQ'),
        if (widget.skill.risk != 'standard') ('coach', 'coachQ'),
      ];

  void _assess() {
    final recommendation = assessSkillStart(widget.skill, _answers);
    setState(() {
      _painStop = recommendation.stopForSymptoms;
      _coachNeeded = recommendation.needsCoach;
      _recommended = widget.skill.stages[recommendation.stageIndex];
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              17, 4, 17, MediaQuery.viewInsetsOf(context).bottom + 16),
          child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(_ui(l, 'questionTitle'),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(widget.skill.name,
                    style: const TextStyle(
                        color: _cyan, fontWeight: FontWeight.w700)),
                const SizedBox(height: 11),
                for (final (id, label) in _questions)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                        color: _raised,
                        borderRadius: BorderRadius.circular(13)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_ui(l, label),
                              style:
                                  const TextStyle(fontSize: 13, height: 1.3)),
                          const SizedBox(height: 5),
                          Wrap(spacing: 7, children: [
                            ChoiceChip(
                                label: Text(_ui(l, 'yes')),
                                selected: _answers[id] == true,
                                onSelected: (_) =>
                                    setState(() => _answers[id] = true)),
                            ChoiceChip(
                                label: Text(_ui(l, 'no')),
                                selected: _answers.containsKey(id) &&
                                    _answers[id] == false,
                                onSelected: (_) =>
                                    setState(() => _answers[id] = false)),
                          ]),
                        ]),
                  ),
                SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                        onPressed: _answers.length == _questions.length
                            ? _assess
                            : null,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: Text(_ui(l, 'check')))),
                if (_recommended != null) ...[
                  const SizedBox(height: 12),
                  Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                          color: _ink,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                              color:
                                  _painStop ? const Color(0xFFB84D4D) : _blue)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_ui(l, 'result'),
                                style: const TextStyle(
                                    color: _cyan,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 5),
                            if (_painStop)
                              Text(_ui(l, 'painResult'),
                                  style: const TextStyle(height: 1.35))
                            else ...[
                              Text(_recommended!.text('title', l),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                              const SizedBox(height: 4),
                              Text(_ui(l, 'recommend'),
                                  style: const TextStyle(
                                      color: Color(0xFF5E695F), height: 1.35)),
                              if (_coachNeeded) ...[
                                const SizedBox(height: 6),
                                Text(_ui(l, 'coachNeeded'),
                                    style: const TextStyle(
                                        color: Color(0xFF98563D), height: 1.35))
                              ],
                            ],
                          ])),
                  if (!_painStop)
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => SkillStageScreen(
                                  skill: widget.skill,
                                  stage: _recommended!,
                                  index: widget.skill.stages
                                      .indexOf(_recommended!),
                                  language: l))),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(_ui(l, 'stage')),
                    ),
                ],
              ])),
        ),
      );
}

Widget _actionCard(
        {required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap}) =>
    Material(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(children: [
                  Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: _blue.withValues(alpha: .2),
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: _cyan)),
                  const SizedBox(width: 11),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        Text(subtitle,
                            style: const TextStyle(color: _muted, fontSize: 11))
                      ])),
                  const Icon(Icons.chevron_right_rounded, color: _cyan),
                ]))));

Widget _notice(String text, IconData icon) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFFFFF2E8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6C6A8))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 19, color: const Color(0xFF98563D)),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Color(0xFF5A3B2D), height: 1.35, fontSize: 12)))
      ]),
    );

Widget _heading(String text) => Text(text,
    style: const TextStyle(
        color: _muted,
        fontWeight: FontWeight.w900,
        fontSize: 11,
        letterSpacing: 1.0));

Widget _pill(String text, Color background, Color foreground) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(30)),
      child: Text(text,
          style: TextStyle(
              color: foreground,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: .3)),
    );

void _snack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
