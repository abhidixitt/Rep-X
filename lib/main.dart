import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'skill_academy/skill_academy_screen.dart';
import 'skill_academy/skill_data.dart' show academyLocales;

void main() => runApp(const RepXApp());

const ink = Color(0xFFF6F7F4);
const panel = Color(0xFFFFFFFF);
const raised = Color(0xFFEEF2ED);
const blue = Color(0xFF587461);
const cyan = Color(0xFF587461);
const muted = Color(0xFF6B746C);
const groups = [
  'Chest',
  'Back',
  'Biceps',
  'Triceps',
  'Shoulders',
  'Legs',
  'Abs',
  'Dead Hang',
];
const schedule = {
  1: ['Legs', 'Shoulders'],
  2: ['Back', 'Biceps'],
  3: ['Chest', 'Triceps'],
  4: ['Shoulders', 'Abs'],
  5: ['Back', 'Biceps'],
  6: ['Chest', 'Triceps'],
  7: <String>[],
};

const _hindiGroups = <String, String>{
  'Chest': 'छाती',
  'Back': 'पीठ',
  'Biceps': 'बाइसेप्स',
  'Triceps': 'ट्राइसेप्स',
  'Shoulders': 'कंधे',
  'Legs': 'पैर',
  'Abs': 'पेट',
  'Dead Hang': 'डेड हैंग',
};

String _label(BuildContext context, String en, [String? hi]) =>
    Localizations.localeOf(context).languageCode == 'hi' ? (hi ?? en) : en;

String _groupLabel(BuildContext context, String value) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? (_hindiGroups[value] ?? value)
        : value;

const _hindiExerciseNames = <String, String>{
  'Flat Barbell Bench Press': 'फ्लैट बारबेल बेंच प्रेस',
  'Incline Barbell Bench Press': 'इनक्लाइन बारबेल बेंच प्रेस',
  'Decline Barbell Bench Press': 'डिक्लाइन बारबेल बेंच प्रेस',
  'Flat Dumbbell Press': 'फ्लैट डम्बल प्रेस',
  'Incline Dumbbell Press': 'इनक्लाइन डम्बल प्रेस',
  'Dumbbell Fly': 'डम्बल फ्लाई',
  'Cable Crossover': 'केबल क्रॉसओवर',
  'Pec Deck Fly': 'पेक डेक फ्लाई',
  'Machine Chest Press': 'मशीन चेस्ट प्रेस',
  'Push-Ups': 'पुश-अप',
  'Wide-Grip Lat Pulldown': 'वाइड-ग्रिप लैट पुलडाउन',
  'Close-Grip Lat Pulldown': 'क्लोज-ग्रिप लैट पुलडाउन',
  'Seated Cable Row': 'बैठकर केबल रो',
  'Bent-Over Barbell Row': 'बेंट-ओवर बारबेल रो',
  'Single-Arm Dumbbell Row': 'सिंगल-आर्म डम्बल रो',
  'T-Bar Row': 'टी-बार रो',
  'Pull-Ups': 'पुल-अप',
  'Assisted Pull-Ups': 'सहायता से पुल-अप',
  'Straight-Arm Pulldown': 'स्ट्रेट-आर्म पुलडाउन',
  'Chest-Supported Row': 'चेस्ट-सपोर्टेड रो',
  'Machine High Row': 'मशीन हाई रो',
  'Back Extension': 'बैक एक्सटेंशन',
  'Standing Barbell Curl': 'खड़े होकर बारबेल कर्ल',
  'EZ-Bar Curl': 'ईज़ी-बार कर्ल',
  'Alternating Dumbbell Curl': 'बारी-बारी डम्बल कर्ल',
  'Hammer Curl': 'हैमर कर्ल',
  'Preacher Curl': 'प्रीचर कर्ल',
  'Concentration Curl': 'कंसन्ट्रेशन कर्ल',
  'Cable Curl': 'केबल कर्ल',
  'Incline Dumbbell Curl': 'इनक्लाइन डम्बल कर्ल',
  'Reverse Curl': 'रिवर्स कर्ल',
  'Spider Curl': 'स्पाइडर कर्ल',
  'Rope Pushdown': 'रोप पुशडाउन',
  'Straight-Bar Pushdown': 'स्ट्रेट-बार पुशडाउन',
  'V-Bar Pushdown': 'वी-बार पुशडाउन',
  'Overhead Dumbbell Extension': 'ओवरहेड डम्बल एक्सटेंशन',
  'Overhead Cable Extension': 'ओवरहेड केबल एक्सटेंशन',
  'EZ-Bar Skull Crusher': 'ईज़ी-बार स्कल क्रशर',
  'Close-Grip Bench Press': 'क्लोज-ग्रिप बेंच प्रेस',
  'Parallel-Bar Triceps Dips': 'पैरेलल-बार ट्राइसेप्स डिप्स',
  'Dumbbell Kickback': 'डम्बल किकबैक',
  'Single-Arm Cable Pushdown': 'सिंगल-आर्म केबल पुशडाउन',
  'Seated Dumbbell Shoulder Press': 'बैठकर डम्बल शोल्डर प्रेस',
  'Barbell Overhead Press': 'बारबेल ओवरहेड प्रेस',
  'Machine Shoulder Press': 'मशीन शोल्डर प्रेस',
  'Dumbbell Lateral Raise': 'डम्बल लैटरल रेज',
  'Cable Lateral Raise': 'केबल लैटरल रेज',
  'Dumbbell Front Raise': 'डम्बल फ्रंट रेज',
  'Arnold Press': 'आर्नोल्ड प्रेस',
  'Reverse Pec Deck Fly': 'रिवर्स पेक डेक फ्लाई',
  'Rope Face Pull': 'रोप फेस पुल',
  'Bent-Over Rear Delt Fly': 'बेंट-ओवर रियर डेल्ट फ्लाई',
  'Barbell Squat': 'बारबेल स्क्वाट',
  'Leg Press': 'लेग प्रेस',
  'Leg Extension': 'लेग एक्सटेंशन',
  'Seated Leg Curl': 'बैठकर लेग कर्ल',
  'Lying Leg Curl': 'लेटकर लेग कर्ल',
  'Romanian Deadlift': 'रोमानियन डेडलिफ्ट',
  'Walking Lunges': 'वॉकिंग लंज',
  'Bulgarian Split Squat': 'बल्गेरियन स्प्लिट स्क्वाट',
  'Standing Calf Raise': 'खड़े होकर काफ रेज',
  'Seated Calf Raise': 'बैठकर काफ रेज',
  'Crunches': 'क्रंच',
  'Reverse Crunches': 'रिवर्स क्रंच',
  'Lying Leg Raises': 'लेटकर लेग रेज',
  'Hanging Knee Raises': 'हैंगिंग नी रेज',
  'Cable Crunches': 'केबल क्रंच',
  'Russian Twists': 'रशियन ट्विस्ट',
  'Forearm Plank': 'फोरआर्म प्लैंक',
  'Bicycle Crunches': 'साइकिल क्रंच',
  'Dead Hang': 'डेड हैंग',
};

String _exerciseLabel(BuildContext context, String name) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? (_hindiExerciseNames[name] ?? name)
        : name;

const _hindiMuscles = <String, String>{
  'anterior deltoid': 'अग्र डेल्टॉइड',
  'biceps brachii': 'बाइसेप्स ब्रैकीआई',
  'brachialis': 'ब्रैकियलिस',
  'brachioradialis': 'ब्रैकियोरेडियलिस',
  'calves': 'पिंडलियाँ',
  'deltoid': 'डेल्टॉइड',
  'erector spinae': 'रीढ़ की मांसपेशियाँ',
  'forearm flexors': 'अग्रबाहु फ्लेक्सर',
  'gastrocnemius': 'गैस्ट्रोक्नीमियस',
  'gluteals': 'नितंब की मांसपेशियाँ',
  'gluteus maximus': 'ग्लूटियस मैक्सिमस',
  'grip muscles': 'पकड़ की मांसपेशियाँ',
  'hamstrings': 'हैमस्ट्रिंग',
  'hip flexors': 'हिप फ्लेक्सर',
  'lateral deltoid': 'पार्श्व डेल्टॉइड',
  'latissimus dorsi': 'लैटिसिमस डॉर्सी',
  'obliques': 'तिरछी पेट की मांसपेशियाँ',
  'pectoralis major': 'पेक्टोरलिस मेजर',
  'posterior deltoid': 'पिछला डेल्टॉइड',
  'quadriceps': 'क्वाड्रिसेप्स',
  'rectus abdominis': 'रेक्टस एब्डोमिनिस',
  'rhomboids': 'रॉम्बॉइड्स',
  'serratus anterior': 'सेराटस एंटीरियर',
  'soleus': 'सोलियस',
  'supraspinatus': 'सुप्रास्पिनैटस',
  'trapezius': 'ट्रैपेज़ियस',
  'triceps brachii': 'ट्राइसेप्स ब्रैकीआई',
};
String _muscleLabel(BuildContext c, String s) =>
    Localizations.localeOf(c).languageCode == 'hi'
        ? (_hindiMuscles[s] ?? s)
        : s;

String _guideText(BuildContext context, Map<String, dynamic> record, String key,
    String fallback) {
  if (Localizations.localeOf(context).languageCode != 'hi') return fallback;
  final group = record['muscle_group'] as String? ?? '';
  final name = (record['name'] as String? ?? '').toLowerCase();
  const base = <String, Map<String, String>>{
    'Chest': {
      'setup':
          'बेंच पर लेटें और पैर ज़मीन पर टिकाएँ। कंधों को पैड पर स्थिर रखें। बार को कंधों से थोड़ा बाहर पकड़ें; डम्बल में कलाई को अग्रबाहु के ऊपर सीध में रखें।',
      'start':
          'वज़न को छाती के बीच के ऊपर रखें। कोहनियाँ कंधों के नीचे आरामदायक कोण पर रहें। फ्लाई में कोहनी हल्की मुड़ी रखें।',
      'finish':
          'वज़न को छाती के ऊपर स्थिर रखें। कोहनियों को ज़ोर से लॉक न करें और कंधों को पैड पर टिकाए रखें।',
    },
    'Back': {
      'setup':
          'सीट, पैड या पैरों की स्थिति इस तरह रखें कि धड़ को सहारा मिले और रीढ़ को गोल किए बिना हैंडल तक पहुँच सकें। गर्दन रीढ़ की सीध में रखें।',
      'start':
          'बाँहों को आरामदायक खिंचाव तक सीधा रखें और कंधों को कानों की ओर न चढ़ाएँ। रो में कूल्हों से झुकें और पीठ सीधी रखें।',
      'finish':
          'धड़ सीधा या सहारे पर स्थिर रखें। वज़न को नियंत्रित करें और शरीर को घुमाने या झटका देने से बचें।',
    },
    'Biceps': {
      'setup':
          'स्थिर खड़े हों या बैठें। पसलियों को कूल्हों के ऊपर रखें और हैंडल आराम से पकड़ें। ऊपरी बाँहें धड़ के पास रखें।',
      'start':
          'बाँहें लंबी रखें, पर कोहनियों को ज़ोर से लॉक न करें। कलाई सीधी और कंधे ढीले रखें।',
      'finish':
          'बाँहों को नियंत्रित तरीके से शुरुआती लंबी स्थिति में लाएँ। अगली रेप से पहले शरीर की स्थिति फिर स्थिर करें।',
    },
    'Triceps': {
      'setup':
          'केबल, बार, डम्बल या बेंच को सुरक्षित स्थिति में रखें। पैर स्थिर रखें और धड़ को हल्का कसें।',
      'start':
          'ऊपरी बाँहों को स्थिर रखते हुए कोहनियों को आराम से मोड़ें। कलाई और अग्रबाहु एक सीध में रखें।',
      'finish':
          'कोहनी को नियंत्रित रूप से सीधा करें। झटके से लॉक न करें; संतुलन और कंधे की स्थिति बनाए रखें।',
    },
    'Shoulders': {
      'setup':
          'स्थिर बैठने या खड़े होने की स्थिति चुनें। पसलियों को बाहर न उभारें और कलाई को अग्रबाहु के ऊपर सीध में रखें।',
      'start':
          'प्रेस के लिए हाथ कंधों के पास रखें। रेज़ के लिए हाथ धड़ के पास से शुरू करें। गर्दन ढीली रखें।',
      'finish':
          'धीरे से उसी शुरुआती स्थिति में लौटें। कंधे उचकाने या धड़ झुलाने से बचें।',
    },
    'Legs': {
      'setup':
          'रैक या मशीन को पहले जाँचें। पैर कूल्हे से कंधे जितनी चौड़ाई पर रखें और पूरा तलवा सहारे में रखें।',
      'start':
          'घुटनों और कूल्हों को हल्का खोलें। हिप-हिंज में कूल्हे पीछे ले जाएँ; स्क्वाट में घुटने पंजों की दिशा में रखें।',
      'finish':
          'घुटनों को झटके से लॉक किए बिना खड़े हों या मशीन की शुरुआती स्थिति में लौटें। अगली रेप से पहले संतुलन बनाएँ।',
    },
    'Abs': {
      'setup':
          'स्थिर मैट, बेंच या केबल अटैचमेंट का उपयोग करें। सिर और गर्दन को आराम दें और धड़ को हल्का कसें।',
      'start':
          'पसलियों और कूल्हों को एक-दूसरे के ऊपर संतुलित रखें। पैरों की कसरत में कमर को सहारा दें और उसे ज़्यादा न मोड़ें।',
      'finish':
          'धड़ को कसकर एक पल रुकें। पैरों को गिराए या झटका दिए बिना शुरुआती स्थिति में लौटें।',
    },
    'Dead Hang': {
      'setup':
          'शरीर का भार सहने वाली मज़बूत पुल-अप बार जाँचें। बार तक पहुँचने और सुरक्षित उतरने के लिए नीचे स्थिर स्टेप रखें।',
      'start':
          'कंधे की चौड़ाई के आसपास आरामदायक ग्रिप लें। बाँहें लंबी रखें और कंधों को हल्का सक्रिय रखें; ज़बरदस्ती न खींचें।',
      'finish':
          'ग्रिप छोड़ने से पहले पैर स्टेप पर वापस रखें। बार से अचानक नीचे न कूदें।',
    },
  };
  final section = base[group];
  switch (key) {
    case 'setup':
      return section?['setup'] ?? fallback;
    case 'starting_position':
      return section?['start'] ?? fallback;
    case 'finishing_position':
      return section?['finish'] ?? fallback;
    case 'execution_steps':
      if (group == 'Chest' &&
          (name.contains('fly') || name.contains('crossover'))) {
        return 'हाथों को नियंत्रित चौड़े चाप में खोलें, केवल उतना जहाँ कंधे आराम में रहें। फिर हाथों को छाती के ऊपर पास लाएँ। गति के दौरान झटका न दें।';
      }
      if (group == 'Chest') {
        return 'वज़न को छाती के मध्य की ओर धीरे नीचे लाएँ। फिर बिना उछाल के उसे कंधों के ऊपर दबाएँ। कलाई और अग्रबाहु सीध में रखें।';
      }
      if (group == 'Back') {
        return 'कोहनी को धड़ की ओर खींचें और हैंडल को आरामदायक रास्ते से निचली पसलियों या कूल्हे की ओर लाएँ। एक पल रुकें, फिर धड़ स्थिर रखते हुए धीरे लौटें।';
      }
      if (group == 'Biceps') {
        return 'ऊपरी बाँह स्थिर रखते हुए कोहनी मोड़ें और हाथ या हैंडल को कंधे की ओर उठाएँ। धीरे नीचे लाएँ। धड़ को झुलाएँ नहीं और कलाई न मोड़ें।';
      }
      if (group == 'Triceps') {
        return 'ऊपरी बाँह स्थिर रखते हुए प्रतिरोध के विरुद्ध कोहनी धीरे सीधी करें। आरामदायक मोड़ तक नियंत्रित होकर लौटें; झटका या ज़बरदस्ती का खिंचाव न दें।';
      }
      if (group == 'Shoulders') {
        return 'हाथों को आरामदायक, बिना दर्द वाले रास्ते पर चलाएँ। प्रेस में पीठ पीछे झुकाए बिना वज़न ऊपर ले जाएँ; रेज़ में कोहनी से नेतृत्व करें। धीरे नीचे लाएँ।';
      }
      if (group == 'Legs') {
        return 'संतुलन और आरामदायक जोड़-संरेखण बनाए रखते हुए उतना ही नीचे जाएँ जितना नियंत्रित कर सकें। पैर के तलवे से धक्का देकर लौटें और गति में झटका न दें।';
      }
      if (name.contains('plank')) {
        return 'सिर से कूल्हों और एड़ियों तक शरीर को सीधी रेखा में रखें। सामान्य साँस लेते रहें। कमर ढीली पड़ते या कंधे असहज होते ही रुकें।';
      }
      if (group == 'Abs') {
        return 'धड़ को छोटे, नियंत्रित दायरे में मोड़ें या घुमाएँ। पैरों को केवल वहीं तक ले जाएँ जहाँ कूल्हे स्थिर रहें। सिर न खींचें और वापसी धीरे करें।';
      }
      return 'थोड़े, आरामदायक समय से शुरू करें। पकड़ थकने से पहले स्टेप पर उतरें। शरीर का सहारा तभी घटाएँ जब स्थिति आरामदायक बनी रहे।';
    case 'breathing':
      return 'ज़ोर लगाने या वज़न उठाने के समय साँस बाहर छोड़ें और नियंत्रित वापसी में साँस अंदर लें। लंबी रेप के दौरान साँस न रोकें।';
    case 'posture':
      return 'गर्दन को सीध में रखें, बिना झटके गति करें और आरामदायक दायरे से आगे न जाएँ। सही स्थिति न रख पाएँ तो सेट रोकें।';
    case 'common_mistakes':
      return 'जल्दी गति करना, झटके का सहारा लेना या शरीर की स्थिति बिगाड़ना आम गलतियाँ हैं। ज़बरदस्ती खिंचाव न लें; असहजता दर्द बने तो रुकें।';
    default:
      return fallback;
  }
}

const exercises = <String, List<String>>{
  'Chest': [
    'Flat Barbell Bench Press',
    'Incline Barbell Bench Press',
    'Decline Barbell Bench Press',
    'Flat Dumbbell Press',
    'Incline Dumbbell Press',
    'Dumbbell Fly',
    'Cable Crossover',
    'Pec Deck Fly',
    'Machine Chest Press',
    'Push-Ups',
  ],
  'Back': [
    'Wide-Grip Lat Pulldown',
    'Close-Grip Lat Pulldown',
    'Seated Cable Row',
    'Bent-Over Barbell Row',
    'Single-Arm Dumbbell Row',
    'T-Bar Row',
    'Pull-Ups',
    'Assisted Pull-Ups',
    'Straight-Arm Pulldown',
    'Chest-Supported Row',
    'Machine High Row',
    'Back Extension',
  ],
  'Biceps': [
    'Standing Barbell Curl',
    'EZ-Bar Curl',
    'Alternating Dumbbell Curl',
    'Hammer Curl',
    'Preacher Curl',
    'Concentration Curl',
    'Cable Curl',
    'Incline Dumbbell Curl',
    'Reverse Curl',
    'Spider Curl',
  ],
  'Triceps': [
    'Rope Pushdown',
    'Straight-Bar Pushdown',
    'V-Bar Pushdown',
    'Overhead Dumbbell Extension',
    'Overhead Cable Extension',
    'EZ-Bar Skull Crusher',
    'Close-Grip Bench Press',
    'Parallel-Bar Triceps Dips',
    'Dumbbell Kickback',
    'Single-Arm Cable Pushdown',
  ],
  'Shoulders': [
    'Seated Dumbbell Shoulder Press',
    'Barbell Overhead Press',
    'Machine Shoulder Press',
    'Dumbbell Lateral Raise',
    'Cable Lateral Raise',
    'Dumbbell Front Raise',
    'Arnold Press',
    'Reverse Pec Deck Fly',
    'Rope Face Pull',
    'Bent-Over Rear Delt Fly',
  ],
  'Legs': [
    'Barbell Squat',
    'Leg Press',
    'Leg Extension',
    'Seated Leg Curl',
    'Lying Leg Curl',
    'Romanian Deadlift',
    'Walking Lunges',
    'Bulgarian Split Squat',
    'Standing Calf Raise',
    'Seated Calf Raise',
  ],
  'Abs': [
    'Crunches',
    'Reverse Crunches',
    'Lying Leg Raises',
    'Hanging Knee Raises',
    'Cable Crunches',
    'Russian Twists',
    'Forearm Plank',
    'Bicycle Crunches',
  ],
  'Dead Hang': ['Dead Hang'],
};

class RepXApp extends StatefulWidget {
  const RepXApp({super.key});
  @override
  State<RepXApp> createState() => _RepXAppState();
}

class _RepXAppState extends State<RepXApp> {
  String _language = 'en';
  static const _channel = MethodChannel('com.repx.personal/skill_academy');

  @override
  void initState() {
    super.initState();
    _readLanguage();
  }

  Future<void> _readLanguage() async {
    try {
      final value = await _channel.invokeMethod<String>('readSkillLanguage');
      if (mounted && academyLocales.contains(value)) {
        setState(() => _language = value!);
      }
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  Future<void> _setLanguage(String value) async {
    if (!academyLocales.contains(value)) return;
    setState(() => _language = value);
    try {
      await _channel
          .invokeMethod<bool>('writeSkillLanguage', {'language': value});
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'REP X',
        locale: Locale(_language == 'hinglish' ? 'en' : _language),
        supportedLocales: const [Locale('en'), Locale('hi')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: ink,
          colorScheme: const ColorScheme.light(
            primary: blue,
            secondary: cyan,
            surface: panel,
            onSurface: Color(0xFF253027),
          ),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: ink,
            foregroundColor: Color(0xFF253027),
            elevation: 0,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: panel,
            indicatorColor: blue.withValues(alpha: .14),
            labelTextStyle: const WidgetStatePropertyAll(
              TextStyle(color: Color(0xFF253027)),
            ),
          ),
        ),
        home: Shell(language: _language, onLanguageChanged: _setLanguage),
      );
}

class Shell extends StatefulWidget {
  const Shell(
      {super.key, required this.language, required this.onLanguageChanged});
  final String language;
  final ValueChanged<String> onLanguageChanged;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int tab = 0;
  DateTime selected = DateTime.now();
  DateTime now = DateTime.now();
  Timer? midnightRefresh;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    midnightRefresh = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshLocalDate(),
    );
  }

  void _refreshLocalDate() {
    final fresh = DateTime.now();
    if (isSameDate(fresh, now)) return;
    setState(() {
      if (isSameDate(selected, now)) selected = fresh;
      now = fresh;
    });
  }

  @override
  void dispose() {
    midnightRefresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshLocalDate();
  }

  void today() => setState(() {
        now = DateTime.now();
        selected = now;
      });
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: tab,
            children: [
              HomeScreen(
                selected: selected,
                now: now,
                onSelect: (d) => setState(() => selected = d),
                onToday: today,
                onGroup: openGroup,
                language: widget.language,
                onLanguageChanged: widget.onLanguageChanged,
                onSettings: () => setState(() => tab = 4),
              ),
              CalendarScreen(
                selected: selected,
                onSelect: (d) => setState(() => selected = d),
                onToday: today,
                onGroup: openGroup,
                language: widget.language,
              ),
              ExplorerScreen(onGroup: openGroup),
              SkillAcademyScreen(
                  language: widget.language,
                  onLanguageChanged: widget.onLanguageChanged),
              SettingsScreen(
                  language: widget.language,
                  onLanguageChanged: widget.onLanguageChanged),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: _label(context, 'Home', 'होम'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month),
              label: _label(context, 'Calendar', 'कैलेंडर'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.fitness_center_outlined),
              selectedIcon: const Icon(Icons.fitness_center),
              label: _label(context, 'Exercises', 'व्यायाम'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.school_outlined),
              selectedIcon: const Icon(Icons.school_rounded),
              label: _label(context, 'Skills', 'कौशल'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.tune_rounded),
              selectedIcon: const Icon(Icons.tune),
              label: _label(context, 'Settings', 'सेटिंग्स'),
            ),
          ],
        ),
      );
  void openGroup(String group) => Navigator.of(
        context,
      ).push(
          MaterialPageRoute<void>(builder: (_) => LibraryScreen(group: group)));
}

String weekday(DateTime d) => const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][d.weekday - 1];
String weekdayFor(BuildContext context, DateTime d) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? const [
            'सोमवार',
            'मंगलवार',
            'बुधवार',
            'गुरुवार',
            'शुक्रवार',
            'शनिवार',
            'रविवार'
          ][d.weekday - 1]
        : weekday(d);
List<String> _weekdayInitials(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? const [
            '\u0938\u094b',
            '\u092e\u0902',
            '\u092c\u0941',
            '\u0917\u0941',
            '\u0936\u0941',
            '\u0936',
            '\u0930'
          ]
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
String _localizedDay(BuildContext context, int zeroBased) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? const [
            'सोमवार',
            'मंगलवार',
            'बुधवार',
            'गुरुवार',
            'शुक्रवार',
            'शनिवार',
            'रविवार'
          ][zeroBased]
        : const [
            'Monday',
            'Tuesday',
            'Wednesday',
            'Thursday',
            'Friday',
            'Saturday',
            'Sunday'
          ][zeroBased];
bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
String monthName(int m) => const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][m - 1];
String monthNameFor(BuildContext context, int m) =>
    Localizations.localeOf(context).languageCode == 'hi'
        ? const [
            'जनवरी',
            'फ़रवरी',
            'मार्च',
            'अप्रैल',
            'मई',
            'जून',
            'जुलाई',
            'अगस्त',
            'सितंबर',
            'अक्टूबर',
            'नवंबर',
            'दिसंबर'
          ][m - 1]
        : monthName(m);
List<DateTime> weekFor(DateTime d) {
  final monday = DateTime(
    d.year,
    d.month,
    d.day,
  ).subtract(Duration(days: d.weekday - 1));
  return List.generate(7, (i) => monday.add(Duration(days: i)));
}

List<String> workoutFor(DateTime d) => schedule[d.weekday] ?? const [];
IconData iconFor(String group) => switch (group) {
      'Chest' => Icons.favorite_outline,
      'Back' => Icons.accessibility_new,
      'Biceps' => Icons.fitness_center,
      'Triceps' => Icons.sports_gymnastics,
      'Shoulders' => Icons.airline_seat_recline_extra,
      'Legs' => Icons.directions_run,
      'Abs' => Icons.grid_4x4,
      'Dead Hang' => Icons.pan_tool_alt_outlined,
      _ => Icons.bolt,
    };
Color accentFor(String group) => group == 'Dead Hang' ? cyan : blue;

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.selected,
    required this.now,
    required this.onSelect,
    required this.onToday,
    required this.onGroup,
    required this.language,
    required this.onLanguageChanged,
    required this.onSettings,
  });
  final DateTime selected, now;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onToday;
  final ValueChanged<String> onGroup;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onSettings;
  @override
  Widget build(BuildContext context) {
    final groupsToday = workoutFor(selected);
    final rest = groupsToday.isEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            const Wordmark(),
            const Spacer(),
            LanguageSelector(value: language, onChanged: onLanguageChanged),
            IconButton(
                onPressed: onSettings, icon: const Icon(Icons.tune_rounded)),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          '${weekdayFor(context, selected).toUpperCase()}  ·  ${monthNameFor(context, selected.month)} ${selected.day}',
          style: const TextStyle(
            color: muted,
            fontSize: 12,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          rest
              ? _label(
                  context, 'Recover with intention', 'इरादे के साथ आराम करें')
              : _label(
                  context, 'Built by discipline.', 'अनुशासन से हर दिन बेहतर।'),
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        WeekStrip(
          selected: selected,
          now: now,
          onSelect: onSelect,
          onToday: onToday,
        ),
        const SizedBox(height: 18),
        WorkoutHero(groups: groupsToday, rest: rest, selected: selected),
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              _label(context, 'TODAY’S FOCUS', 'आज का लक्ष्य'),
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
                color: muted,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => onGroup('Dead Hang'),
              child: Text(_label(context, 'DAILY GUIDE', 'दैनिक गाइड')),
            ),
          ],
        ),
        if (rest) ...[
          const RecoveryCard(),
          const SizedBox(height: 14),
        ] else
          ...groupsToday.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GroupCard(group: g, onTap: () => onGroup(g)),
            ),
          ),
        const SizedBox(height: 8),
        GroupCard(
          group: 'Dead Hang',
          daily: true,
          onTap: () => onGroup('Dead Hang'),
        ),
      ],
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});
  @override
  Widget build(BuildContext context) => const Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'REP ',
              style: TextStyle(
                color: Color(0xFF28332B),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
            TextSpan(
              text: 'X',
              style: TextStyle(
                color: cyan,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );
}

class LanguageSelector extends StatelessWidget {
  const LanguageSelector(
      {super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
        tooltip: _label(context, 'App language', 'ऐप की भाषा'),
        icon: const Icon(Icons.translate_rounded, color: cyan),
        onSelected: onChanged,
        itemBuilder: (context) => [
          for (final item in const [
            ('en', 'English'),
            ('hi', 'हिन्दी'),
            ('hinglish', 'Hinglish')
          ])
            PopupMenuItem(
                value: item.$1,
                child: Row(children: [
                  if (item.$1 == value) const Icon(Icons.check, size: 18),
                  if (item.$1 == value) const SizedBox(width: 8),
                  Text(item.$2),
                ])),
        ],
      );
}

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.selected,
    required this.now,
    required this.onSelect,
    required this.onToday,
  });
  final DateTime selected, now;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onToday;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            children: [
              Text(
                _label(context, 'YOUR WEEK', 'आपका सप्ताह'),
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              IconButton(
                tooltip: _label(context, 'Previous week', 'पिछला सप्ताह'),
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    onSelect(selected.subtract(const Duration(days: 7))),
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onToday,
                icon: const Icon(Icons.my_location, size: 14),
                label: Text(_label(context, 'Today', 'आज')),
              ),
              IconButton(
                tooltip: _label(context, 'Next week', 'अगला सप्ताह'),
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    onSelect(selected.add(const Duration(days: 7))),
                icon: const Icon(Icons.chevron_right, size: 18),
              ),
            ],
          ),
          Row(
            children: weekFor(selected).map((d) {
              final isSel = d.year == selected.year &&
                  d.month == selected.month &&
                  d.day == selected.day;
              final isToday = d.year == now.year &&
                  d.month == now.month &&
                  d.day == now.day;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelect(d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: isSel ? blue : panel,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isToday && !isSel
                            ? cyan.withValues(alpha: .6)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayInitials(context)[d.weekday - 1],
                          style: TextStyle(
                            color: isSel ? const Color(0xFF28332B) : muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            color: const Color(0xFF28332B),
                            fontWeight:
                                isSel ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: workoutFor(d).isEmpty
                                ? Colors.transparent
                                : cyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
}

class WorkoutHero extends StatelessWidget {
  const WorkoutHero({
    super.key,
    required this.groups,
    required this.rest,
    required this.selected,
  });
  final List<String> groups;
  final bool rest;
  final DateTime selected;
  @override
  Widget build(BuildContext context) {
    final title = rest
        ? _label(context, 'SUNDAY RESET', 'रविवार की रिकवरी')
        : "${isSameDate(selected, DateTime.now()) ? _label(context, 'TODAY’S', 'आज का') : weekdayFor(context, selected).toUpperCase()} ${_label(context, 'WORKOUT', 'वर्कआउट')}";
    final workoutName = rest
        ? _label(context, 'REST &\nRECOVERY', 'आराम और\nरिकवरी')
        : groups.map((e) => _groupLabel(context, e)).join(' + ');
    final count = groups.fold<int>(
      0,
      (n, g) => n + (exercises[g]?.length ?? 0),
    );
    return Container(
      height: 190,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9EFEA), Color(0xFFF6F7F4), Color(0xFFF6F7F4)],
        ),
        border: Border.all(color: blue.withValues(alpha: .28)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -30,
            child: Icon(
              rest ? Icons.spa_outlined : Icons.bolt,
              size: 180,
              color: cyan.withValues(alpha: .09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: cyan,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.7,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                workoutName,
                style: const TextStyle(
                  fontSize: 27,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                rest
                    ? _label(context, 'Restore. Refuel. Return stronger.',
                        'आराम करें, ऊर्जा लौटाएँ, और अधिक मज़बूत बनें।')
                    : '$count ${_label(context, 'exercise options · Choose your focus', 'व्यायाम विकल्प · अपना लक्ष्य चुनें')}',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.onTap,
    this.daily = false,
  });
  final String group;
  final VoidCallback onTap;
  final bool daily;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 114,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE1E7E1)),
          ),
          child: Row(
            children: [
              Container(
                width: 67,
                height: 78,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      accentFor(group).withValues(alpha: .32),
                      accentFor(group).withValues(alpha: .05),
                    ],
                  ),
                ),
                child: Icon(iconFor(group), size: 34, color: accentFor(group)),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (daily)
                      Text(
                        _label(context, 'EVERY DAY', 'हर दिन'),
                        style: const TextStyle(
                          color: cyan,
                          fontWeight: FontWeight.w900,
                          fontSize: 9,
                          letterSpacing: 1.3,
                        ),
                      ),
                    Text(
                      _groupLabel(context, group),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      daily
                          ? _label(
                              context,
                              'Grip, hang, and let your shoulders lengthen.',
                              'पकड़ बनाएँ, लटकें और कंधों को आराम से फैलने दें।')
                          : '${exercises[group]?.length ?? 0} ${_label(context, 'exercise options · Explore technique', 'व्यायाम विकल्प · तकनीक देखें')}',
                      style: const TextStyle(color: muted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 15, color: muted),
            ],
          ),
        ),
      );
}

class RecoveryCard extends StatelessWidget {
  const RecoveryCard({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'Use today to sleep well, eat enough, and move gently. Comfortable mobility and easy walking can support recovery. Keep effort low and listen to your body.',
          style: TextStyle(color: muted, height: 1.5),
        ),
      );
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onToday,
    required this.onGroup,
    required this.language,
  });
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onToday;
  final ValueChanged<String> onGroup;
  final String language;
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime month = DateTime(widget.selected.year, widget.selected.month);
  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected.year != widget.selected.year ||
        oldWidget.selected.month != widget.selected.month) {
      month = DateTime(widget.selected.year, widget.selected.month);
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Wordmark(),
        const SizedBox(height: 24),
        Row(
          children: [
            IconButton(
              onPressed: () =>
                  setState(() => month = DateTime(month.year, month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Center(
                child: DropdownButton<int>(
                  value: month.year,
                  underline: const SizedBox(),
                  items: List.generate(
                    201,
                    (i) => DropdownMenuItem(
                      value: DateTime.now().year - 100 + i,
                      child: Text('${DateTime.now().year - 100 + i}'),
                    ),
                  ),
                  onChanged: (y) => y == null
                      ? null
                      : setState(() => month = DateTime(y, month.month)),
                ),
              ),
            ),
            Text(
              '${monthNameFor(context, month.month)} ',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            IconButton(
              onPressed: () =>
                  setState(() => month = DateTime(month.year, month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          children: _weekdayInitials(context)
              .map(
                (s) => Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Text(
                        s,
                        style: const TextStyle(
                          color: muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ((offset + count + 6) ~/ 7) * 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
          ),
          itemBuilder: (context, i) {
            final n = i - offset + 1;
            if (n < 1 || n > count) return const SizedBox();
            final d = DateTime(month.year, month.month, n),
                sel = d.year == widget.selected.year &&
                    d.month == widget.selected.month &&
                    d.day == widget.selected.day,
                today = d.year == DateTime.now().year &&
                    d.month == DateTime.now().month &&
                    d.day == DateTime.now().day;
            return InkWell(
              onTap: () => widget.onSelect(d),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  color: sel ? blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: today && !sel ? Border.all(color: cyan) : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$n',
                      style: TextStyle(
                        color: sel
                            ? const Color(0xFF28332B)
                            : const Color(0xFF5E695F),
                        fontWeight: sel ? FontWeight.w900 : FontWeight.w500,
                      ),
                    ),
                    if (workoutFor(d).isEmpty)
                      const SizedBox(height: 3)
                    else
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: cyan,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: () => setState(() => month = DateTime.now()),
          icon: const Icon(Icons.my_location),
          label: Text(_label(context, 'Jump to today', 'आज पर जाएँ')),
        ),
        WorkoutHero(
          groups: workoutFor(widget.selected),
          rest: workoutFor(widget.selected).isEmpty,
          selected: widget.selected,
        ),
        const SizedBox(height: 18),
        Text(
          '${_label(context, 'SCHEDULE', 'कार्यक्रम')} · ${weekdayFor(context, widget.selected).toUpperCase()}',
          style: const TextStyle(
            color: muted,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        if (workoutFor(widget.selected).isEmpty)
          const RecoveryCard()
        else
          ...workoutFor(widget.selected).map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GroupCard(group: g, onTap: () => widget.onGroup(g)),
            ),
          ),
        GroupCard(
          group: 'Dead Hang',
          daily: true,
          onTap: () => widget.onGroup('Dead Hang'),
        ),
      ],
    );
  }
}

class ExplorerScreen extends StatefulWidget {
  const ExplorerScreen({super.key, required this.onGroup});
  final ValueChanged<String> onGroup;
  @override
  State<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends State<ExplorerScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Wordmark(),
          const SizedBox(height: 20),
          Text(
            _label(context, 'Find your movement.', 'अपना व्यायाम खोजें।'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 15),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: _label(context, 'Search exercises or muscle groups',
                  'व्यायाम या मांसपेशी खोजें'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 19),
          ...groups
              .where(
                (g) =>
                    g.toLowerCase().contains(query.toLowerCase()) ||
                    (exercises[g] ?? []).any(
                      (e) => e.toLowerCase().contains(query.toLowerCase()),
                    ),
              )
              .map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: GroupCard(
                    group: g,
                    daily: g == 'Dead Hang',
                    onTap: () => widget.onGroup(g),
                  ),
                ),
              ),
        ],
      );
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.group});
  final String group;
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String query = '', equipment = 'All equipment', difficulty = 'Any level';
  late final Future<List<Map<String, dynamic>>> catalogue =
      _loadExerciseCatalogue();

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: catalogue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Scaffold(
              appBar: AppBar(title: Text(_groupLabel(context, widget.group))),
              body: Center(
                child: snapshot.hasError
                    ? Text(_label(
                        context,
                        'Exercise guide could not be loaded.',
                        'व्यायाम गाइड लोड नहीं हो सकी।'))
                    : const CircularProgressIndicator(),
              ),
            );
          }
          final recordsByName = {
            for (final record in snapshot.data!)
              record['name'] as String: record,
          };
          return _buildLibrary(context, recordsByName);
        },
      );

  Widget _buildLibrary(
    BuildContext context,
    Map<String, Map<String, dynamic>> recordsByName,
  ) {
    final items = exercises[widget.group] ?? [];
    final filtered = items.where((e) {
      final eq = equipmentFor(e);
      final diff = difficultyFor(e);
      return e.toLowerCase().contains(query.toLowerCase()) &&
          (equipment == 'All equipment' || eq == equipment) &&
          (difficulty == 'Any level' || diff == difficulty);
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_groupLabel(context, widget.group),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            '${items.length} ${_label(context, 'MOVEMENTS · TECHNIQUE GUIDE', 'व्यायाम · तकनीक गाइड')}',
            style: const TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText:
                  '${_label(context, 'Search', 'खोजें')} ${_groupLabel(context, widget.group).toLowerCase()}',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              DropdownButton<String>(
                value: equipment,
                items: [
                  'All equipment',
                  'Dumbbell',
                  'Barbell',
                  'EZ-Bar',
                  'Cable',
                  'Machine',
                  'Bodyweight'
                ]
                    .map((v) => DropdownMenuItem(
                        value: v,
                        child: Text(_filterLabel(context, v),
                            style: const TextStyle(fontSize: 12))))
                    .toList(),
                onChanged: (v) => setState(() => equipment = v ?? equipment),
              ),
              DropdownButton<String>(
                value: difficulty,
                items: ['Any level', 'Beginner', 'Intermediate', 'Advanced']
                    .map((v) => DropdownMenuItem(
                        value: v,
                        child: Text(_filterLabel(context, v),
                            style: const TextStyle(fontSize: 12))))
                    .toList(),
                onChanged: (v) => setState(() => difficulty = v ?? difficulty),
              ),
              TextButton(
                onPressed: () => setState(() {
                  equipment = 'All equipment';
                  difficulty = 'Any level';
                  query = '';
                }),
                child: Text(_label(context, 'Reset', 'रीसेट')),
              ),
            ],
          ),
          ...filtered.map((name) {
            final record = recordsByName[name] ?? const <String, dynamic>{};
            final media =
                Map<String, dynamic>.from(record['media'] ?? const {});
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ExerciseRow(
                name: _exerciseLabel(context, name),
                primaryMuscles:
                    List<String>.from(record['primary_muscles'] ?? const [])
                        .map((m) => _muscleLabel(context, m))
                        .toList(),
                secondaryMuscles:
                    List<String>.from(record['secondary_muscles'] ?? const [])
                        .map((m) => _muscleLabel(context, m))
                        .toList(),
                imagePath: media['thumbnail'] as String?,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) =>
                          DetailScreen(name: name, group: widget.group)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

String equipmentFor(String e) {
  final n = e.toLowerCase();
  if (n.contains('dumbbell')) {
    return 'Dumbbell';
  }
  if (n.contains('barbell') ||
      n.contains('bench press') ||
      n.contains('squat') ||
      n.contains('romanian deadlift')) {
    return 'Barbell';
  }
  if (n.contains('ez-bar')) {
    return 'EZ-Bar';
  }
  if (n.contains('cable') ||
      n.contains('pulldown') ||
      n.contains('pushdown') ||
      n.contains('face pull')) {
    return 'Cable';
  }
  if (n.contains('machine') ||
      n.contains('pec deck') ||
      n.contains('leg press') ||
      n.contains('leg extension') ||
      n.contains('leg curl')) {
    return 'Machine';
  }
  return 'Bodyweight';
}

String _filterLabel(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'hi') return value;
  return const {
        'All equipment': 'सभी उपकरण',
        'Dumbbell': 'डम्बल',
        'Barbell': 'बारबेल',
        'EZ-Bar': 'ईज़ी-बार',
        'Cable': 'केबल',
        'Machine': 'मशीन',
        'Bodyweight': 'शरीर का वजन',
        'Any level': 'कोई भी स्तर',
        'Beginner': 'शुरुआती',
        'Intermediate': 'मध्यम',
        'Advanced': 'उन्नत',
      }[value] ??
      value;
}

String _difficultyLabel(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'hi') return value;
  return const {
        'Beginner': 'शुरुआती',
        'Intermediate': 'मध्यम',
        'Advanced': 'उन्नत'
      }[value] ??
      value;
}

String difficultyFor(String e) => [
      'Bulgarian Split Squat',
      'Barbell Overhead Press',
      'Pull-Ups',
      'Parallel-Bar Triceps Dips',
      'T-Bar Row',
      'Romanian Deadlift',
      'Hanging Knee Raises',
    ].contains(e)
        ? 'Advanced'
        : 'Intermediate';

class ExerciseRow extends StatelessWidget {
  const ExerciseRow({
    super.key,
    required this.name,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.imagePath,
    required this.onTap,
  });

  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String? imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE1E7E1)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 58,
                    height: 64,
                    child: imagePath == null
                        ? const ColoredBox(
                            color: raised,
                            child: Icon(Icons.fitness_center, color: cyan))
                        : Image.asset(
                            imagePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                    color: raised,
                                    child: Icon(Icons.fitness_center,
                                        color: cyan)),
                          ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: Color(0xFF28332B),
                              fontWeight: FontWeight.w800,
                              fontSize: 14)),
                      const SizedBox(height: 3),
                      Text(
                          '${_filterLabel(context, equipmentFor(name))}  /  ${_difficultyLabel(context, difficultyFor(name))}',
                          style: const TextStyle(color: muted, fontSize: 10)),
                      if (primaryMuscles.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                                _label(context, 'HITS',
                                    '\u092e\u0941\u0916\u094d\u092f \u0932\u0915\u094d\u0937\u094d\u092f'),
                                style: const TextStyle(
                                    color: Color(0xFFFF7379),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: .8)),
                            ...primaryMuscles.map(
                                (muscle) => _muscleTag(muscle, primary: true)),
                            if (secondaryMuscles.isNotEmpty)
                              Text(
                                  _label(context, 'SUPPORTS',
                                      '\u0938\u0939\u093e\u092f\u0915'),
                                  style: const TextStyle(
                                      color: Color(0xFFFFC267),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: .8)),
                            ...secondaryMuscles.map(
                                (muscle) => _muscleTag(muscle, primary: false)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Padding(
                    padding: EdgeInsets.only(top: 18),
                    child: Icon(Icons.chevron_right, color: muted)),
              ],
            ),
          ),
        ),
      );

  Widget _muscleTag(String muscle, {required bool primary}) {
    final color = primary ? const Color(0xFFFF7379) : const Color(0xFFFFC267);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        border: Border.all(color: color.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(muscle,
          style: TextStyle(
              color: color, fontSize: 9, fontWeight: FontWeight.w800)),
    );
  }
}

Future<List<Map<String, dynamic>>> _loadExerciseCatalogue() async {
  final raw = await rootBundle.loadString('assets/data/exercises.json');
  return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
}

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.name, required this.group});
  final String name, group;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final Future<List<Map<String, dynamic>>> catalogue =
      _loadExerciseCatalogue();

  @override
  Widget build(
    BuildContext context,
  ) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: catalogue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Scaffold(
              appBar: AppBar(title: const Wordmark()),
              body: Center(
                child: snapshot.hasError
                    ? const Text('Exercise guide could not be loaded.')
                    : const CircularProgressIndicator(),
              ),
            );
          }
          final records = snapshot.data!;
          final record = records.firstWhere(
            (entry) => entry['name'] == widget.name,
            orElse: () => <String, dynamic>{},
          );
          final primaryMuscles = List<String>.from(
            record['primary_muscles'] ?? const [],
          );
          final secondaryMuscles = List<String>.from(
            record['secondary_muscles'] ?? const [],
          );
          final muscleTargetSource = Map<String, dynamic>.from(
            record['muscle_target_source'] ?? const {},
          );
          final execution = List<String>.from(
            record['execution_steps'] ?? const [],
          );
          final media = Map<String, dynamic>.from(record['media'] ?? const {});
          final thumbnail = media['thumbnail'] as String?;
          final movementStart = media['starting_position'] as String?;
          final movementEnd = media['finishing_position'] as String?;
          final muscleMap = media['muscle_map'] as String?;
          return Scaffold(
            appBar: AppBar(title: const Wordmark()),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _movementIllustration(
                  movementStart ?? thumbnail,
                  movementEnd ?? movementStart ?? thumbnail,
                ),
                const SizedBox(height: 20),
                Text(
                  _exerciseLabel(context, widget.name),
                  style: const TextStyle(
                      fontSize: 27, fontWeight: FontWeight.w900),
                ),
                Text(
                  '${_groupLabel(context, widget.group).toUpperCase()}  ·  ${_filterLabel(context, '${record['equipment'] ?? equipmentFor(widget.name)}')}  ·  ${_difficultyLabel(context, '${record['difficulty'] ?? difficultyFor(widget.name)}')}  ·  ${record['classification'] ?? _label(context, 'Exercise', 'व्यायाम')}',
                  style: const TextStyle(
                    color: cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .9,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _stat(_label(context, 'SETS', 'सेट'),
                        '${record['recommended_sets'] ?? '3'}'),
                    _stat(
                      _label(context, 'REPS', 'रेप'),
                      '${record['recommended_reps_or_duration'] ?? '8–12'}',
                    ),
                    _stat(_label(context, 'REST', 'आराम'),
                        '${record['recommended_rest'] ?? '60–120 sec'}'),
                  ],
                ),
                const SizedBox(height: 20),
                if (muscleMap != null)
                  _muscleFocusPanel(
                    context,
                    muscleMap,
                    primaryMuscles,
                    secondaryMuscles,
                    muscleTargetSource,
                  ),
                _section(
                  _label(context, 'Setup', 'सेटअप'),
                  _guideText(context, record, 'setup',
                      '${record['setup'] ?? 'Set up the equipment securely and begin conservatively.'}'),
                ),
                _section(
                  _label(context, 'Starting position', 'शुरुआती स्थिति'),
                  _guideText(context, record, 'starting_position',
                      '${record['starting_position'] ?? 'Establish a balanced, comfortable starting position.'}'),
                ),
                _section(
                    _label(context, 'Execution', 'करने का तरीका'),
                    _guideText(context, record, 'execution_steps',
                        execution.join('\n\n'))),
                _section(
                  _label(
                      context, 'Breathing & posture', 'साँस और शरीर की स्थिति'),
                  '${_guideText(context, record, 'breathing', '${record['breathing'] ?? ''}')}\n\n${_guideText(context, record, 'posture', '${record['posture'] ?? ''}')}',
                ),
                _section(
                    _label(context, 'Common mistakes', 'आम गलतियाँ'),
                    _guideText(context, record, 'common_mistakes',
                        '${record['common_mistakes'] ?? ''}')),
                _section(
                  _label(context, 'Finishing position', 'अंतिम स्थिति'),
                  _guideText(context, record, 'finishing_position',
                      '${record['finishing_position'] ?? ''}'),
                ),
              ],
            ),
          );
        },
      );
}

Widget _movementIllustration(String? startPath, String? endPath) => Container(
      height: 246,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFE1E7E1)),
      ),
      child: Row(
        children: [
          Expanded(child: _movementFrame(startPath, 'START')),
          Container(width: 1, color: const Color(0xFFD6DED6)),
          Expanded(child: _movementFrame(endPath, 'FINISH')),
        ],
      ),
    );

Widget _movementFrame(String? path, String label) => Stack(
      fit: StackFit.expand,
      children: [
        if (path != null)
          Image.asset(
            path,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.fitness_center_rounded,
              color: cyan,
              size: 44,
            ),
          )
        else
          const Icon(Icons.fitness_center_rounded, color: cyan, size: 44),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9),
            color: const Color(0xCC080C14),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF28332B),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
      ],
    );

Widget _muscleFocusPanel(
  BuildContext context,
  String muscleMap,
  List<String> primary,
  List<String> secondary,
  Map<String, dynamic> targetSource,
) =>
    Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE1E7E1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 132,
            child: SvgPicture.asset(
              muscleMap,
              fit: BoxFit.contain,
              semanticsLabel:
                  'Front and back anatomy map with target muscles highlighted',
              placeholderBuilder: (context) => const Center(
                child: CircularProgressIndicator(strokeWidth: 2, color: cyan),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _label(context, 'MUSCLES WORKED',
                      '\u0915\u093e\u092e \u0915\u0930\u0928\u0947 \u0935\u093e\u0932\u0940 \u092e\u093e\u0902\u0938\u092a\u0947\u0936\u093f\u092f\u093e\u0901'),
                  style: const TextStyle(
                    color: Color(0xFF28332B),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                if (primary.isNotEmpty) ...[
                  _MuscleLegend(
                      color: const Color(0xFFDC2626),
                      label: _label(context, 'PRIMARY',
                          '\u092e\u0941\u0916\u094d\u092f')),
                  const SizedBox(height: 4),
                  Text(primary.join(', '),
                      style: const TextStyle(fontSize: 12)),
                ],
                if (secondary.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  _MuscleLegend(
                      color: const Color(0xFFF59E0B),
                      label: _label(context, 'SUPPORTING',
                          '\u0938\u0939\u093e\u092f\u0915')),
                  const SizedBox(height: 4),
                  Text(secondary.join(', '),
                      style: const TextStyle(fontSize: 12)),
                ],
                const SizedBox(height: 10),
                const Text(
                  'Labels name the muscles; the diagram highlights the matching anatomy regions.',
                  style: TextStyle(color: muted, fontSize: 8),
                ),
                const SizedBox(height: 4),
                Text(
                  "Muscle data: ${targetSource['source_exercise_name'] ?? 'wger exercise database'} (wger #${targetSource['source_exercise_id'] ?? ''}); ${targetSource['creator'] ?? 'wger contributor'}; ${_displayMuscleLicense(targetSource['license']?.toString() ?? '')}. Adapted: ${targetSource['changes'] ?? 'muscle labels normalized for REP X'}. Source: ${targetSource['source_url'] ?? 'https://wger.de'}. License: ${targetSource['license_url'] ?? 'https://wger.de'}",
                  style: const TextStyle(color: muted, fontSize: 8),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Movement art: Open Exercise Illustrations / CC0 (AI-generated). Anatomy: Hicham El Boussarghini / MIT via Anatome.',
                  style: TextStyle(color: muted, fontSize: 8),
                ),
              ],
            ),
          ),
        ],
      ),
    );

String _displayMuscleLicense(String sourceLicense) => switch (sourceLicense) {
      'CC-BY-SA 3' => 'CC BY-SA 3.0',
      'CC-BY-SA 4' => 'CC BY-SA 4.0',
      'CC0' => 'CC0 1.0',
      '' => 'license recorded in bundled credits',
      _ => sourceLicense,
    };

class _MuscleLegend extends StatelessWidget {
  const _MuscleLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
        ],
      );
}

Widget _stat(String label, String value) => Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: muted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
          ],
        ),
      ),
    );
Widget _section(String title, String body) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E7E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 18,
                decoration: BoxDecoration(
                  color: cyan,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF28332B),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            body,
            style: const TextStyle(color: muted, height: 1.55, fontSize: 13),
          ),
        ],
      ),
    );

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(
      {super.key, this.language = 'en', this.onLanguageChanged});
  final String language;
  final ValueChanged<String>? onLanguageChanged;
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Wordmark(),
          const SizedBox(height: 25),
          Row(children: [
            Expanded(
                child: Text(
              _label(context, 'Settings', 'सेटिंग्स'),
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
            )),
            if (onLanguageChanged != null)
              LanguageSelector(value: language, onChanged: onLanguageChanged!)
          ]),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined, color: cyan),
            title: Text(_label(context, 'Appearance', 'दिखावट')),
            subtitle:
                Text(_label(context, 'Light · Sage Green', 'हल्का · सेज हरा')),
            tileColor: panel,
          ),
          ListTile(
            leading: const Icon(Icons.animation, color: cyan),
            title:
                Text(_label(context, 'Motion & media', 'गतिशीलता और मीडिया')),
            subtitle: Text(_label(
                context,
                'Lightweight transitions · Media on demand',
                'हल्के बदलाव · ज़रूरत पर मीडिया')),
            tileColor: panel,
          ),
          const SizedBox(height: 18),
          Text(
            _label(context, 'WEEKLY SPLIT', 'साप्ताहिक योजना'),
            style: const TextStyle(
              color: muted,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(
            7,
            (i) => ListTile(
              dense: true,
              title: Text(_localizedDay(context, i)),
              trailing: Text(
                schedule[i + 1]!.isEmpty
                    ? _label(context, 'Rest', 'आराम')
                    : schedule[i + 1]!
                        .map((g) => _groupLabel(context, g))
                        .join(' + '),
                style: const TextStyle(color: muted),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: cyan),
            title: Text(_label(context, 'About REP X', 'REP X के बारे में')),
            subtitle: Text(_label(context, 'Master Every Rep. · Version 1.0.0',
                'हर रेप में महारत · संस्करण 1.0.0')),
          ),
        ],
      );
}
