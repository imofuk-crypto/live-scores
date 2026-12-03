import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show DartPluginRegistrant, FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

// =====================================================================
// تطبيق "هدف" — حسب تصميم الواجهات (النسخة 2)
// =====================================================================

// ----- الألوان -----
Color get bg => store.light ? const Color(0xFFF4F6F5) : const Color(0xFF060807);
Color get card => store.light ? const Color(0xFFFFFFFF) : const Color(0xFF151917);
Color get card2 => store.light ? const Color(0xFFF7F9F8) : const Color(0xFF171B19);
Color get chip => store.light ? const Color(0xFFEEF1EF) : const Color(0xFF1A1F1C);
Color get chip2 => store.light ? const Color(0xFFE6EAE8) : const Color(0xFF1F2421);
Color get border => store.light ? const Color(0xFFDDE3DF) : const Color(0xFF232926);
Color get divider => store.light ? const Color(0xFFE9EDEB) : const Color(0xFF1F2421);
Color get rowLine => store.light ? const Color(0xFFEEF1EF) : const Color(0xFF1B201D);
Color get headerBg => store.light ? const Color(0xFFE2F1E8) : const Color(0xFF13261B);
Color get navBg => store.light ? const Color(0xFFFFFFFF) : const Color(0xFF121614);
Color get navLine => store.light ? const Color(0xFFE1E6E3) : const Color(0xFF222826);
const green = Color(0xFF157A41);
Color get greenL => store.light ? const Color(0xFF16924C) : const Color(0xFF3DD17A);
Color get greenBorder => store.light ? const Color(0xFF9FD3B4) : const Color(0xFF2E5A40);
const live = Color(0xFFFF4D57);
const liveT = Color(0xFFFF7A82);
Color get txt => store.light ? const Color(0xFF111614) : const Color(0xFFF2F4F3);
Color get mute => store.light ? const Color(0xFF65706B) : const Color(0xFF9AA39E);
Color get mute2 => store.light ? const Color(0xFF6E7873) : const Color(0xFF8E9893);
Color get faint => store.light ? const Color(0xFFA3ACA7) : const Color(0xFF5F6863);
Color get gray => store.light ? const Color(0xFF3C4541) : const Color(0xFFC9D1CC);
const flagRed = Color(0xFFCE1126);
const flagGreen = Color(0xFF1E9E55);
const yellowCard = Color(0xFFFACC15);
const subBlue = Color(0xFF60A5FA);
const lossRed = Color(0xFFB91C1C);

const api = 'https://site.api.espn.com/apis/site/v2/sports/soccer/';
const appVersion = '3.1.0';

// ----- أسماء الإحصائيات -----
const statNames = {
  'possessionPct': 'الاستحواذ %',
  'totalShots': 'التسديدات',
  'shotsOnTarget': 'على المرمى',
  'wonCorners': 'الركنيات',
  'foulsCommitted': 'الأخطاء',
  'yellowCards': 'بطاقات صفراء',
  'redCards': 'بطاقات حمراء',
  'offsides': 'التسلل',
  'saves': 'التصديات',
  'totalPasses': 'التمريرات',
  'passPct': 'دقة التمرير',
  'accuratePasses': 'تمريرات صحيحة',
  'totalTackles': 'الافتكاك',
  'interceptions': 'قطع الكرة',
  'totalCrosses': 'العرضيات',
  'blockedShots': 'تسديدات مصدودة',
  'shotPct': 'دقة التسديد',
  'penaltyKickGoals': 'أهداف من ركلات جزاء',
  'accurateCrosses': 'عرضيات صحيحة',
  'totalLongBalls': 'الكرات الطويلة',
  'accurateLongBalls': 'كرات طويلة صحيحة',
  'effectiveTackles': 'افتكاك ناجح',
  'totalClearance': 'الإبعاد',
  'effectiveClearance': 'إبعاد ناجح',
};
const statNamesEn = {
  'possessionPct': 'Possession %',
  'totalShots': 'Shots',
  'shotsOnTarget': 'On target',
  'wonCorners': 'Corners',
  'foulsCommitted': 'Fouls',
  'yellowCards': 'Yellow cards',
  'redCards': 'Red cards',
  'offsides': 'Offsides',
  'saves': 'Saves',
  'totalPasses': 'Passes',
  'passPct': 'Pass accuracy',
  'accuratePasses': 'Accurate passes',
  'totalTackles': 'Tackles',
  'interceptions': 'Interceptions',
  'totalCrosses': 'Crosses',
  'blockedShots': 'Blocked shots',
  'shotPct': 'Shot accuracy',
  'penaltyKickGoals': 'Penalty goals',
  'accurateCrosses': 'Accurate crosses',
  'totalLongBalls': 'Long balls',
  'accurateLongBalls': 'Accurate long balls',
  'effectiveTackles': 'Tackles won',
  'totalClearance': 'Clearances',
  'effectiveClearance': 'Effective clearances',
};
// الترتيب من الأهم للأقل أهمية
const statSections = <List<dynamic>>[
  ['أهم الإحصائيات', 'Top stats', ['possessionPct', 'totalShots', 'shotsOnTarget', 'wonCorners', 'yellowCards', 'redCards', 'foulsCommitted', 'offsides', 'saves']],
  ['التسديد', 'Shooting', ['blockedShots', 'shotPct', 'penaltyKickGoals']],
  ['التمرير', 'Passing', ['totalPasses', 'accuratePasses', 'passPct', 'totalCrosses', 'accurateCrosses', 'totalLongBalls', 'accurateLongBalls']],
  ['الدفاع', 'Defending', ['totalTackles', 'effectiveTackles', 'interceptions', 'totalClearance', 'effectiveClearance']],
];
const playerStatNames = {
  'totalGoals': 'أهداف',
  'goalAssists': 'تمريرات حاسمة',
  'totalShots': 'تسديدات',
  'shotsOnTarget': 'على المرمى',
  'saves': 'تصديات',
  'goalsConceded': 'أهداف مستقبلة',
  'foulsCommitted': 'أخطاء ارتكبها',
  'foulsSuffered': 'أخطاء عليه',
  'offsides': 'تسلل',
  'yellowCards': 'بطاقات صفراء',
  'redCards': 'بطاقات حمراء',
};
const playerStatNamesEn = {
  'totalGoals': 'Goals',
  'goalAssists': 'Assists',
  'totalShots': 'Shots',
  'shotsOnTarget': 'On target',
  'saves': 'Saves',
  'goalsConceded': 'Goals conceded',
  'foulsCommitted': 'Fouls committed',
  'foulsSuffered': 'Fouls won',
  'offsides': 'Offsides',
  'yellowCards': 'Yellow cards',
  'redCards': 'Red cards',
};
const posNames = {'G': 'حارس', 'D': 'مدافع', 'M': 'وسط', 'F': 'مهاجم'};
const posNamesEn = {'G': 'GK', 'D': 'DEF', 'M': 'MID', 'F': 'FWD'};
const icBall = Icons.sports_soccer_outlined;
const icStar = Icons.star_outline_rounded;
const icStarOn = Icons.star_rounded;

// ----- اللغة -----
bool get isEn => store.lang == 'en';
String t(String ar, String en) => isEn ? en : ar;
const weekdaysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const monthsAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String wd(DateTime d) => (isEn ? weekdaysEn : weekdaysAr)[d.weekday - 1];
String longDate(DateTime d) => isEn ? '${wd(d)} ${d.day} ${monthsEn[d.month - 1]}' : '${wd(d)} ${d.day} ${monthsAr[d.month - 1]}';

// البطولات: [الرمز، الاسم عربي، الاسم إنجليزي، المنطقة عربي، المنطقة إنجليزي]
const leagues = <List<String>>[
  ['uefa.champions', 'دوري أبطال أوروبا', 'Champions League', 'أوروبا', 'Europe'],
  ['eng.1', 'الدوري الإنجليزي', 'Premier League', 'إنجلترا', 'England'],
  ['esp.1', 'الدوري الإسباني', 'LaLiga', 'إسبانيا', 'Spain'],
  ['ita.1', 'الدوري الإيطالي', 'Serie A', 'إيطاليا', 'Italy'],
  ['ger.1', 'الدوري الألماني', 'Bundesliga', 'ألمانيا', 'Germany'],
  ['fra.1', 'الدوري الفرنسي', 'Ligue 1', 'فرنسا', 'France'],
  ['ksa.1', 'الدوري السعودي', 'Saudi Pro League', 'السعودية', 'Saudi Arabia'],
  ['fifa.world', 'كأس العالم', 'World Cup', 'دولي', 'International'],
  ['fifa.worldq.afc', 'تصفيات آسيا', 'AFC WC Qualifiers', 'آسيا', 'Asia'],
  ['afc.asian.cup', 'كأس آسيا', 'Asian Cup', 'آسيا', 'Asia'],
  ['afc.champions', 'أبطال آسيا للنخبة', 'AFC Champions League', 'آسيا', 'Asia'],
  ['fifa.friendly', 'مباريات ودية دولية', 'International Friendly', 'دولي', 'International'],
  ['uefa.europa', 'الدوري الأوروبي', 'Europa League', 'أوروبا', 'Europe'],
  ['uefa.europa.conf', 'دوري المؤتمر', 'Conference League', 'أوروبا', 'Europe'],
  ['por.1', 'الدوري البرتغالي', 'Liga Portugal', 'البرتغال', 'Portugal'],
  ['ned.1', 'الدوري الهولندي', 'Eredivisie', 'هولندا', 'Netherlands'],
  ['tur.1', 'الدوري التركي', 'Süper Lig', 'تركيا', 'Turkey'],
  ['usa.1', 'الدوري الأمريكي', 'MLS', 'أمريكا', 'USA'],
  ['eng.fa', 'كأس الاتحاد الإنجليزي', 'FA Cup', 'إنجلترا', 'England'],
  ['esp.copa_del_rey', 'كأس ملك إسبانيا', 'Copa del Rey', 'إسبانيا', 'Spain'],
  ['ita.coppa_italia', 'كأس إيطاليا', 'Coppa Italia', 'إيطاليا', 'Italy'],
];
List<String>? leagueDef(String id) {
  for (final l in leagues) {
    if (l[0] == id) return l;
  }
  return null;
}

String monthName(DateTime d) => isEn ? enMonths[d.month - 1] : arMonths[d.month - 1];
const arMonths = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];
const enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String leagueName(String id) {
  final l = leagueDef(id);
  return l == null ? id : (isEn ? l[2] : l[1]);
}

String leagueArea(String id) {
  final l = leagueDef(id);
  return l == null ? '' : (isEn ? l[4] : l[3]);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (d) => Material(
        color: bg,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('خطأ: ${d.exceptionAsString()}', style: TextStyle(color: mute, fontSize: 12)),
        ),
      );
  runApp(App());
}

class App extends StatefulWidget {
  App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    store.addListener(_r);
    store.init();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_r);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(useMaterial3: true, brightness: store.light ? Brightness.light : Brightness.dark);
    TextTheme tt;
    try {
      final fig = GoogleFonts.figtree().fontFamily;
      final ar = GoogleFonts.notoSansArabic().fontFamily;
      if (store.font == 'najaf') {
        // خط Najaf Sans (ملفاته بالمستودع) ولو حرف ما موجود بيه ياخذ من Noto Sans Arabic
        tt = base.textTheme.apply(fontFamily: 'Najaf Sans', fontFamilyFallback: [if (ar != null) ar], bodyColor: txt, displayColor: txt);
      } else if (store.font != 'noto' && appFonts.any((f) => f[0] == store.font)) {
        tt = GoogleFonts.getTextTheme(store.font, base.textTheme).apply(bodyColor: txt, displayColor: txt, fontFamilyFallback: [if (ar != null) ar]);
      } else {
        tt = (isEn ? GoogleFonts.figtreeTextTheme(base.textTheme) : GoogleFonts.notoSansArabicTextTheme(base.textTheme))
            .apply(bodyColor: txt, displayColor: txt, fontFamilyFallback: [if (isEn && ar != null) ar, if (!isEn && fig != null) fig]);
      }
    } catch (_) {
      tt = base.textTheme;
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      title: 'هدف',
      theme: base.copyWith(
        scaffoldBackgroundColor: store.bgColor,
        textTheme: tt,
        colorScheme: store.light ? ColorScheme.light(primary: greenL, onPrimary: Colors.white, surface: card) : ColorScheme.dark(primary: greenL, onPrimary: Colors.black, surface: card),
        dividerColor: divider,
        splashColor: Color(0x223DD17A),
        appBarTheme: AppBarTheme(backgroundColor: store.bgColor, foregroundColor: txt, elevation: 0, scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent),
      ),
      builder: (context, child) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(store.fontScale)),
          child: child!,
        ),
      ),
      home: Shell(),
    );
  }
}

// =====================================================================
// البيانات
// =====================================================================
class Game {
  final dynamic e;
  final String leagueId;
  Game(this.e, this.leagueId);
  String get leagueName_ => leagueDef(leagueId) != null ? leagueName(leagueId) : '${e['_lname'] ?? leagueId}';
  dynamic get c => (e['competitions'] as List).first;
  List get comps => c['competitors'] as List;
  dynamic _side(String s, bool first) {
    for (final x in comps) {
      if (x is Map && x['homeAway'] == s) return x;
    }
    return first ? comps.first : comps.last;
  }

  dynamic get home => _side('home', true);
  dynamic get away => _side('away', false);
  String get id => '${e['id']}';
  String get state => '${e['status']?['type']?['state'] ?? 'pre'}';
  String get statusName => '${e['status']?['type']?['name'] ?? ''}';
  DateTime get date => zt(DateTime.tryParse('${e['date']}') ?? DateTime.now());
  bool get isLive => state == 'in';
  bool get isPre => state == 'pre';
  bool get isPost => state == 'post';
  bool get isHalf => statusName == 'STATUS_HALFTIME';
  String get homeName => teamName(home);
  String get awayName => teamName(away);
  String get homeId => '${home['team']?['id']}';
  String get awayId => '${away['team']?['id']}';
  String get hsS => '${home['score'] ?? ''}';
  String get asS => '${away['score'] ?? ''}';
  int? get hs => int.tryParse(hsS);
  int? get as_ => int.tryParse(asS);
  String get venue => '${c['venue']?['fullName'] ?? ''}';
  String get minute => isHalf ? t('استراحة', 'HT') : '${e['status']?['displayClock'] ?? ''}';
}

class League {
  final String id;
  final String? logo;
  final List<Game> matches;
  League(this.id, this.logo, this.matches);
  String get name => leagueName(id);
  String get area => leagueArea(id);
}

String two(int n) => n.toString().padLeft(2, '0');

// المنطقة الزمنية المختارة (null = توقيت الموبايل)
DateTime zt(DateTime d) {
  final tz = store.tz;
  if (tz == null) return d.toLocal();
  final u = d.toUtc().add(Duration(minutes: tz));
  return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second);
}

DateTime nowZ() => zt(DateTime.now());
DateTime? parseZ(dynamic s) {
  final d = DateTime.tryParse('$s');
  return d == null ? null : zt(d);
}

const zones = <List<dynamic>>[
  [null, 'توقيت الموبايل', 'Device time'],
  [180, 'بغداد / الرياض / إسطنبول (UTC+3)', 'Baghdad / Riyadh / Istanbul (UTC+3)'],
  [210, 'طهران (UTC+3:30)', 'Tehran (UTC+3:30)'],
  [240, 'دبي / أبوظبي (UTC+4)', 'Dubai (UTC+4)'],
  [120, 'القاهرة / عمّان (UTC+2)', 'Cairo / Amman (UTC+2)'],
  [60, 'وسط أوروبا (UTC+1)', 'Central Europe (UTC+1)'],
  [0, 'لندن / غرينتش (UTC+0)', 'London / GMT (UTC+0)'],
  [-300, 'نيويورك (UTC-5)', 'New York (UTC-5)'],
];
String zoneLabel(int? tz) {
  for (final z in zones) {
    if (z[0] == tz) return isEn ? z[2] as String : z[1] as String;
  }
  return 'UTC${tz! >= 0 ? '+' : ''}${tz / 60}';
}

const bgOptions = <List<dynamic>>[
  ['green', 'أسود مخضر (الافتراضي)', 'Green black (default)', 0xFF060807],
  ['black', 'أسود', 'Black', 0xFF000000],
  ['gray', 'رمادي داكن', 'Dark gray', 0xFF17191B],
  ['navy', 'كحلي', 'Navy', 0xFF0B1220],
];

final messengerKey = GlobalKey<ScaffoldMessengerState>();
String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
String ymd(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';
String dm(DateTime d) => '${d.day}/${d.month}/${d.year}';
String teamName(dynamic t) => '${t['team']?['shortDisplayName'] ?? t['team']?['displayName'] ?? ''}';
String lastName(String n) {
  final p = n.trim().split(' ');
  return p.length > 1 ? p.sublist(1).join(' ') : n;
}

Future<dynamic> getJson(String url) async {
  final r = await http.get(Uri.parse(url)).timeout(Duration(seconds: 20));
  if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
  return jsonDecode(utf8.decode(r.bodyBytes));
}

// =====================================================================
// الإشعارات
// =====================================================================
class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _id = 1;

  static Future<void> init({bool ask = true}) async {
    try {
      await _p.initialize(InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      final an = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (ask) await an?.requestNotificationsPermission();
      await an?.createNotificationChannel(AndroidNotificationChannel('hadaf_bg', 'متابعة المباريات بالخلفية', description: 'إشعار ثابت حتى يقدر هدف يرسلك التنبيهات', importance: Importance.low, showBadge: false));
      _ready = true;
    } catch (_) {}
  }

  // كل نوع إله قناة وصوت خاص (ملفات الصوت بـ res/raw)
  static const sounds = {
    'goal': ['hadaf_goal', 'الأهداف', 'snd_goal'],
    'kick': ['hadaf_whistle', 'صافرة البداية والاستراحة', 'snd_whistle'],
    'half': ['hadaf_whistle', 'صافرة البداية والاستراحة', 'snd_whistle'],
    'end': ['hadaf_final', 'صافرة النهاية', 'snd_final'],
    'red': ['hadaf_red', 'البطاقات الحمراء', 'snd_red'],
    'pen': ['hadaf_pen', 'ركلات الجزاء', 'snd_pen'],
    'lineup': ['hadaf_lineup', 'التشكيلة الرسمية', 'snd_lineup'],
  };

  static Future<void> show(String title, String body, {String kind = ''}) async {
    if (!_ready) return;
    final snd = store.sounds ? sounds[kind] : null;
    try {
      await _p.show(
        (DateTime.now().millisecondsSinceEpoch ~/ 1000) % 100000 + (_id++),
        title,
        body,
        NotificationDetails(
          android: snd == null
              ? AndroidNotificationDetails('match_events', 'أحداث المباريات',
                  channelDescription: 'الأهداف وبداية ونهاية المباريات اللي تتابعها', importance: Importance.high, priority: Priority.high)
              : AndroidNotificationDetails(snd[0], snd[1],
                  channelDescription: 'تنبيهات هدف', importance: Importance.high, priority: Priority.high, playSound: true, sound: RawResourceAndroidNotificationSound(snd[2])),
        ),
      );
    } catch (_) {
      // إذا الصوت ما موجود، نرسل بالصوت العادي
      if (snd != null) {
        try {
          await _p.show((DateTime.now().millisecondsSinceEpoch ~/ 1000) % 100000 + (_id++), title, body,
              NotificationDetails(android: AndroidNotificationDetails('match_events', 'أحداث المباريات', importance: Importance.high, priority: Priority.high)));
        } catch (_) {}
      }
    }
  }
}

// =====================================================================
// المخزن
// =====================================================================
class DayData {
  final int offset;
  List<League> leagues = [];
  DayData(this.offset);
  List<Game> get games => [for (final l in leagues) ...l.matches];
}

class Store extends ChangeNotifier {
  String lang = 'ar';
  double fontScale = 1.0;
  bool notify = true;
  int day = 0;
  List<DayData> days = [DayData(0), DayData(1)];
  List<DayData> past = []; // الأيام السابقة (أمس، قبله...)
  bool prevBusy = false, nextBusy = false;
  int _gen = 0;
  int? tz; // دقائق فرق التوقيت، null = الموبايل
  Map<String, bool> nprefs = {'kick': true, 'goal': true, 'red': true, 'pen': true, 'lineup': true, 'half': true, 'end': true, 'inapp': true};
  String bgChoice = 'green';
  bool light = false; // الافتراضي داكن
  Set<String> collapsedL = {}; // البطولات المطوية بالرئيسية
  Map<String, List<String>> matchAlerts = {}; // تنبيهات مباراة معيّنة
  Set<String> lineupDone = {};
  bool translate = true;
  bool sounds = true;
  bool bgAlerts = true; // التنبيهات والتطبيق مسدود
  String font = 'najaf'; // najaf أو noto
  bool myLeagues = true; // نتائجي تشمل البطولات المفضلة
  int startTab = 2;
  int? requestedTab;
  List<String> newsLeagues = ['eng.1', 'esp.1', 'ita.1', 'uefa.champions'];
  bool showOdds = true;
  Set<String> newsOff = {}; // المصادر المطفأة
  Set<String> get newsSrc => {for (final x in newsSources) if (!newsOff.contains(x[0])) x[0]};
  String userName = '';
  Uint8List? avatar;
  Color get bgColor {
    if (light) return bg;
    for (final b in bgOptions) {
      if (b[0] == bgChoice) return Color(b[3] as int);
    }
    return bg;
  }

  final Map<String, String?> leagueLogos = {};
  bool loading = true;
  String? error;
  DateTime? updated;
  Set<String> follows = {}; // فريق: id ، بطولة: L:id ، مباراة: M:id
  Set<String> hidden = {}; // بطولات مخفية
  Map<String, dynamic> teams = {}; // id -> {n, logo}
  final Map<String, String> _snap = {}; // للإشعارات
  Timer? _timer;
  SharedPreferences? _p;
  int _tick = 0;

  Future<void> init() async {
    try {
      _p = await SharedPreferences.getInstance();
      readPrefs(_p!);
    } catch (_) {}
    notifyListeners();
    await Notifier.init();
    await load();
    BgService.sync();
    _timer = Timer.periodic(Duration(seconds: 30), (_) {
      _tick++;
      load(silent: true, onlyFirst: _tick % 6 != 0);
    });
  }

  void readPrefs(SharedPreferences p) {
      follows = (p.getStringList('favs') ?? []).toSet();
    hidden = (p.getStringList('hidden') ?? []).toSet();
    lang = p.getString('lang') ?? 'ar';
    fontScale = p.getDouble('font') ?? 1.0;
    notify = p.getBool('notify') ?? true;
    teams = Map<String, dynamic>.from(jsonDecode(p.getString('teams') ?? '{}') as Map);
    final z = p.getInt('tz') ?? -9999;
    tz = z == -9999 ? null : z;
    nprefs.addAll(Map<String, bool>.from(jsonDecode(p.getString('nprefs') ?? '{}') as Map));
    bgChoice = p.getString('bg') ?? 'green';
    light = p.getBool('light') ?? false;
    collapsedL = (p.getStringList('collapsedL') ?? []).toSet();
    translate = p.getBool('translate') ?? true;
    sounds = p.getBool('sounds') ?? true;
    font = p.getString('font') ?? 'najaf';
    final ma = jsonDecode(p.getString('matchAlerts') ?? '{}') as Map;
    matchAlerts = {for (final e in ma.entries) '${e.key}': List<String>.from(e.value as List)};
    myLeagues = p.getBool('myLeagues') ?? true;
    startTab = p.getInt('startTab') ?? 2;
    newsLeagues = p.getStringList('newsLeagues') ?? newsLeagues;
    showOdds = p.getBool('odds') ?? true;
    newsOff = (p.getStringList('newsOff') ?? []).toSet();
    userName = p.getString('userName') ?? '';
    final av = p.getString('avatar');
    if (av != null && av.isNotEmpty) avatar = base64Decode(av);
    bgAlerts = p.getBool('bgAlerts') ?? true;
  }

  DateTime dayDate(int o) {
    final n = nowZ();
    return DateTime(n.year, n.month, n.day).add(Duration(days: o));
  }

  String dayLabel(int o) {
    if (o == 0) return t('اليوم', 'Today');
    if (o == -1) return t('أمس', 'Yesterday');
    if (o == 1) return t('غداً', 'Tomorrow');
    return longDate(dayDate(o));
  }

  Future<List<League>> _fetchDay(int o) async {
    final d = ymd(dayDate(o));
    final ls = leagues.where((l) => !hidden.contains(l[0])).toList();
    final res = await Future.wait(ls.map((l) async {
      try {
        final j = await getJson('$api${l[0]}/scoreboard?dates=$d');
        String? lg;
        final lgs = j['leagues'] as List?;
        if (lgs != null && lgs.isNotEmpty) {
          final logos = lgs.first['logos'] as List?;
          if (logos != null && logos.isNotEmpty) {
            lg = '${logos.first['href']}';
            for (final x in logos) {
              if ('${x['rel']}'.contains('dark')) darkLogos[lg] = '${x['href']}';
            }
          }
        }
        if (lg != null) leagueLogos[l[0]] = lg;
        final evs = (j['events'] as List? ?? []).map((e) => Game(e, l[0])).toList();
        return League(l[0], lg, evs);
      } catch (_) {
        return null;
      }
    }));
    return res.whereType<League>().toList();
  }

  Future<void> load({bool silent = false, bool onlyFirst = false}) async {
    if (!silent) {
      loading = true;
      notifyListeners();
    }
    final first = await _fetchDay(day);
    if (first.isNotEmpty) days[0].leagues = first;
    if (!onlyFirst) {
      final second = await _fetchDay(day + 1);
      if (second.isNotEmpty) days[1].leagues = second;
    }
    loading = false;
    if (first.isEmpty && days[0].leagues.isEmpty) {
      error = t('ما كدرت أوصل للنتائج. تأكد من الإنترنت واسحب للتحديث.', 'Could not load scores. Check your connection and pull to refresh.');
    } else {
      error = null;
      updated = DateTime.now();
      _checkEvents();
    }
    notifyListeners();
    if (!silent && past.isEmpty) loadPrev();
  }

  // تحميل يوم سابق (من تصعد لفوق)
  Future<void> loadPrev() async {
    if (prevBusy || past.length >= 90) return;
    prevBusy = true;
    notifyListeners();
    final g = _gen;
    final o = day - 1 - past.length;
    final ls = await _fetchDay(o);
    if (g == _gen) past.add(DayData(o)..leagues = ls);
    prevBusy = false;
    notifyListeners();
  }

  // تحميل يوم لاحق (من تنزل لتحت)
  Future<void> loadNext() async {
    if (nextBusy || days.length >= 30 || loading) return;
    nextBusy = true;
    notifyListeners();
    final g = _gen;
    final o = day + days.length;
    final ls = await _fetchDay(o);
    if (g == _gen) days.add(DayData(o)..leagues = ls);
    nextBusy = false;
    notifyListeners();
  }

  void setDay(int o) {
    day = o;
    _gen++;
    days = [DayData(o), DayData(o + 1)];
    past = [];
    prevBusy = false;
    nextBusy = false;
    _snap.clear();
    load();
  }

  List<Game> get allGames => [for (final d in days) ...d.games, for (final d in past) ...d.games];
  List<Game> get todayGames => days[0].games;
  int get liveCount => allGames.where((g) => g.isLive).length;

  bool isFav(String key) => follows.contains(key);
  bool followedGame(Game g) => isFav('M:${g.id}') || isFav(g.homeId) || isFav(g.awayId) || (myLeagues && isFav('L:${g.leagueId}'));
  bool alertGame(Game g) => isFav('M:${g.id}') || isFav(g.homeId) || isFav(g.awayId);

  Future<void> toggle(String key, {dynamic team}) async {
    if (follows.contains(key)) {
      follows.remove(key);
    } else {
      follows.add(key);
      if (team != null) {
        teams[key] = {'n': '${team['displayName'] ?? team['shortDisplayName'] ?? ''}', 'logo': '${team['logo'] ?? (team['logos'] is List && (team['logos'] as List).isNotEmpty ? team['logos'][0]['href'] : '')}'};
        _save('teams', jsonEncode(teams));
      }
    }
    notifyListeners();
    try {
      await _p?.setStringList('favs', follows.toList());
    } catch (_) {}
  }

  Future<void> _save(String k, String v) async {
    try {
      await _p?.setString(k, v);
    } catch (_) {}
  }

  Future<void> setLang(String l) async {
    lang = l;
    notifyListeners();
    await _save('lang', l);
  }

  Future<void> setFont(double f) async {
    fontScale = f;
    notifyListeners();
    try {
      await _p?.setDouble('font', f);
    } catch (_) {}
  }

  static const alertKinds = ['kick', 'goal', 'red', 'pen', 'lineup', 'half', 'end'];

  Future<void> setNotify(bool v) async {
    notify = v;
    for (final k in alertKinds) {
      nprefs[k] = v;
    }
    notifyListeners();
    _put('nprefs', jsonEncode(nprefs));
    try {
      await _p?.setBool('notify', v);
    } catch (_) {}
    BgService.sync();
  }

  void setBgAlerts(bool v) {
    bgAlerts = v;
    notifyListeners();
    _put('bgAlerts', v);
    BgService.sync();
  }

  Future<void> _put(String k, dynamic v) async {
    try {
      if (v == null) {
        await _p?.remove(k);
      } else if (v is bool) {
        await _p?.setBool(k, v);
      } else if (v is int) {
        await _p?.setInt(k, v);
      } else if (v is List<String>) {
        await _p?.setStringList(k, v);
      } else {
        await _p?.setString(k, '$v');
      }
    } catch (_) {}
  }

  void setTz(int? v) {
    tz = v;
    _put('tz', v ?? -9999);
    setDay(day);
  }

  void setNPref(String k, bool v) {
    nprefs[k] = v;
    if (k != 'inapp') {
      notify = alertKinds.any((x) => nprefs[x] != false);
      _put('notify', notify);
    }
    notifyListeners();
    _put('nprefs', jsonEncode(nprefs));
    BgService.sync();
  }

  void setLight(bool v) {
    light = v;
    notifyListeners();
    _put('light', v);
  }

  void setFontName(String v) {
    font = v;
    notifyListeners();
    _put('font', v);
  }

  void setSounds(bool v) {
    sounds = v;
    notifyListeners();
    _put('sounds', v);
  }

  void setTranslate(bool v) {
    translate = v;
    notifyListeners();
    _put('translate', v);
  }

  void toggleCollapsed(String id) {
    final c = {...collapsedL};
    c.contains(id) ? c.remove(id) : c.add(id);
    collapsedL = c;
    notifyListeners();
    _put('collapsedL', c.toList());
  }

  void setMatchAlerts(String id, List<String>? kinds) {
    if (kinds == null || kinds.isEmpty) {
      matchAlerts.remove(id);
    } else {
      matchAlerts[id] = kinds;
    }
    notifyListeners();
    _put('matchAlerts', jsonEncode(matchAlerts));
    BgService.sync();
  }

  void setBg(String v) {
    bgChoice = v;
    notifyListeners();
    _put('bg', v);
  }

  void setMyLeagues(bool v) {
    myLeagues = v;
    notifyListeners();
    _put('myLeagues', v);
  }

  void setStartTab(int v) {
    startTab = v;
    notifyListeners();
    _put('startTab', v);
  }

  void goTab(int v) {
    requestedTab = v;
    notifyListeners();
  }

  void toggleNewsLeague(String id) {
    final l = [...newsLeagues];
    l.contains(id) ? l.remove(id) : l.add(id);
    newsLeagues = l;
    notifyListeners();
    _put('newsLeagues', l);
  }

  void toggleNewsSrc(String id) {
    final n = {...newsOff};
    n.contains(id) ? n.remove(id) : n.add(id);
    newsOff = n;
    notifyListeners();
    _put('newsOff', n.toList());
  }

  void setOdds(bool v) {
    showOdds = v;
    notifyListeners();
    _put('odds', v);
  }

  void setUserName(String v) {
    userName = v;
    notifyListeners();
    _put('userName', v);
  }

  void setAvatar(Uint8List? b) {
    avatar = b;
    notifyListeners();
    _put('avatar', b == null ? null : base64Encode(b));
  }

  Future<void> toggleHidden(String id) async {
    hidden.contains(id) ? hidden.remove(id) : hidden.add(id);
    notifyListeners();
    try {
      await _p?.setStringList('hidden', hidden.toList());
    } catch (_) {}
  }

  // ----- إشعارات أحداث المباريات اللي تتابعها -----
  bool _wants(Game g, String kind) {
    final ma = matchAlerts[g.id];
    if (ma != null) return ma.contains(kind);
    return alertGame(g) && nprefs[kind] != false;
  }

  void _send(String title, String body, [String kind = '']) {
    // إذا خدمة الخلفية شغالة هي اللي ترسل إشعار الموبايل، حتى ما يتكرر
    if (!BgService.running) Notifier.show(title, body, kind: kind);
    if (nprefs['inapp'] != false) {
      messengerKey.currentState?.showSnackBar(SnackBar(
        backgroundColor: headerBg,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 5),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: txt, fontWeight: FontWeight.w600)),
          Text(body, style: TextStyle(color: gray, fontSize: 12)),
        ]),
      ));
    }
  }

  // [النوع, العنوان, النص]
  Future<List<List<String>>> lineupAlerts() async {
    final out = <List<String>>[];
    final now = DateTime.now().toUtc();
    for (final g in todayGames) {
      if (!g.isPre || lineupDone.contains(g.id) || !_wants(g, 'lineup')) continue;
      final ko = (DateTime.tryParse('${g.e['date']}') ?? now).toUtc();
      final mins = ko.difference(now).inMinutes;
      if (mins > 100 || mins < -10) continue;
      try {
        final sm = await getJson('$api${g.leagueId}/summary?event=${g.id}');
        final rs = (sm['rosters'] as List?) ?? [];
        final starters = rs.fold<int>(0, (a, r) => a + ((r['roster'] as List?) ?? []).where((p) => p['starter'] == true).length);
        if (starters >= 20) {
          lineupDone.add(g.id);
          out.add(['lineup', t('نزلت التشكيلة الرسمية 📋', 'Line-ups are out 📋'), '${g.homeName} - ${g.awayName}']);
        }
      } catch (_) {}
    }
    return out;
  }

  List<List<String>> eventAlerts() {
    final out = <List<String>>[];
    for (final g in todayGames) {
      if (!alertGame(g) && !matchAlerts.containsKey(g.id)) continue;
      final det = (g.c['details'] as List?) ?? [];
      final reds = det.where((d) => d is Map && d['redCard'] == true).length;
      final pens = det.where((d) => d is Map && (d['penaltyKick'] == true || '${d['type']?['text'] ?? ''}'.toLowerCase().contains('penalty'))).length;
      final now = '${g.state}|${g.statusName}|${g.hsS}|${g.asS}|$reds|$pens';
      final old = _snap[g.id];
      _snap[g.id] = now;
      if (old == null || old == now) continue;
      final p = old.split('|');
      final oState = p[0], oName = p[1];
      final oh = int.tryParse(p[2]) ?? 0, oa = int.tryParse(p[3]) ?? 0;
      final oReds = p.length > 4 ? int.tryParse(p[4]) ?? 0 : 0;
      final oPens = p.length > 5 ? int.tryParse(p[5]) ?? 0 : 0;
      final title = '${g.homeName} ${g.hsS} - ${g.asS} ${g.awayName}';
      void add(String kind, String a, String b) {
        if (_wants(g, kind)) out.add([kind, a, b]);
      }

      if (pens > oPens) add('pen', t('ركلة جزاء! 🎯', 'Penalty! 🎯'), '$title  (${g.minute})');
      if (oState == 'pre' && g.state == 'in') add('kick', t('بدأت المباراة ⚽', 'Kick-off ⚽'), '${g.homeName} - ${g.awayName}');
      if ((g.hs ?? 0) > oh) add('goal', t('هدف لـ ${g.homeName}! ⚽', 'Goal for ${g.homeName}! ⚽'), '$title  (${g.minute})');
      if ((g.as_ ?? 0) > oa) add('goal', t('هدف لـ ${g.awayName}! ⚽', 'Goal for ${g.awayName}! ⚽'), '$title  (${g.minute})');
      if ((g.hs ?? 0) < oh || (g.as_ ?? 0) < oa) add('goal', t('إلغاء هدف', 'Goal cancelled'), title);
      if (reds > oReds) add('red', t('بطاقة حمراء 🟥', 'Red card 🟥'), '$title  (${g.minute})');
      if (oName != 'STATUS_HALFTIME' && g.isHalf) add('half', t('نهاية الشوط الأول', 'Half-time'), title);
      if (oName == 'STATUS_HALFTIME' && g.state == 'in' && !g.isHalf) add('half', t('بداية الشوط الثاني', 'Second half'), title);
      if (oState == 'in' && g.state == 'post') add('end', t('انتهت المباراة', 'Full-time'), title);
    }
    return out;
  }

  void _checkEvents() {
    if (day != 0) return;
    if (_tick % 4 == 0) {
      lineupAlerts().then((l) {
        for (final a in l) {
          _send(a[1], a[2], a[0]);
        }
      });
    }
    for (final a in eventAlerts()) {
      _send(a[1], a[2], a[0]);
    }
  }

  bool get wantsAnyAlerts => matchAlerts.isNotEmpty || (alertKinds.any((k) => nprefs[k] != false) && follows.any((k) => !k.startsWith('L:')));
}

// =====================================================================
// خدمة الخلفية: تتابع المباريات وترسل الإشعارات حتى والتطبيق مسدود
// =====================================================================
class BgService {
  static bool running = false;

  static Future<void> sync() async {
    try {
      final svc = FlutterBackgroundService();
      if (!store.bgAlerts || !store.wantsAnyAlerts) {
        if (await svc.isRunning()) svc.invoke('stop');
        running = false;
        return;
      }
      await svc.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: bgMain,
          autoStart: true,
          autoStartOnBoot: true,
          isForegroundMode: true,
          notificationChannelId: 'hadaf_bg',
          initialNotificationTitle: 'هدف',
          initialNotificationContent: t('يتابع مبارياتك حتى توصلك التنبيهات', 'Watching your matches for alerts'),
          foregroundServiceNotificationId: 7788,
        ),
        iosConfiguration: IosConfiguration(autoStart: false, onForeground: bgMain),
      );
      if (!await svc.isRunning()) await svc.startService();
      running = true;
    } catch (_) {
      running = false;
    }
  }
}

@pragma('vm:entry-point')
void bgMain(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  var alive = true;
  service.on('stop').listen((_) {
    alive = false;
    service.stopSelf();
  });
  await Notifier.init(ask: false);
  final watch = <String>{}; // البطولات اللي بيها مباريات تهمني اليوم
  var tick = 0;
  var lastDay = '';
  while (alive) {
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      store.readPrefs(p);
      final today = ymd(store.dayDate(0));
      if (today != lastDay) {
        watch.clear();
        store.lineupDone.clear();
        lastDay = today;
      }
      // كل 10 دقايق نعيد بناء قائمة البطولات المهمة
      if (tick % 20 == 0) {
        final all = await store._fetchDay(0);
        watch
          ..clear()
          ..addAll(all.where((l) => l.matches.any((g) => store.alertGame(g) || store.matchAlerts.containsKey(g.id))).map((l) => l.id));
        store.days[0].leagues = all.where((l) => watch.contains(l.id)).toList();
      } else if (watch.isNotEmpty) {
        final ls = await Future.wait(watch.map((id) async {
          try {
            final j = await getJson('$api$id/scoreboard?dates=$today');
            return League(id, null, ((j['events'] as List?) ?? []).map((e) => Game(e, id)).toList());
          } catch (_) {
            return null;
          }
        }));
        final ok = ls.whereType<League>().toList();
        if (ok.isNotEmpty) store.days[0].leagues = ok;
      }
      final alerts = store.eventAlerts();
      if (tick % 4 == 0) alerts.addAll(await store.lineupAlerts());
      for (final a in alerts) {
        await Notifier.show(a[1], a[2], kind: a[0]);
      }
    } catch (_) {}
    tick++;
    await Future.delayed(Duration(seconds: 30));
  }
}

final store = Store();

// =====================================================================
// عناصر مشتركة
// =====================================================================
class FlagStrip extends StatelessWidget {
  FlagStrip({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 4,
        child: Row(children: [
          Expanded(child: ColoredBox(color: flagRed)),
          Expanded(child: ColoredBox(color: Colors.white)),
          Expanded(child: ColoredBox(color: flagGreen)),
        ]),
      );
}

Widget logo(String? url, double size, {String fallback = '', Color? fbColor}) {
  final fb = Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: fbColor ?? chip2, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(fallback, style: TextStyle(fontSize: size * .4, fontWeight: FontWeight.w500)),
  );
  if (url == null || url.isEmpty || url == 'null') return fb;
  return Image.network(url, width: size, height: size, fit: BoxFit.contain, errorBuilder: (_, __, ___) => fb);
}

Widget teamLogo(dynamic t, double size) {
  final n = teamName(t);
  return logo('${t['team']?['logo'] ?? ''}', size, fallback: n.isEmpty ? '' : n.substring(0, 1));
}

// شعار هدف بدون خلفية (أبيض للداكن، غامق للفاتح)
Widget appLogo(double size) => Image.asset(store.light ? 'logo_t_dark.png' : 'logo_t.png', width: size, height: size, fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => Icon(Icons.sports_soccer, size: size * .7, color: greenL));

// شعارات البطولات: نسخة للخلفية الغامقة إذا موجودة
final Map<String, String> darkLogos = {};

Widget leagueBadge(String? url, double size, {double radius = 8}) => SizedBox(
      width: size,
      height: size,
      child: logo(store.light ? url : (darkLogos[url] ?? url), size),
    );

Widget leagueBadgeOld(String? url, double size, {double radius = 8}) => Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)),
      child: logo(url, size * .72),
    );

// النتيجة: رقم صاحب الأرض دائماً بجهة صاحب الأرض (يمين بالعربي، يسار بالإنجليزي)
class ScoreText extends StatelessWidget {
  final String home, away;
  final TextStyle style;
  ScoreText(this.home, this.away, {super.key, required this.style});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(home, style: style), Text(' - ', style: style), Text(away, style: style)],
      );
}

Widget emptyMsg(String t) =>
    Padding(padding: EdgeInsets.all(36), child: Text(t, textAlign: TextAlign.center, style: TextStyle(color: mute, height: 1.7)));

Widget boxCard({required Widget child, EdgeInsets? margin, EdgeInsets? padding, Color? color, bool bordered = false}) => Container(
      margin: margin ?? EdgeInsets.fromLTRB(8, 0, 8, 10),
      padding: padding,
      decoration: BoxDecoration(color: color ?? card, borderRadius: BorderRadius.circular(16), border: bordered ? Border.all(color: border) : null),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

Widget liveDot({double s = 7}) => Container(width: s, height: s, decoration: BoxDecoration(color: live, shape: BoxShape.circle));

Widget sectionTitle(String t, {String? side, Widget? trailing}) => Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        Text(t, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        Spacer(),
        if (side != null) Text(side, style: TextStyle(fontSize: 12, color: mute)),
        if (trailing != null) trailing,
      ]),
    );

Widget underlineTab(String label, bool on, VoidCallback onTap, {double inset = 0}) => Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Stack(alignment: Alignment.center, children: [
            FittedBox(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: on ? FontWeight.w500 : FontWeight.w400, color: on ? txt : mute))),
            if (on) Positioned(bottom: 0, left: inset, right: inset, child: SizedBox(height: 3, child: ColoredBox(color: greenL))),
          ]),
        ),
      ),
    );

Widget pillButton(String label, {required bool selected, VoidCallback? onTap}) => Padding(
      padding: EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: selected ? green : chip,
        shape: StadiumBorder(),
        child: InkWell(
          customBorder: StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 34,
            padding: EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(label, style: TextStyle(fontSize: 13, color: selected ? Colors.white : gray)),
          ),
        ),
      ),
    );

Color ratingColor(double r) => r >= 7.5 ? green : r >= 6.5 ? Color(0xFFA16207) : lossRed;

Widget formChip(String r) {
  final l = r == 'W' ? t('ف', 'W') : r == 'L' ? t('خ', 'L') : r == 'D' ? t('ت', 'D') : '-';
  final c = r == 'W' ? green : r == 'L' ? lossRed : faint;
  return Container(
    width: 20,
    height: 20,
    margin: EdgeInsets.symmetric(horizontal: 1.5),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    child: Text(l, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white)),
  );
}

// =====================================================================
// الهيكل + الشريط السفلي + القائمة الجانبية
// =====================================================================
final shellKey = GlobalKey<ScaffoldState>();

class Shell extends StatefulWidget {
  Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int? _tab;
  int get tab => _tab ?? store.startTab;

  @override
  void initState() {
    super.initState();
    store.addListener(_r);
  }

  void _r() {
    if (!mounted) return;
    setState(() {
      if (store.requestedTab != null) {
        _tab = store.requestedTab;
        store.requestedTab = null;
      }
    });
  }

  @override
  void dispose() {
    store.removeListener(_r);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // بدون const حتى تتحدث الصفحات وية البيانات
    // ignore: prefer_const_constructors
    final pages = <Widget>[NewsScreen(), LeaguesScreen(), MatchesScreen(), FollowingScreen(), StatsScreen()];
    final items = [
      [Icons.article_outlined, t('الأخبار', 'News')],
      [Icons.emoji_events_outlined, t('البطولات', 'Leagues')],
      [Icons.sports_soccer, t('المباريات', 'Matches')],
      [Icons.favorite_border, t('متابعاتي', 'Following')],
      [Icons.bar_chart_rounded, t('الإحصائيات', 'Stats')],
    ];
    return Scaffold(
      key: shellKey,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          FlagStrip(),
          if (tab != 2)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: SizedBox(
                height: 48,
                child: Row(children: [
                  InkWell(onTap: () => openSettings(context), customBorder: CircleBorder(), child: avatarCircle(34)),
                  SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: appLogo(40),
                  ),
                  Spacer(),
                ]),
              ),
            ),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ]),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: navBg, border: Border(top: BorderSide(color: navLine))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _tab = i),
                    child: i == 2
                        ? Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Transform.translate(
                              offset: Offset(0, -8),
                              child: Stack(clipBehavior: Clip.none, children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(color: green, shape: BoxShape.circle, border: Border.all(color: bg, width: 4)),
                                  child: Icon(Icons.sports_soccer, color: Colors.white, size: 26),
                                ),
                                if (store.liveCount > 0)
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(width: 10, height: 10, decoration: BoxDecoration(color: live, shape: BoxShape.circle, border: Border.all(color: green, width: 2))),
                                  ),
                              ]),
                            ),
                            Transform.translate(
                              offset: Offset(0, -6),
                              child: Text(items[i][1] as String, style: TextStyle(fontSize: 11, fontWeight: tab == i ? FontWeight.w500 : FontWeight.w400, color: tab == i ? greenL : mute)),
                            ),
                          ])
                        : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(items[i][0] as IconData, size: 22, color: tab == i ? greenL : mute),
                            SizedBox(height: 3),
                            Text(items[i][1] as String, style: TextStyle(fontSize: 11, fontWeight: tab == i ? FontWeight.w500 : FontWeight.w400, color: tab == i ? greenL : mute)),
                          ]),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

// صفحة الإعدادات (تنفتح من صورة الحساب)
void openSettings(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage()));

const repoUrl = 'https://github.com/imofuk-crypto/live-scores';

Widget avatarCircle(double size) => Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(shape: BoxShape.circle, color: chip2, border: Border.all(color: greenL, width: 2)),
      child: store.avatar != null
          ? Image.memory(store.avatar!, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => Icon(Icons.person_outline, size: size * .62, color: gray))
          : Icon(Icons.person_outline, size: size * .62, color: gray),
    );

// الخطوط المتاحة للمستخدم: [المفتاح/اسم الخط, الوصف]
const appFonts = <List<String>>[
  ['najaf', 'Najaf Sans', 'خط هدف الخاص'],
  ['noto', 'Noto Sans Arabic', 'هادئ ومريح، مثل خط أندرويد'],
  ['Cairo', 'Cairo', 'عصري وواضح'],
  ['Tajawal', 'Tajawal', 'نحيف وأنيق'],
  ['Almarai', 'Almarai', 'مرتب وسهل القراءة'],
  ['IBM Plex Sans Arabic', 'IBM Plex Sans Arabic', 'رسمي ومتوازن'],
  ['Readex Pro', 'Readex Pro', 'هندسي ودائري'],
  ['Rubik', 'Rubik', 'ناعم ومدوّر'],
  ['Changa', 'Changa', 'رياضي وعريض'],
];

String fontLabelOf(String k) {
  for (final f in appFonts) {
    if (f[0] == k) return f[1];
  }
  return k;
}

TextStyle fontPreview(String k, double size) {
  if (k == 'najaf') return TextStyle(fontFamily: 'Najaf Sans', fontSize: size);
  try {
    return GoogleFonts.getFont(k == 'noto' ? 'Noto Sans Arabic' : k, fontSize: size);
  } catch (_) {
    return TextStyle(fontSize: size);
  }
}

class FontPickerPage extends StatefulWidget {
  FontPickerPage({super.key});
  @override
  State<FontPickerPage> createState() => _FontPickerPageState();
}

class _FontPickerPageState extends StoreState<FontPickerPage> {
  @override
  Widget build(BuildContext context) {
    final s = store;
    final sizes = [[0.9, t('صغير', 'Small')], [1.0, t('متوسط', 'Medium')], [1.15, t('كبير', 'Large')], [1.3, t('كبير جداً', 'Extra large')]];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('الخط', 'Font')),
          Expanded(
            child: ListView(padding: EdgeInsets.only(bottom: 20), children: [
              settingsLabel(t('حجم الخط', 'Font size')),
              Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Row(children: [
                  for (final z in sizes)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => s.setFont(z[0] as double),
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 3),
                          padding: EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(color: s.fontScale == z[0] ? green : card, borderRadius: BorderRadius.circular(12)),
                          child: Column(children: [
                            Text('أ', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 14 * (z[0] as double), color: s.fontScale == z[0] ? Colors.white : txt)),
                            Text(z[1] as String, textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 11, color: s.fontScale == z[0] ? Colors.white : mute)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
              settingsLabel(t('نوع الخط', 'Font')),
              for (final f in appFonts)
                GestureDetector(
                  onTap: () => s.setFontName(f[0]),
                  child: Container(
                    margin: EdgeInsets.fromLTRB(12, 0, 12, 10),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: s.font == f[0] ? greenL : Colors.transparent, width: 2),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text(f[1], style: fontPreview(f[0], 15).copyWith(fontWeight: FontWeight.w600, color: txt)),
                            SizedBox(width: 8),
                            Flexible(child: Text(f[2], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: mute))),
                          ]),
                          SizedBox(height: 6),
                          Text('ريال مدريد 2 - 1 برشلونة · 21:45', style: fontPreview(f[0], 17).copyWith(color: txt)),
                          Text('Real Madrid 2 - 1 Barcelona', style: fontPreview(f[0], 13).copyWith(color: gray)),
                        ]),
                      ),
                      Icon(s.font == f[0] ? Icons.check_circle : Icons.circle_outlined, color: s.font == f[0] ? greenL : faint),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// صفحة فيها ستور مع تحديث تلقائي
abstract class StoreState<T extends StatefulWidget> extends State<T> {
  @override
  void initState() {
    super.initState();
    store.addListener(_sr);
  }

  void _sr() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_sr);
    super.dispose();
  }
}

Widget pageTop(BuildContext context, String title) => Column(children: [
      FlagStrip(),
      Padding(
        padding: EdgeInsets.all(8),
        child: Row(children: [
          IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
          Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
        ]),
      ),
    ]);

Widget settingsGroup(List<Widget> kids) => Container(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 14),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: kids),
    );

Widget settingsLabel(String x) => Padding(padding: EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(x, style: TextStyle(fontSize: 13, color: mute)));

Widget settingsItem(IconData i, String label, String value, VoidCallback onTap, {bool last = false}) => InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: divider))),
        child: Row(children: [
          Icon(i, size: 22, color: greenL),
          SizedBox(width: 14),
          Expanded(child: Text(label, style: TextStyle(fontSize: 15))),
          Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: mute))),
          SizedBox(width: 6),
          Icon(isEn ? Icons.chevron_right : Icons.chevron_left, size: 18, color: faint),
        ]),
      ),
    );

Widget settingsSwitch(IconData i, String label, bool value, ValueChanged<bool> onChanged, {String? sub, bool last = false}) => Container(
      constraints: BoxConstraints(minHeight: 52),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: divider))),
      child: Row(children: [
        Icon(i, size: 22, color: greenL),
        SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontSize: 15)),
            if (sub != null) Text(sub, style: TextStyle(fontSize: 11, color: mute)),
          ]),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          thumbColor: WidgetStatePropertyAll(Colors.white),
          trackColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? green : Color(0xFF3A4440)),
          trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ]),
    );

void pickOption<T>(BuildContext context, String title, List<List<dynamic>> opts, T current, void Function(T) onPick) {
  showModalBottomSheet(
    context: context,
    backgroundColor: card,
    isScrollControlled: true,
    builder: (ctx) => Directionality(
      textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .8),
          child: ListView(shrinkWrap: true, children: [
            Padding(padding: EdgeInsets.all(16), child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
            for (final o in opts)
              ListTile(
                title: Text(o[1] as String),
                trailing: o[0] == current ? Icon(Icons.check, color: greenL) : null,
                onTap: () {
                  onPick(o[0] as T);
                  Navigator.pop(ctx);
                },
              ),
          ]),
        ),
      ),
    ),
  );
}

void toast(String m) => messengerKey.currentState?.showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

class SettingsPage extends StatefulWidget {
  SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends StoreState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final s = store;
    final fontLabel = s.fontScale < 1 ? t('صغير', 'Small') : s.fontScale > 1 ? t('كبير', 'Large') : t('متوسط', 'Medium');
    final tabNames = [t('الأخبار', 'News'), t('البطولات', 'Leagues'), t('المباريات', 'Matches'), t('متابعاتي', 'Following'), t('الإحصائيات', 'Stats')];
    String bgName() {
      for (final b in bgOptions) {
        if (b[0] == s.bgChoice) return isEn ? b[2] as String : b[1] as String;
      }
      return '';
    }

    void open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('الإعدادات', 'Settings')),
          Expanded(
            child: ListView(padding: EdgeInsets.only(bottom: 16), children: [
              // بطاقة المستخدم
              InkWell(
                onTap: () => open(AccountPage()),
                child: Container(
                  margin: EdgeInsets.fromLTRB(12, 4, 12, 14),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    avatarCircle(64),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.userName.isEmpty ? t('زائر', 'Guest') : s.userName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        SizedBox(height: 2),
                        Text(t('اضغط لتعديل الاسم والصورة', 'Tap to edit name and photo'), style: TextStyle(fontSize: 12, color: mute)),
                      ]),
                    ),
                    Icon(isEn ? Icons.chevron_right : Icons.chevron_left, color: faint),
                  ]),
                ),
              ),
              settingsLabel(t('الإعدادات', 'Settings')),
              settingsGroup([
                settingsItem(Icons.notifications_none, t('الإشعارات', 'Notifications'), s.notify ? t('مفعّلة', 'On') : t('متوقفة', 'Off'), () => open(NotifySettingsPage())),
                settingsSwitch(Icons.campaign_outlined, t('تنبيهات داخل التطبيق', 'In-app alerts'), s.nprefs['inapp'] != false, (v) => s.setNPref('inapp', v),
                    sub: t('شريط يطلع فوق الشاشة وقت الهدف', 'A banner when a goal is scored')),
                settingsItem(Icons.language, t('اللغة', 'Language'), s.lang == 'en' ? 'English' : 'العربية',
                    () => pickOption<String>(context, t('اللغة', 'Language'), [['ar', 'العربية'], ['en', 'English']], s.lang, s.setLang)),
                settingsItem(Icons.contrast, t('المظهر', 'Theme'), s.light ? t('فاتح', 'Light') : t('داكن', 'Dark'),
                    () => pickOption<bool>(context, t('المظهر', 'Theme'), [[false, t('داكن (الافتراضي)', 'Dark (default)')], [true, t('فاتح', 'Light')]], s.light, s.setLight)),
                if (!s.light)
                settingsItem(Icons.palette_outlined, t('تغيير لون الخلفية', 'Background colour'), bgName(),
                    () => pickOption<String>(context, t('لون الخلفية', 'Background'), [for (final b in bgOptions) [b[0], isEn ? b[2] : b[1]]], s.bgChoice, s.setBg)),
                settingsItem(Icons.font_download_outlined, t('نوع الخط', 'Font'), fontLabelOf(s.font), () => open(FontPickerPage())),
                settingsItem(Icons.text_fields, t('حجم الخط', 'Font size'), fontLabel,
                    () => pickOption<double>(context, t('حجم الخط', 'Font size'), [[0.9, t('صغير', 'Small')], [1.0, t('متوسط', 'Medium')], [1.15, t('كبير', 'Large')]], s.fontScale, s.setFont)),
                settingsItem(Icons.star_outline_rounded, t('نتائجي', 'My scores'), s.myLeagues ? t('فرقي + بطولاتي', 'Teams + leagues') : t('فرقي فقط', 'Teams only'),
                    () => pickOption<bool>(context, t('شنو يطلع بتبويب نتائجي؟', 'What shows in My scores?'),
                        [[false, t('الفرق اللي أتابعها والمباريات المنجّمة فقط', 'Followed teams and starred matches only')], [true, t('وكذلك كل مباريات بطولاتي المفضلة', 'Also all matches of my favourite leagues')]], s.myLeagues, s.setMyLeagues)),
                settingsItem(Icons.block, t('إزالة الإعلانات', 'Remove ads'), t('بدون إعلانات', 'No ads'), () => toast(t('هدف ما بيه إعلانات أصلاً 👍', 'Hadaf has no ads 👍'))),
                settingsItem(Icons.person_outline, t('الحساب', 'Account'), s.userName.isEmpty ? t('زائر', 'Guest') : s.userName, () => open(AccountPage())),
                settingsItem(Icons.home_outlined, t('اختيار الشاشة الرئيسية', 'Start screen'), tabNames[s.startTab],
                    () => pickOption<int>(context, t('أول شاشة تفتح', 'Start screen'), [for (var i = 0; i < tabNames.length; i++) [i, tabNames[i]]], s.startTab, s.setStartTab)),
                settingsItem(Icons.emoji_events_outlined, t('كل البطولات', 'All leagues'), s.hidden.isEmpty ? t('الكل ظاهر', 'All shown') : '${leagues.length - s.hidden.length}/${leagues.length}',
                    () => open(LeaguesFilterPage())),
                settingsItem(Icons.article_outlined, t('كل الأخبار', 'All news'), '', () {
                  s.goTab(0);
                  Navigator.popUntil(context, (r) => r.isFirst);
                }),
                settingsSwitch(Icons.percent, t('الاحتمالات', 'Odds'), s.showOdds, s.setOdds, sub: t('نسب الفوز بصفحة المباراة إذا متوفرة', 'Win odds on the match page when available')),
                settingsItem(Icons.schedule, t('إعدادات المنطقة الزمنية', 'Time zone'), zoneLabel(s.tz),
                    () => pickOption<int?>(context, t('المنطقة الزمنية', 'Time zone'), [for (final z in zones) [z[0], isEn ? z[2] : z[1]]], s.tz, s.setTz)),
                settingsSwitch(Icons.translate, t('ترجمة الأخبار للعربي', 'Translate news to Arabic'), s.translate, s.setTranslate,
                    sub: t('الأخبار الإنجليزية تنترجم تلقائياً', 'English news is translated automatically')),
                settingsItem(Icons.newspaper, t('إعدادات الأخبار', 'News settings'), '${s.newsLeagues.length} ${t('بطولات', 'leagues')}', () => open(NewsSettingsPage()), last: true),
              ]),
              settingsLabel(t('حول التطبيق', 'About')),
              settingsGroup([
                settingsItem(Icons.share_outlined, t('مشاركة التطبيق', 'Share app'), '', () {
                  Clipboard.setData(ClipboardData(text: '$repoUrl/actions'));
                  toast(t('انتسخ رابط التطبيق، الصقه لأي شخص 👌', 'App link copied 👌'));
                }),
                settingsItem(Icons.privacy_tip_outlined, t('سياسة الخصوصية', 'Privacy policy'), '', () => open(TextPage(title: t('سياسة الخصوصية', 'Privacy policy'), body: privacyText()))),
                settingsItem(Icons.gavel_outlined, t('الشروط والأحكام', 'Terms & conditions'), '', () => open(TextPage(title: t('الشروط والأحكام', 'Terms & conditions'), body: termsText()))),
                settingsItem(Icons.mail_outline, t('أرسل ملاحظاتك إلينا', 'Send us feedback'), '', () => open(FeedbackPage()), last: true),
              ]),
              Padding(padding: EdgeInsets.all(8), child: Text('${t('هدف · الإصدار', 'Hadaf · Version')} $appVersion', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: faint))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class NotifySettingsPage extends StatefulWidget {
  NotifySettingsPage({super.key});
  @override
  State<NotifySettingsPage> createState() => _NotifySettingsPageState();
}

class _NotifySettingsPageState extends StoreState<NotifySettingsPage> {
  @override
  Widget build(BuildContext context) {
    final s = store;
    final on = s.notify;
    Widget sw(IconData i, String k, String l, {bool last = false}) => settingsSwitch(i, l, s.nprefs[k] != false, (v) => s.setNPref(k, v), last: last);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('الإشعارات', 'Notifications')),
          Expanded(
            child: ListView(children: [
              settingsGroup([
                settingsSwitch(Icons.notifications_active_outlined, t('كل الإشعارات', 'All notifications'), on, s.setNotify,
                    sub: t('تشغيل أو إطفاء الكل مرة وحدة. وتكدر تشغّل كل نوع لوحده تحت', 'Turn all on or off; you can still pick each type below')),
                settingsSwitch(Icons.phonelink_ring_outlined, t('التنبيهات والتطبيق مسدود', 'Alerts when the app is closed'), s.bgAlerts, s.setBgAlerts,
                    sub: t('يطلع إشعار ثابت صغير "هدف يتابع مبارياتك" حتى توصلك التنبيهات', 'Shows a small ongoing notification so alerts keep coming'), last: true),
              ]),
              settingsLabel(t('شنو يوصلك', 'Alert me about')),
              settingsGroup([
                sw(Icons.play_circle_outline, 'kick', t('بداية المباراة', 'Kick-off')),
                sw(Icons.sports_soccer, 'goal', t('الأهداف وإلغاؤها', 'Goals (and cancelled goals)')),
                sw(Icons.style_outlined, 'red', t('البطاقات الحمراء', 'Red cards')),
                sw(Icons.adjust, 'pen', t('ركلات الجزاء', 'Penalties')),
                sw(Icons.groups_outlined, 'lineup', t('نزول التشكيلة الرسمية', 'Official line-ups')),
                sw(Icons.timelapse, 'half', t('الاستراحة وبداية الشوط الثاني', 'Half-time and 2nd half')),
                sw(Icons.flag_outlined, 'end', t('نهاية المباراة', 'Full-time'), last: true),
              ]),
              settingsLabel(t('الأصوات', 'Sounds')),
              settingsGroup([
                settingsSwitch(Icons.music_note_outlined, t('أصوات خاصة لكل تنبيه', 'Custom sound per alert'), s.sounds, s.setSounds,
                    sub: t('هدف، صافرة، بطاقة حمراء، ركلة جزاء، تشكيلة', 'Goal, whistle, red card, penalty, line-up')),
                for (final e in [
                  ['goal', t('صوت الهدف', 'Goal sound'), '⚽'],
                  ['kick', t('صافرة البداية والاستراحة', 'Kick-off whistle'), '📣'],
                  ['end', t('صافرة النهاية', 'Full-time whistle'), '🏁'],
                  ['red', t('صوت البطاقة الحمراء', 'Red card sound'), '🟥'],
                  ['pen', t('صوت ركلة الجزاء', 'Penalty sound'), '🎯'],
                  ['lineup', t('صوت التشكيلة', 'Line-up sound'), '📋'],
                ])
                  settingsItem(Icons.play_circle_outline, '${e[2]}  ${e[1]}', t('تجربة', 'Test'), () {
                    if (!s.notify) {
                      toast(t('فعّل الإشعارات أول', 'Turn on notifications first'));
                      return;
                    }
                    Notifier.show(t('تجربة: ${e[1]}', 'Test: ${e[1]}'), t('هيج راح يوصلك التنبيه', 'This is how the alert will sound'), kind: e[0]);
                  }, last: e[0] == 'lineup'),
              ]),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Text(
                  t('حتى توصلك التنبيهات والتطبيق مسدود، خلي "التنبيهات والتطبيق مسدود" شغال. وإذا موبايلك يسكّر التطبيقات لتوفير البطارية، روح لإعدادات الموبايل ← التطبيقات ← هدف ← البطارية واختار "بدون قيود".',
                      'To get alerts when the app is closed keep "Alerts when the app is closed" on. If your phone kills apps to save battery, set Hadaf to "Unrestricted" in battery settings.'),
                  style: TextStyle(fontSize: 12, color: mute, height: 1.6),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class NewsSettingsPage extends StatefulWidget {
  NewsSettingsPage({super.key});
  @override
  State<NewsSettingsPage> createState() => _NewsSettingsPageState();
}

class _NewsSettingsPageState extends StoreState<NewsSettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('إعدادات الأخبار', 'News settings')),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: Text(t('اختار البطولات اللي تريد أخبارها', 'Pick the leagues you want news from'), style: TextStyle(fontSize: 12, color: mute)),
          ),
          Expanded(
            child: ListView(children: [
              settingsLabel(t('مصادر الأخبار', 'News sources')),
              settingsGroup([
                for (var i = 0; i < newsSources.length; i++)
                  settingsSwitch(Icons.public, newsSources[i][1], store.newsSrc.contains(newsSources[i][0]), (_) => store.toggleNewsSrc(newsSources[i][0]),
                      sub: newsSources[i][2] == 'ar' ? t('عربي', 'Arabic') : t('إنجليزي', 'English'), last: i == newsSources.length - 1),
              ]),
              settingsLabel(t('بطولات أخبار ESPN', 'ESPN news leagues')),
              settingsGroup([
                for (var i = 0; i < leagues.length; i++)
                  settingsSwitch(Icons.emoji_events_outlined, isEn ? leagues[i][2] : leagues[i][1], store.newsLeagues.contains(leagues[i][0]), (_) => store.toggleNewsLeague(leagues[i][0]),
                      last: i == leagues.length - 1),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class AccountPage extends StatefulWidget {
  AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends StoreState<AccountPage> {
  late final name = TextEditingController(text: store.userName);

  Future<void> pickPhoto(ImageSource src) async {
    try {
      final x = await ImagePicker().pickImage(source: src, maxWidth: 400, maxHeight: 400, imageQuality: 80);
      if (x == null) return;
      store.setAvatar(await x.readAsBytes());
    } catch (e) {
      toast(t('ما كدرت أفتح الصور', 'Could not open photos'));
    }
  }

  void photoMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      builder: (ctx) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(leading: Icon(Icons.photo_library_outlined, color: greenL), title: Text(t('اختيار من المعرض', 'Choose from gallery')), onTap: () {
              Navigator.pop(ctx);
              pickPhoto(ImageSource.gallery);
            }),
            ListTile(leading: Icon(Icons.photo_camera_outlined, color: greenL), title: Text(t('التقاط صورة', 'Take a photo')), onTap: () {
              Navigator.pop(ctx);
              pickPhoto(ImageSource.camera);
            }),
            if (store.avatar != null)
              ListTile(leading: Icon(Icons.delete_outline, color: liveT), title: Text(t('حذف الصورة', 'Remove photo')), onTap: () {
                Navigator.pop(ctx);
                store.setAvatar(null);
              }),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = store;
    final teamIds = s.follows.where((k) => !k.startsWith('L:') && !k.startsWith('M:')).toList();
    final lCount = s.follows.where((k) => k.startsWith('L:')).length;
    final mCount = s.follows.where((k) => k.startsWith('M:')).length;
    Widget stat(String n, String l) => Expanded(
          child: Column(children: [
            Text(n, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: greenL)),
            Text(l, style: TextStyle(fontSize: 11, color: mute)),
          ]),
        );
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('الحساب', 'Account')),
          Expanded(
            child: ListView(padding: EdgeInsets.only(bottom: 20), children: [
              SizedBox(height: 8),
              Center(
                child: GestureDetector(
                  onTap: photoMenu,
                  child: Stack(clipBehavior: Clip.none, children: [
                    avatarCircle(110),
                    Positioned(
                      bottom: 2,
                      left: 2,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(color: green, shape: BoxShape.circle, border: Border.all(color: s.bgColor, width: 3)),
                        child: Icon(Icons.photo_camera, size: 16, color: Colors.white),
                      ),
                    ),
                  ]),
                ),
              ),
              TextButton(onPressed: photoMenu, child: Text(t('تغيير الصورة', 'Change photo'), style: TextStyle(color: greenL))),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: TextField(
                  controller: name,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: t('اكتب اسمك', 'Your name'),
                    filled: true,
                    fillColor: card,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => s.setUserName(v.trim()),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(12, 0, 12, 14),
                padding: EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  stat('${teamIds.length}', t('فرق أتابعها', 'Teams')),
                  stat('$lCount', t('بطولات مفضلة', 'Leagues')),
                  stat('$mCount', t('مباريات منجّمة', 'Starred')),
                ]),
              ),
              if (teamIds.isNotEmpty) ...[
                settingsLabel(t('فرقي', 'My teams')),
                settingsGroup([
                  for (var i = 0; i < teamIds.length; i++)
                    ListTile(
                      leading: logo('${s.teams[teamIds[i]]?['logo'] ?? ''}', 30),
                      title: Text('${s.teams[teamIds[i]]?['n'] ?? ''}'),
                      trailing: Icon(isEn ? Icons.chevron_right : Icons.chevron_left, color: faint),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: teamIds[i], name: '${s.teams[teamIds[i]]?['n'] ?? ''}'))),
                    ),
                ]),
              ],
              Container(
                margin: EdgeInsets.fromLTRB(12, 0, 12, 0),
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(color: headerBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: greenBorder)),
                child: Text(
                  t('اسمك وصورتك ومتابعاتك محفوظة على هذا الموبايل. تسجيل الدخول ومزامنة الأجهزة راح تجي بتحديث قادم.',
                      'Your name, photo and follows are saved on this phone. Sign-in and sync will come in a future update.'),
                  style: TextStyle(fontSize: 12, color: gray, height: 1.6),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class FeedbackPage extends StatefulWidget {
  FeedbackPage({super.key});
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final c = TextEditingController();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          pageTop(context, t('أرسل ملاحظاتك إلينا', 'Send us feedback')),
          Expanded(
            child: ListView(padding: EdgeInsets.all(16), children: [
              TextField(
                controller: c,
                minLines: 6,
                maxLines: 10,
                decoration: InputDecoration(
                  hintText: t('اكتب ملاحظتك أو المشكلة اللي شفتها...', 'Write your note or the problem you found...'),
                  filled: true,
                  fillColor: card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, minimumSize: Size.fromHeight(46)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '${c.text}\n\n— ${t('هدف', 'Hadaf')} $appVersion'));
                  toast(t('انتسخت الملاحظة، الصقها بصفحة Issues بالمشروع', 'Copied — paste it in the project Issues page'));
                },
                icon: Icon(Icons.copy, size: 18),
                label: Text(t('نسخ الملاحظة', 'Copy note')),
              ),
              SizedBox(height: 16),
              Text(t('ترسل الملاحظات عن طريق صفحة المشروع على GitHub (قسم Issues):', 'Feedback goes to the project page on GitHub (Issues):'),
                  style: TextStyle(fontSize: 12, color: mute, height: 1.6)),
              SizedBox(height: 6),
              SelectableText('$repoUrl/issues', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: greenL)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class TextPage extends StatelessWidget {
  final String title, body;
  TextPage({super.key, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            pageTop(context, title),
            Expanded(
              child: ListView(padding: EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
                Text(body, style: TextStyle(fontSize: 14, height: 1.8, color: gray)),
              ]),
            ),
          ]),
        ),
      );
}

String privacyText() => t(
    '• تطبيق هدف ما يطلب منك حساب، وما يجمع أي معلومات شخصية.\n'
        '• اسمك وصورتك والفرق اللي تتابعها وإعداداتك تنحفظ على موبايلك فقط، وما تنرسل لأي مكان.\n'
        '• نتائج المباريات والأخبار والإحصائيات تجي من خدمة ESPN العامة. التطبيق يطلب منها البيانات مثل أي متصفح.\n'
        '• الإشعارات محلية، تطلع من الموبايل نفسه بدون سيرفر.\n'
        '• إذا حذفت التطبيق، تنحذف كل بياناته من الموبايل.',
    '• Hadaf does not require an account and does not collect personal information.\n'
        '• Your name, photo, followed teams and settings are stored on your phone only and are not sent anywhere.\n'
        '• Scores, news and stats come from the public ESPN service; the app requests them like a web browser would.\n'
        '• Notifications are local and generated on your phone, with no server.\n'
        '• Uninstalling the app removes all of its data from your phone.');

String termsText() => t(
    '• هدف تطبيق مجاني لعرض نتائج المباريات والأخبار، ومو تابع لأي نادي أو بطولة أو لـ ESPN.\n'
        '• نحاول تكون البيانات دقيقة ومحدّثة، بس ممكن يصير تأخير أو خطأ من المصدر.\n'
        '• التقييمات بصفحة المباراة تقديرية، محسوبة من إحصائيات اللاعب.\n'
        '• الاحتمالات (إذا متوفرة) معروضة للمعلومة فقط، ومو دعوة للمراهنة.\n'
        '• الشعارات والأسماء ملك أصحابها.',
    '• Hadaf is a free app for scores and news, not affiliated with any club, league or ESPN.\n'
        '• We try to keep data accurate and up to date, but delays or errors from the source can happen.\n'
        '• Player ratings on the match page are estimates computed from player stats.\n'
        '• Odds (when available) are shown for information only, not as an invitation to bet.\n'
        '• Logos and names belong to their owners.');

class LeaguesFilterPage extends StatefulWidget {
  LeaguesFilterPage({super.key});
  @override
  State<LeaguesFilterPage> createState() => _LeaguesFilterPageState();
}

class _LeaguesFilterPageState extends State<LeaguesFilterPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('الدوريات المعروضة', 'Shown leagues'), style: TextStyle(fontSize: 17))),
        body: ListView(children: [
          for (final l in leagues)
            SwitchListTile(
              value: !store.hidden.contains(l[0]),
              activeColor: greenL,
              title: Text(isEn ? l[2] : l[1]),
              subtitle: Text(isEn ? l[4] : l[3], style: TextStyle(color: mute, fontSize: 12)),
              onChanged: (_) async {
                await store.toggleHidden(l[0]);
                setState(() {});
              },
            ),
        ]),
      );

  @override
  void dispose() {
    Future.microtask(() => store.setDay(store.day));
    super.dispose();
  }
}

// =====================================================================
// المباريات (الرئيسية)
// =====================================================================
class MatchesScreen extends StatefulWidget {
  MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  bool liveOnly = false;
  bool searching = false;
  int tab = 1; // 0 نتائجي ، 1 جميع النتائج
  String q = '';
  final Set<String> collapsed = {};
  final sc = ScrollController();
  static const centerKey = ValueKey('today-center');
  bool showToday = false;

  @override
  void initState() {
    super.initState();
    sc.addListener(onScroll);
  }

  @override
  void dispose() {
    sc.dispose();
    super.dispose();
  }

  void onScroll() {
    if (!sc.hasClients) return;
    final p = sc.position;
    if (p.pixels <= p.minScrollExtent + 500) store.loadPrev();
    if (p.pixels >= p.maxScrollExtent - 500) store.loadNext();
    final sh = p.pixels < -250;
    if (sh != showToday) setState(() => showToday = sh);
  }

  void toTop() {
    if (sc.hasClients) sc.animateTo(0, duration: Duration(milliseconds: 350), curve: Curves.easeOut);
  }

  bool keep(Game g) {
    if (liveOnly && !g.isLive) return false;
    if (tab == 0 && !store.followedGame(g)) return false;
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return g.homeName.toLowerCase().contains(s) || g.awayName.toLowerCase().contains(s) || g.leagueName_.toLowerCase().contains(s);
  }

  Future<void> pickDate() async {
    final s = store;
    final now = nowZ();
    final p = await showDatePicker(
      context: context,
      initialDate: s.dayDate(s.day),
      firstDate: now.subtract(Duration(days: 365)),
      lastDate: now.add(Duration(days: 365)),
    );
    if (p != null) {
      s.setDay(DateTime(p.year, p.month, p.day).difference(DateTime(now.year, now.month, now.day)).inDays);
      if (sc.hasClients) sc.jumpTo(0);
    }
  }

  Widget dayBlock(DayData d) {
    final s = store;
    final groups = <League, List<Game>>{};
    for (final l in d.leagues) {
      final ms = l.matches.where(keep).toList();
      if (ms.isEmpty) continue;
      int rank(Game g) => g.isLive ? 0 : g.isPre ? 1 : 2;
      ms.sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.date.compareTo(b.date));
      groups[l] = ms;
    }
    final keys = groups.keys.toList()
      ..sort((a, b) {
        int r(League l) => (s.isFav('L:${l.id}') ? 0 : 2) + (groups[l]!.any((g) => g.isLive) ? 0 : 1);
        return r(a) - r(b);
      });
    final count = groups.values.fold<int>(0, (a, m) => a + m.length);
    return Column(children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Column(children: [
          Text.rich(
            textAlign: TextAlign.center,
            TextSpan(children: [
              TextSpan(text: s.dayLabel(d.offset), style: TextStyle(fontWeight: FontWeight.w500)),
              TextSpan(text: '  (${t('$count مباريات', '$count matches')})', style: TextStyle(color: mute)),
            ]),
            style: TextStyle(fontSize: 15),
          ),
          if (d.offset >= -1 && d.offset <= 1)
            Padding(padding: EdgeInsets.only(top: 2), child: Text(longDate(s.dayDate(d.offset)), style: TextStyle(fontSize: 11, color: mute2))),
        ]),
      ),
      if (groups.isEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: Text(
            tab == 0
                ? t('ما عندك مباريات بهذا اليوم. تابع فرق من "متابعاتي" أو نجّم مباراة.', 'Nothing for you this day. Follow teams or star a match.')
                : liveOnly
                    ? t('ماكو مباريات مباشرة.', 'No live matches.')
                    : t('ماكو مباريات بهذا اليوم.', 'No matches on this day.'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: mute),
          ),
        ),
      for (final l in keys) groupCard(l, groups[l]!, '${d.offset}:${l.id}', d.offset),
    ]);
  }

  Widget loader(bool busy, String label) => Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Center(
          child: busy
              ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: greenL))
              : Text(label, style: TextStyle(fontSize: 11, color: faint)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = store;
    return Column(children: [
      // الشريط العلوي
      Padding(
        padding: EdgeInsets.fromLTRB(16, 10, 8, 6),
        child: Row(children: [
          if (searching)
            Expanded(
              child: TextField(
                autofocus: true,
                style: TextStyle(fontSize: 15),
                decoration: InputDecoration(hintText: t('ابحث عن فريق أو بطولة', 'Search team or league'), hintStyle: TextStyle(color: mute), border: InputBorder.none),
                onChanged: (v) => setState(() => q = v.trim()),
              ),
            )
          else ...[
            InkWell(
              onTap: () => openSettings(context),
              customBorder: CircleBorder(),
              child: avatarCircle(34),
            ),
            SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: appLogo(40),
            ),
            Spacer(),
            // زر مباشر (مفتاح)
            GestureDetector(
              onTap: () => setState(() => liveOnly = !liveOnly),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                height: 32,
                padding: EdgeInsetsDirectional.fromSTEB(12, 0, 4, 0),
                decoration: BoxDecoration(color: liveOnly ? Color(0xFF3A1519) : chip2, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  Text('${t('مباشر', 'Live')}${s.liveCount > 0 ? ' ${s.liveCount}' : ''}', style: TextStyle(fontSize: 13, color: liveOnly ? liveT : gray)),
                  SizedBox(width: 8),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: liveOnly ? live : faint, shape: BoxShape.circle),
                  ),
                ]),
              ),
            ),
            IconButton(
              tooltip: t('اختيار التاريخ', 'Pick date'),
              onPressed: pickDate,
              icon: Stack(alignment: Alignment.center, children: [
                Icon(Icons.calendar_today_outlined, size: 24, color: txt),
                Padding(padding: EdgeInsets.only(top: 6), child: Text('${s.dayDate(s.day).day}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500))),
              ]),
            ),
          ],
          IconButton(
            tooltip: t('بحث', 'Search'),
            onPressed: () => setState(() {
              searching = !searching;
              if (!searching) q = '';
            }),
            icon: Icon(searching ? Icons.close : Icons.search, color: txt),
          ),
        ]),
      ),
      Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
        child: Row(children: [
          underlineTab(t('نتائجي', 'My scores'), tab == 0, () => setState(() => tab = 0)),
          underlineTab(t('جميع النتائج', 'All scores'), tab == 1, () => setState(() => tab = 1)),
        ]),
      ),
      if (s.day != 0)
        InkWell(
          onTap: () {
            s.setDay(0);
            if (sc.hasClients) sc.jumpTo(0);
          },
          child: Container(
            width: double.infinity,
            color: headerBg,
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(t('ارجع لمباريات اليوم', 'Back to today'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: greenL)),
          ),
        ),
      Expanded(
        child: s.loading && s.days[0].leagues.isEmpty
            ? Center(child: CircularProgressIndicator(color: greenL))
            : Stack(children: [
                CustomScrollView(
                  controller: sc,
                  center: centerKey,
                  physics: AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // الأيام السابقة (تطلع فوق من تصعد)
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (c, i) => i == s.past.length ? loader(s.prevBusy, t('اسحب لفوق للأيام السابقة', 'Scroll up for earlier days')) : dayBlock(s.past[i]),
                        childCount: s.past.length + 1,
                      ),
                    ),
                    SliverToBoxAdapter(key: centerKey, child: s.error != null ? emptyMsg(s.error!) : SizedBox.shrink()),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (c, i) => i == s.days.length ? loader(s.nextBusy, '') : dayBlock(s.days[i]),
                        childCount: s.days.length + 1,
                      ),
                    ),
                  ],
                ),
                if (showToday)
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Material(
                        color: green,
                        shape: StadiumBorder(),
                        elevation: 4,
                        child: InkWell(
                          customBorder: StadiumBorder(),
                          onTap: toTop,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.arrow_downward, size: 16, color: Colors.white),
                              SizedBox(width: 6),
                              Text(s.dayLabel(s.day), style: TextStyle(fontSize: 13, color: Colors.white)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
      ),
    ]);
  }

  Widget groupCard(League l, List<Game> ms, String key, int dayOffset) {
    final closed = store.collapsedL.contains(l.id) && q.isEmpty;
    final lc = ms.where((g) => g.isLive).length;
    return Container(
      margin: EdgeInsets.fromLTRB(8, 0, 8, 10),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        InkWell(
          onTap: () => store.toggleCollapsed(l.id),
          onLongPress: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l.id))),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: store.light ? Color(0xFFE4E9E6) : Color(0xFF0C100E),
              border: closed ? null : Border(bottom: BorderSide(color: divider)),
            ),
            child: Row(children: [
              leagueBadge(l.logo, 26),
              SizedBox(width: 10),
              Expanded(
                child: Builder(
                  builder: (_) => Text.rich(
                    TextSpan(children: [
                      TextSpan(text: l.name, style: TextStyle(fontWeight: FontWeight.w700, color: txt)),
                      TextSpan(text: '  ${l.area}', style: TextStyle(color: mute2, fontSize: 12, fontWeight: FontWeight.w400)),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5),
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '$lc', style: TextStyle(color: lc > 0 ? liveT : mute)),
                  TextSpan(text: '/${ms.length}', style: TextStyle(color: mute)),
                ]), style: TextStyle(fontSize: 13)),
              ),
              SizedBox(width: 4),
              Icon(closed ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up, size: 22, color: mute),
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l.id))),
                customBorder: CircleBorder(),
                child: Padding(padding: EdgeInsets.all(4), child: Icon(isEn ? Icons.chevron_right : Icons.chevron_left, size: 20, color: faint)),
              ),
            ]),
          ),
        ),
        if (!closed)
          for (var i = 0; i < ms.length; i++) BigMatchRow(g: ms[i], dayOffset: dayOffset, last: i == ms.length - 1),
      ]),
    );
  }
}

// صف المباراة الكبير (مثل التصميم)
class BigMatchRow extends StatelessWidget {
  final Game g;
  final int dayOffset;
  final bool last;
  BigMatchRow({super.key, required this.g, this.dayOffset = 0, this.last = false});

  Widget side(dynamic team) => Expanded(
        child: Column(children: [
          teamLogo(team, 34),
          SizedBox(height: 8),
          Text(teamName(team), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final fav = store.isFav('M:${g.id}');
    final mine = store.isFav(g.homeId) || store.isFav(g.awayId);
    String top;
    Color topC = mute2;
    if (g.isLive) {
      top = g.minute;
      topC = liveT;
    } else if (g.isPost) {
      top = g.statusName == 'STATUS_POSTPONED' ? t('مؤجلة', 'Postponed') : t('انتهت', 'FT');
    } else {
      top = store.dayLabel(dayOffset);
    }
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
      onLongPress: () => store.toggle('M:${g.id}'),
      child: Container(
        padding: EdgeInsets.fromLTRB(8, 18, 8, 16),
        decoration: BoxDecoration(
          color: mine || fav ? green.withValues(alpha: .10) : null,
          border: Border(
            bottom: last ? BorderSide.none : BorderSide(color: rowLine),
            right: (mine || fav) && !isEn ? BorderSide(color: greenL, width: 3) : BorderSide.none,
            left: (mine || fav) && isEn ? BorderSide(color: greenL, width: 3) : BorderSide.none,
          ),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          side(g.home),
          SizedBox(
            width: 100,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (mine) Padding(padding: EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.favorite, size: 12, color: greenL)),
                if (fav) Padding(padding: EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.star_rounded, size: 13, color: greenL)),
                Text(top, textDirection: g.isLive ? TextDirection.ltr : null, style: TextStyle(fontSize: 12, color: topC)),
              ]),
              SizedBox(height: 2),
              if (g.isPre)
                Text(hm(g.date), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, height: 1.2))
              else
                ScoreText(g.hsS, g.asS, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.2, color: g.isPost ? mute : txt)),
            ]),
          ),
          side(g.away),
        ]),
      ),
    );
  }
}

// صف صغير (للبطولة والمتابعات)
class MatchRow extends StatelessWidget {
  final Game g;
  MatchRow({super.key, required this.g});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
        child: Row(children: [
          SizedBox(
            width: 44,
            child: Text(
              g.isLive ? g.minute : g.isPost ? t('انتهت', 'FT') : '${g.date.day}/${g.date.month}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: g.isLive ? liveT : mute),
            ),
          ),
          Expanded(child: Row(children: [teamLogo(g.home, 22), SizedBox(width: 7), Expanded(child: Text(g.homeName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13)))])),
          SizedBox(
            width: 58,
            child: Center(child: g.isPre ? Text(hm(g.date), style: TextStyle(fontSize: 14, color: gray)) : ScoreText(g.hsS, g.asS, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
          ),
          Expanded(
            child: Row(children: [
              Expanded(child: Text(g.awayName, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13))),
              SizedBox(width: 7),
              teamLogo(g.away, 22),
            ]),
          ),
        ]),
      ),
    );
  }
}

// =====================================================================
// البطولات
// =====================================================================
class LeaguesScreen extends StatelessWidget {
  LeaguesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final byId = {for (final l in s.days[0].leagues) l.id: l};
    final mine = leagues.where((l) => s.isFav('L:${l[0]}')).toList();
    final rest = leagues.where((l) => !s.isFav('L:${l[0]}')).toList();
    Widget tile(List<String> l, bool lastOne) {
      final lg = byId[l[0]];
      final n = lg?.matches.length ?? 0;
      final ln = lg?.matches.where((g) => g.isLive).length ?? 0;
      final f = s.isFav('L:${l[0]}');
      return InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l[0]))),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(border: lastOne ? null : Border(bottom: BorderSide(color: divider))),
          child: Row(children: [
            leagueBadge(s.leagueLogos[l[0]], 34, radius: 10),
            SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isEn ? l[2] : l[1], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.35)),
                Text(
                  ln > 0 ? t('$ln مباشر الآن · $n مباريات', '$ln live · $n matches') : n > 0 ? t('$n مباريات ${s.dayLabel(s.day)}', '$n matches ${s.dayLabel(s.day)}') : (isEn ? l[4] : l[3]),
                  style: TextStyle(fontSize: 11, color: ln > 0 ? liveT : mute, height: 1.35),
                ),
              ]),
            ),
            IconButton(onPressed: () => s.toggle('L:${l[0]}'), icon: Icon(f ? Icons.star_rounded : Icons.star_outline_rounded, color: f ? greenL : faint)),
          ]),
        ),
      );
    }

    return ListView(padding: EdgeInsets.only(bottom: 16), children: [
      Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 2), child: Text(t('البطولات', 'Leagues'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500))),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: Text(t('اضغط على أي بطولة حتى تشوف الترتيب والمباريات والهدافين', 'Tap a league for table, matches and top scorers'), style: TextStyle(fontSize: 12, color: mute)),
      ),
      if (mine.isNotEmpty) ...[
        sectionTitle(t('بطولاتي', 'My leagues')),
        boxCard(child: Column(children: [for (var i = 0; i < mine.length; i++) tile(mine[i], i == mine.length - 1)])),
      ],
      sectionTitle(t('كل البطولات', 'All leagues')),
      boxCard(child: Column(children: [for (var i = 0; i < rest.length; i++) tile(rest[i], i == rest.length - 1)])),
    ]);
  }
}

class LeaguePage extends StatefulWidget {
  final String id;
  final int initialTab;
  LeaguePage({super.key, required this.id, this.initialTab = 0});
  @override
  State<LeaguePage> createState() => _LeaguePageState();
}

class _LeaguePageState extends State<LeaguePage> {
  late int tab = widget.initialTab;
  dynamic standings, scorers;
  bool loading = true, loadingSc = true;

  @override
  void initState() {
    super.initState();
    store.addListener(_r);
    fetch();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_r);
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      standings = await getJson('https://site.api.espn.com/apis/v2/sports/soccer/${widget.id}/standings');
    } catch (_) {}
    if (mounted) setState(() => loading = false);
    try {
      scorers = await getJson('$api${widget.id}/statistics');
    } catch (_) {}
    if (mounted) setState(() => loadingSc = false);
  }

  String stat(dynamic en, String k) {
    for (final s in (en['stats'] as List? ?? [])) {
      if (s['name'] == k) return '${s['displayValue'] ?? ''}';
    }
    return '';
  }

  Color? hex(String? h) {
    final v = int.tryParse((h ?? '').replaceAll('#', ''), radix: 16);
    return v == null ? null : Color(0xFF000000 | v);
  }

  @override
  Widget build(BuildContext context) {
    final f = store.isFav('L:${widget.id}');
    final season = '${standings?['seasons']?[0]?['displayName'] ?? scorers?['season']?['displayName'] ?? ''}';
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          FlagStrip(),
          Padding(
            padding: EdgeInsets.fromLTRB(4, 10, 16, 10),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
              leagueBadge(store.leagueLogos[widget.id], 48, radius: 14),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(leagueName(widget.id), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, height: 1.3)),
                  Text(season.isEmpty || season == 'null' ? leagueArea(widget.id) : '$season · ${leagueArea(widget.id)}', style: TextStyle(fontSize: 12, color: mute, height: 1.3)),
                ]),
              ),
              OutlinedButton(
                onPressed: () => store.toggle('L:${widget.id}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: greenL,
                  backgroundColor: f ? Color(0xFF0E1D14) : Colors.transparent,
                  side: BorderSide(color: greenBorder),
                  shape: StadiumBorder(),
                  minimumSize: Size(0, 36),
                ),
                child: Text(f ? t('متابَعة ✓', 'Following ✓') : t('متابعة', 'Follow'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
            ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
            child: Row(children: [
              underlineTab(t('الترتيب', 'Table'), tab == 0, () => setState(() => tab = 0), inset: 24),
              underlineTab(t('المباريات', 'Matches'), tab == 1, () => setState(() => tab = 1), inset: 24),
              underlineTab(t('الهدافون', 'Scorers'), tab == 2, () => setState(() => tab = 2), inset: 24),
            ]),
          ),
          Expanded(child: tab == 0 ? table() : tab == 1 ? matches() : topScorers()),
        ]),
      ),
    );
  }

  Widget matches() {
    final ms = store.allGames.where((g) => g.leagueId == widget.id).toList();
    if (ms.isEmpty) return ListView(children: [emptyMsg(t('ماكو مباريات لهذي البطولة ${store.dayLabel(store.day)} و${store.dayLabel(store.day + 1)}.', 'No matches in this league for the selected days.'))]);
    return ListView(padding: EdgeInsets.only(top: 12), children: [boxCard(child: Column(children: [for (final g in ms) MatchRow(g: g)]))]);
  }

  Widget topScorers() {
    if (loadingSc) return Center(child: CircularProgressIndicator(color: greenL));
    List ls = [];
    for (final s in (scorers?['stats'] as List? ?? [])) {
      if (s['name'] == 'goalsLeaders') ls = (s['leaders'] as List?) ?? [];
    }
    if (ls.isEmpty) return ListView(children: [emptyMsg(t('قائمة الهدافين غير متوفرة لهذي البطولة.', 'Top scorers not available.'))]);
    int statOf(dynamic a, String n) {
      for (final s in (a['statistics'] as List? ?? [])) {
        if (s['name'] == n) return (s['value'] is num) ? (s['value'] as num).toInt() : int.tryParse('${s['displayValue']}') ?? 0;
      }
      return 0;
    }

    return ListView(padding: EdgeInsets.only(top: 12, bottom: 16), children: [
      boxCard(
        child: Column(children: [
          for (var i = 0; i < ls.length && i < 25; i++)
            InkWell(
             onTap: () => openPlayer(context, ls[i]['athlete']),
             child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
              child: Row(children: [
                SizedBox(width: 24, child: Text('${i + 1}', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: mute))),
                SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${ls[i]['athlete']?['displayName'] ?? ''}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    Text(
                      '${ls[i]['athlete']?['team']?['displayName'] ?? ''} · ${t('مباريات', 'Apps')} ${statOf(ls[i]['athlete'], 'appearances')} · ${t('صناعة', 'Ast')} ${statOf(ls[i]['athlete'], 'goalAssists')}',
                      style: TextStyle(fontSize: 11, color: mute),
                    ),
                  ]),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: headerBg, borderRadius: BorderRadius.circular(10)),
                  child: Text('${(ls[i]['value'] is num) ? (ls[i]['value'] as num).toInt() : ls[i]['value']}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: greenL)),
                ),
              ]),
            ),
             ),
        ]),
      ),
    ]);
  }

  Widget table() {
    if (loading) return Center(child: CircularProgressIndicator(color: greenL));
    final ch = standings?['children'] as List?;
    final groups = (ch != null && ch.isNotEmpty) ? ch : (standings == null ? [] : [standings]);
    final notes = <String, Color>{};
    final out = <Widget>[];
    final h = TextStyle(fontSize: 11, color: mute);
    for (final g in groups) {
      final ents = ((g?['standings']?['entries'] as List?) ?? []).toList()
        ..sort((a, b) => (int.tryParse(stat(a, 'rank')) ?? 0).compareTo(int.tryParse(stat(b, 'rank')) ?? 0));
      if (ents.isEmpty) continue;
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Column(children: [
          if (groups.length > 1) Padding(padding: EdgeInsets.all(10), child: Text('${g['name'] ?? ''}', style: TextStyle(fontWeight: FontWeight.w500))),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
            child: Row(children: [
              SizedBox(width: 24, child: Text('#', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 6),
              Expanded(child: Text(t('الفريق', 'Team'), style: h)),
              SizedBox(width: 30, child: Text(t('لعب', 'P'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('ف', 'W'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('ت', 'D'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('خ', 'L'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 36, child: Text('+/-', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text(t('ن', 'Pts'), textAlign: TextAlign.center, style: h)),
            ]),
          ),
          for (var i = 0; i < ents.length; i++) row(ents[i], i, notes),
        ]),
      ));
    }
    if (out.isEmpty) return ListView(children: [emptyMsg(t('الترتيب غير متوفر لهذي البطولة.', 'Table not available.'))]);
    out.add(Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Wrap(spacing: 14, runSpacing: 8, children: [
        for (final e in notes.entries)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: e.value, borderRadius: BorderRadius.circular(2))),
            SizedBox(width: 5),
            Text(e.key, style: TextStyle(fontSize: 11, color: mute)),
          ]),
      ]),
    ));
    return ListView(children: out);
  }

  Widget row(dynamic en, int i, Map<String, Color> notes) {
    final tm = en['team'];
    final name = tm is Map ? '${tm['shortDisplayName'] ?? tm['displayName'] ?? ''}' : '$tm';
    final lg = tm is Map && (tm['logos'] as List?)?.isNotEmpty == true ? '${tm['logos'][0]['href']}' : null;
    final nc = hex(en['note']?['color'] as String?);
    final nd = '${en['note']?['description'] ?? ''}';
    if (nc != null && nd.isNotEmpty) notes[nd] = nc;
    final tid = tm is Map ? '${tm['id']}' : '';
    final fav = store.isFav(tid);
    final c = TextStyle(fontSize: 12, color: gray);
    return InkWell(
      onTap: tm is Map ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: tid, leagueId: widget.id, name: name, logoUrl: lg))) : null,
      onLongPress: tm is Map ? () => store.toggle(tid, team: tm) : null,
      child: Container(
        height: 40,
        decoration: BoxDecoration(color: fav ? green.withValues(alpha: .15) : null, border: Border(bottom: BorderSide(color: rowLine))),
        child: Row(children: [
          Container(width: 3, margin: EdgeInsets.symmetric(vertical: 8), color: nc ?? Colors.transparent),
          SizedBox(width: 7),
          SizedBox(width: 24, child: Text(stat(en, 'rank').isEmpty ? '${i + 1}' : stat(en, 'rank'), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          SizedBox(width: 6),
          Expanded(
            child: Row(children: [
              logo(lg, 20, fallback: name.isEmpty ? '' : name.substring(0, 1)),
              SizedBox(width: 6),
              Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13))),
              if (fav) Icon(Icons.favorite, size: 12, color: greenL),
            ]),
          ),
          SizedBox(width: 30, child: Text(stat(en, 'gamesPlayed'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'wins'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'ties'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'losses'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 36, child: Text(stat(en, 'pointDifferential'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: c)),
          SizedBox(width: 30, child: Text(stat(en, 'points'), textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
          SizedBox(width: 10),
        ]),
      ),
    );
  }
}

// =====================================================================
// متابعاتي
// =====================================================================
class FollowingScreen extends StatefulWidget {
  FollowingScreen({super.key});
  @override
  State<FollowingScreen> createState() => _FollowingScreenState();
}

class _FollowingScreenState extends State<FollowingScreen> {
  final Map<String, List> past = {}, next = {};
  final Set<String> fetching = {};

  List<String> get teamIds => store.follows.where((k) => !k.startsWith('L:') && !k.startsWith('M:')).toList();

  void ensure(String id) {
    if (past.containsKey(id) || fetching.contains(id)) return;
    fetching.add(id);
    () async {
      try {
        final r = await getJson('${api}all/teams/$id/schedule');
        past[id] = ((r['events'] as List?) ?? []).where((e) => '${e['competitions']?[0]?['status']?['type']?['state']}' == 'post').toList()
          ..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
      } catch (_) {
        past[id] = [];
      }
      try {
        final f = await getJson('${api}all/teams/$id/schedule?fixture=true');
        next[id] = ((f['events'] as List?) ?? []).where((e) => '${e['competitions']?[0]?['status']?['type']?['state']}' != 'post').toList()
          ..sort((a, b) => '${a['date']}'.compareTo('${b['date']}'));
      } catch (_) {
        next[id] = [];
      }
      if (mounted) setState(() {});
    }();
  }

  String sc(dynamic c) {
    final s = c?['score'];
    if (s is Map) return '${s['displayValue'] ?? s['value'] ?? ''}';
    return '${s ?? ''}';
  }

  @override
  Widget build(BuildContext context) {
    final ids = teamIds;
    for (final id in ids) {
      ensure(id);
    }
    return ListView(padding: EdgeInsets.only(bottom: 16), children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('متابعاتي', 'Following'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
              Text(t('الفرق اللي تتابعها', 'Teams you follow'), style: TextStyle(fontSize: 12, color: mute)),
            ]),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTeamPage())),
            icon: Icon(Icons.add, size: 18),
            label: Text(t('إضافة فريق', 'Add team'), style: TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(foregroundColor: greenL, side: BorderSide(color: greenBorder), shape: StadiumBorder(), minimumSize: Size(0, 36)),
          ),
        ]),
      ),
      if (ids.isEmpty)
        emptyMsg(t('ما تتابع أي فريق بعد.\nاضغط "إضافة فريق"، أو افتح أي مباراة واضغط "متابعة" تحت الفريق.', 'You are not following any team yet.\nTap "Add team", or open a match and tap "Follow".'))
      else ...[
        Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 8), child: Text(t('فرقي', 'My teams'), style: TextStyle(fontSize: 13, color: mute))),
        SizedBox(
          height: 92,
          child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12), children: [
            for (final id in ids)
              GestureDetector(
               onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: id, name: '${store.teams[id]?['n'] ?? ''}', logoUrl: '${store.teams[id]?['logo'] ?? ''}'))),
               child: SizedBox(
                width: 76,
                child: Column(children: [
                  Container(
                    width: 56,
                    height: 56,
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: card, shape: BoxShape.circle, border: Border.all(color: greenBorder, width: 2)),
                    child: logo('${store.teams[id]?['logo'] ?? ''}', 36),
                  ),
                  SizedBox(height: 6),
                  Text('${store.teams[id]?['n'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11)),
                ]),
               ),
              ),
          ]),
        ),
        Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(t('مبارياتهم', 'Their matches'), style: TextStyle(fontSize: 13, color: mute))),
        for (final id in ids) teamCard(id),
      ],
    ]);
  }

  Widget teamCard(String id) {
    final meta = store.teams[id];
    Game? today;
    for (final g in store.allGames) {
      if (g.homeId == id || g.awayId == id) {
        today = g;
        break;
      }
    }
    final ps = past[id] ?? [];
    final ns = next[id] ?? [];
    final form = <String>[];
    for (final e in ps.take(5)) {
      final cs = (e['competitions']?[0]?['competitors'] as List?) ?? [];
      dynamic me, op;
      for (final c in cs) {
        if ('${c['team']?['id']}' == id) {
          me = c;
        } else {
          op = c;
        }
      }
      final a = int.tryParse(sc(me)) ?? 0, b = int.tryParse(sc(op)) ?? 0;
      form.add(a > b ? 'W' : a == b ? 'D' : 'L');
    }
    final nextEv = ns.isNotEmpty ? ns.first : null;
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Column(children: [
        Padding(
          padding: EdgeInsets.fromLTRB(14, 10, 4, 6),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: id, name: '${meta?['n'] ?? ''}', logoUrl: '${meta?['logo'] ?? ''}'))),
            child: Row(children: [
            logo('${meta?['logo'] ?? ''}', 28),
            SizedBox(width: 10),
            Expanded(child: Text('${meta?['n'] ?? ''}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            IconButton(
              tooltip: t('إلغاء المتابعة', 'Unfollow'),
              onPressed: () => store.toggle(id),
              icon: Icon(Icons.notifications_active_outlined, color: greenL, size: 20),
            ),
          ]),
          ),
        ),
        if (today != null)
          MatchRow(g: today)
        else if (nextEv != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              Text(t('القادمة', 'Next'), style: TextStyle(fontSize: 11, color: mute)),
              SizedBox(width: 10),
              Expanded(child: Text('${nextEv['name'] ?? nextEv['shortName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13))),
              Text(() {
                final d = parseZ(nextEv['date']) ?? nowZ();
                return '${d.day}/${d.month} ${hm(d)}';
              }(), style: TextStyle(fontSize: 12, color: gray)),
            ]),
          ),
        if (form.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              Text(t('آخر 5', 'Last 5'), style: TextStyle(fontSize: 11, color: mute)),
              Spacer(),
              ...form.map(formChip),
            ]),
          ),
      ]),
    );
  }
}

class AddTeamPage extends StatefulWidget {
  AddTeamPage({super.key});
  @override
  State<AddTeamPage> createState() => _AddTeamPageState();
}

class _AddTeamPageState extends State<AddTeamPage> {
  String league = 'eng.1';
  List teams = [];
  bool loading = true;
  String q = '';

  @override
  void initState() {
    super.initState();
    store.addListener(_r);
    fetch();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_r);
    super.dispose();
  }

  Future<void> fetch() async {
    setState(() => loading = true);
    try {
      final j = await getJson('$api$league/teams');
      teams = ((j['sports']?[0]?['leagues']?[0]?['teams'] as List?) ?? []).map((x) => x['team']).toList();
    } catch (_) {
      teams = [];
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final list = teams.where((x) => q.isEmpty || '${x['displayName']}'.toLowerCase().contains(q.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: Text(t('إضافة فريق', 'Add team'), style: TextStyle(fontSize: 17))),
      body: Column(children: [
        SizedBox(
          height: 48,
          child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), children: [
            for (final l in leagues)
              Padding(
                padding: EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(isEn ? l[2] : l[1], style: TextStyle(fontSize: 12, color: league == l[0] ? Colors.white : gray)),
                  selected: league == l[0],
                  showCheckmark: false,
                  selectedColor: green,
                  backgroundColor: chip,
                  side: BorderSide.none,
                  shape: StadiumBorder(),
                  onSelected: (_) {
                    league = l[0];
                    fetch();
                  },
                ),
              ),
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: t('ابحث عن فريق', 'Search team'),
              prefixIcon: Icon(Icons.search, color: mute),
              filled: true,
              fillColor: card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              isDense: true,
            ),
            onChanged: (v) => setState(() => q = v.trim()),
          ),
        ),
        Expanded(
          child: loading
              ? Center(child: CircularProgressIndicator(color: greenL))
              : ListView(children: [
                  for (final x in list)
                    ListTile(
                      leading: logo((x['logos'] is List && (x['logos'] as List).isNotEmpty) ? '${x['logos'][0]['href']}' : null, 32),
                      title: Text('${x['displayName'] ?? ''}'),
                      trailing: Icon(store.isFav('${x['id']}') ? Icons.favorite : Icons.favorite_border, color: greenL),
                      onTap: () => store.toggle('${x['id']}', team: x),
                    ),
                  if (list.isEmpty) emptyMsg(t('ماكو فرق.', 'No teams.')),
                ]),
        ),
      ]),
    );
  }
}

// =====================================================================
// الأخبار والانتقالات
// =====================================================================
class NewsScreen extends StatefulWidget {
  NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class NewsItem {
  String title, desc;
  final String img, url, source;
  final DateTime? date;
  bool rtl;
  String? orig; // العنوان الأصلي قبل الترجمة
  final String tag; // اسم البطولة إن وجد
  NewsItem({required this.title, required this.desc, required this.img, required this.url, required this.source, required this.date, required this.rtl, this.tag = ''});
}

// ترجمة (Google Translate) مع حفظ مؤقت
final Map<String, String> _trCache = {};
Future<List<String>> translateAr(List<String> texts) async {
  final out = [...texts];
  final todo = <int>[for (var i = 0; i < texts.length; i++) if (!_trCache.containsKey(texts[i]) && texts[i].trim().isNotEmpty) i];
  var i = 0;
  while (i < todo.length) {
    final chunk = <int>[];
    var len = 0;
    while (i < todo.length && (chunk.isEmpty || len + texts[todo[i]].length < 1500)) {
      len += texts[todo[i]].length + 1;
      chunk.add(todo[i]);
      i++;
    }
    try {
      final q = chunk.map((k) => texts[k].replaceAll('\n', ' ')).join('\n');
      final r = await http
          .post(Uri.parse('https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=ar&dt=t'),
              headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=utf-8'}, body: 'q=${Uri.encodeQueryComponent(q)}')
          .timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes));
        final joined = [for (final seg in (j[0] as List? ?? [])) '${seg[0] ?? ''}'].join();
        final parts = joined.split('\n');
        if (parts.length == chunk.length) {
          for (var k = 0; k < chunk.length; k++) {
            _trCache[texts[chunk[k]]] = parts[k].trim();
          }
        }
      }
    } catch (_) {}
  }
  for (var k = 0; k < texts.length; k++) {
    out[k] = _trCache[texts[k]] ?? texts[k];
  }
  return out;
}

// مصادر الأخبار: [id, الاسم, اللغة, رابط RSS]
const newsSources = <List<String>>[
  ['espn', 'ESPN', 'en', ''],
  ['bbc', 'BBC Sport', 'en', 'https://feeds.bbci.co.uk/sport/football/rss.xml'],
  ['sky', 'Sky Sports', 'en', 'https://www.skysports.com/rss/12040'],
  ['guardian', 'The Guardian', 'en', 'https://www.theguardian.com/football/rss'],
  ['skyar', 'سكاي نيوز عربية', 'ar', 'https://www.skynewsarabia.com/rss/sport.xml'],
  ['bbcar', 'بي بي سي عربي', 'ar', 'https://feeds.bbci.co.uk/arabic/sports/rss.xml'],
  // beIN ما عنده RSS شغال، فنجيب عناوينه عن طريق Google News
  ['bein', 'beIN SPORTS', 'ar', 'https://news.google.com/rss/search?q=site:beinsports.com/ar-mena&hl=ar&gl=SA&ceid=SA:ar'],
];

String _unesc(String x) => x
    .replaceAll(RegExp(r'<!\[CDATA\[|\]\]>'), '')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&apos;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&nbsp;', ' ')
    .replaceAllMapped(RegExp(r'&#(\d+);'), (m) => String.fromCharCode(int.parse(m.group(1)!)))
    .trim();

String _tag(String item, String name) {
  final m = RegExp('<$name(?:\\s[^>]*)?>([\\s\\S]*?)</$name>').firstMatch(item);
  return m == null ? '' : _unesc(m.group(1)!);
}

DateTime? _rfc822(String x) {
  final m = RegExp(r'(\d{1,2})\s+(\w{3})\w*\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Z]{1,4})?').firstMatch(x);
  if (m == null) return DateTime.tryParse(x.trim());
  const mons = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  final mo = mons.indexOf(m.group(2)!.toLowerCase()) + 1;
  if (mo == 0) return null;
  var d = DateTime.utc(int.parse(m.group(3)!), mo, int.parse(m.group(1)!), int.parse(m.group(4)!), int.parse(m.group(5)!), int.tryParse(m.group(6) ?? '') ?? 0);
  final z = m.group(7) ?? '';
  if (z.startsWith('+') || z.startsWith('-')) {
    final mins = int.parse(z.substring(1, 3)) * 60 + int.parse(z.substring(3, 5));
    d = z.startsWith('+') ? d.subtract(Duration(minutes: mins)) : d.add(Duration(minutes: mins));
  }
  return d;
}

Future<List<NewsItem>> fetchRss(List<String> src) async {
  final r = await http.get(Uri.parse(src[3]), headers: {'User-Agent': 'Mozilla/5.0 (Android) Hadaf'}).timeout(Duration(seconds: 20));
  if (r.statusCode != 200) return [];
  final body = utf8.decode(r.bodyBytes, allowMalformed: true);
  final out = <NewsItem>[];
  for (final m in RegExp(r'<item[\s>][\s\S]*?</item>').allMatches(body).take(25)) {
    final it = m.group(0)!;
    final img = RegExp(r'<(?:media:thumbnail|media:content|enclosure)[^>]*url="([^"]+)"').allMatches(it).map((x) => x.group(1)!.replaceAll('&amp;', '&')).toList();
    var title = _tag(it, 'title');
    if (title.isEmpty) continue;
    var desc = _tag(it, 'description');
    if (src[0] == 'bein') {
      title = title.replaceAll(RegExp(r'\s*[-–|]\s*beIN SPORTS.*$', caseSensitive: false), '').trim();
      desc = '';
    }
    out.add(NewsItem(
      title: title,
      desc: desc,
      img: img.isEmpty ? '' : img.last,
      url: _tag(it, 'link'),
      source: src[1],
      date: _rfc822(_tag(it, 'pubDate')),
      rtl: src[2] == 'ar',
    ));
  }
  return out;
}

class _NewsScreenState extends State<NewsScreen> {
  String tab = 'all';
  String src = 'all'; // فلتر المصدر
  List<NewsItem> news = [];
  List transfers = [];
  bool loading = true;
  String _key = '';

  String get key => '${store.newsLeagues.join(',')}|${store.newsSrc.join(',')}|${store.translate}|${store.lang}';

  @override
  void initState() {
    super.initState();
    _key = key;
    fetch();
  }

  Future<void> fetch() async {
    final jobs = <Future<List<NewsItem>>>[];
    if (store.newsSrc.contains('espn')) {
      for (final l in [...store.newsLeagues]) {
        jobs.add(() async {
          try {
            final j = await getJson('$api$l/news?limit=12');
            return [
              for (final a in ((j['articles'] as List?) ?? []))
                NewsItem(
                  title: '${a['headline'] ?? ''}',
                  desc: '${a['description'] ?? ''}',
                  img: (a['images'] as List?)?.isNotEmpty == true ? '${a['images'][0]['url']}' : '',
                  url: '${a['links']?['web']?['href'] ?? ''}',
                  source: 'ESPN',
                  date: DateTime.tryParse('${a['published']}'),
                  rtl: false,
                  tag: leagueName(l),
                ),
            ];
          } catch (_) {
            return <NewsItem>[];
          }
        }());
      }
    }
    for (final x in newsSources) {
      if (x[3].isEmpty || !store.newsSrc.contains(x[0])) continue;
      jobs.add(() async {
        try {
          return await fetchRss(x);
        } catch (_) {
          return <NewsItem>[];
        }
      }());
    }
    final res = await Future.wait(jobs);
    final seen = <String>{};
    news = [for (final r in res) ...r].where((n) => seen.add(n.title)).toList()
      ..sort((a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)));
    if (!isEn && store.translate) {
      final en = news.where((n) => !n.rtl).take(80).toList();
      final tr = await translateAr([for (final n in en) n.title]);
      for (var i = 0; i < en.length; i++) {
        if (tr[i] != en[i].title) {
          en[i].orig = en[i].title;
          en[i].title = tr[i];
          en[i].rtl = true;
        }
      }
    }
    final tr = await Future.wait(['eng.1', 'esp.1', 'ita.1'].map((l) async {
      try {
        final j = await getJson('$api$l/transactions');
        return ((j['transactions'] as List?) ?? []).toList();
      } catch (_) {
        return [];
      }
    }));
    transfers = [for (final r in tr) ...r];
    if (mounted) setState(() => loading = false);
  }

  String ago(DateTime? d) {
    if (d == null) return '';
    final m = DateTime.now().toUtc().difference(d.toUtc()).inMinutes;
    if (m < 1) return t('الآن', 'now');
    if (m < 60) return t('منذ $m دقيقة', '${m}m ago');
    if (m < 1440) return t('منذ ${m ~/ 60} ساعة', '${m ~/ 60}h ago');
    return t('منذ ${m ~/ 1440} يوم', '${m ~/ 1440}d ago');
  }

  @override
  Widget build(BuildContext context) {
    if (_key != key) {
      _key = key;
      loading = true;
      fetch();
    }
    final showNews = tab != 'tr', showTr = tab != 'news';
    final list = news.where((n) => src == 'all' || (src == 'ar' ? n.rtl : n.source == src)).toList();
    final top = list.isNotEmpty ? list.first : null;
    final srcNames = <String>{for (final n in news) n.source}.toList();
    final hasAr = news.any((n) => n.rtl);
    return Column(children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('آخر الأخبار والانتقالات', 'News & Transfers'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
              Text(srcNames.isEmpty ? '' : srcNames.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: mute)),
            ]),
          ),
          IconButton(
            tooltip: t('إعدادات الأخبار', 'News settings'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsSettingsPage())),
            icon: Icon(Icons.tune, color: mute),
          ),
        ]),
      ),
      Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
        child: Row(children: [
          underlineTab(t('الكل', 'All'), tab == 'all', () => setState(() => tab = 'all'), inset: 30),
          underlineTab(t('الأخبار', 'News'), tab == 'news', () => setState(() => tab = 'news'), inset: 30),
          underlineTab(t('الانتقالات', 'Transfers'), tab == 'tr', () => setState(() => tab = 'tr'), inset: 30),
        ]),
      ),
      if (showNews && srcNames.length > 1)
        SizedBox(
          height: 46,
          child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), children: [
            pillButton(t('كل المصادر', 'All sources'), selected: src == 'all', onTap: () => setState(() => src = 'all')),
            if (hasAr) pillButton(t('عربي', 'Arabic'), selected: src == 'ar', onTap: () => setState(() => src = 'ar')),
            for (final n in srcNames) pillButton(n, selected: src == n, onTap: () => setState(() => src = n)),
          ]),
        ),
      Expanded(
        child: loading
            ? Center(child: CircularProgressIndicator(color: greenL))
            : RefreshIndicator(
                color: greenL,
                onRefresh: fetch,
                child: ListView(padding: EdgeInsets.only(bottom: 16, top: 10), children: [
                  if (showNews && top != null) topStory(top),
                  if (showTr) ...[
                    sectionTitle(t('آخر الانتقالات', 'Latest transfers')),
                    if (transfers.isEmpty)
                      boxCard(
                        margin: EdgeInsets.fromLTRB(12, 0, 12, 10),
                        padding: EdgeInsets.all(14),
                        child: Row(children: [
                          Icon(Icons.swap_horiz, color: greenL),
                          SizedBox(width: 10),
                          Expanded(child: Text(t('ماكو انتقالات مسجلة هسه. تفتح سوق الانتقالات الشتوية بشهر يناير.', 'No transfers recorded right now. The winter window opens in January.'), style: TextStyle(fontSize: 12, color: mute, height: 1.6))),
                        ]),
                      )
                    else
                      boxCard(margin: EdgeInsets.fromLTRB(12, 0, 12, 10), child: Column(children: [for (final x in transfers.take(15)) transferRow(x)])),
                  ],
                  if (showNews) ...[
                    sectionTitle(t('آخر الأخبار', 'Latest news')),
                    if (list.length <= 1) emptyMsg(t('ماكو أخبار هسه.', 'No news right now.')),
                    if (list.length > 1) boxCard(margin: EdgeInsets.fromLTRB(12, 0, 12, 10), child: Column(children: [for (final n in list.skip(1).take(60)) newsRow(n)])),
                  ],
                ]),
              ),
      ),
    ]);
  }

  Future<void> openUrl(String u) async {
    try {
      await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
    } catch (_) {
      toast(t('ما كدرت أفتح الرابط', 'Could not open the link'));
    }
  }

  void openArticle(NewsItem a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        maxChildSize: .95,
        builder: (_, sc) => ListView(controller: sc, padding: EdgeInsets.all(18), children: [
          if (a.img.isNotEmpty) ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(a.img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => SizedBox())),
          SizedBox(height: 14),
          Text(a.title, textDirection: a.rtl ? TextDirection.rtl : TextDirection.ltr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4)),
          SizedBox(height: 8),
          Text('${a.source} · ${ago(a.date)}', style: TextStyle(fontSize: 12, color: mute)),
          SizedBox(height: 12),
          if (a.desc.isNotEmpty)
            FutureBuilder<List<String>>(
              future: a.orig != null ? translateAr([a.desc]) : Future.value([a.desc]),
              builder: (_, snap) => Text(snap.data?.first ?? a.desc, textDirection: a.rtl ? TextDirection.rtl : TextDirection.ltr, style: TextStyle(fontSize: 15, height: 1.6)),
            ),
          if (a.orig != null)
            Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text('${t('مترجم تلقائياً · الأصل:', 'Auto-translated · Original:')} ${a.orig}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11, color: mute)),
            ),
          SizedBox(height: 18),
          if (a.url.isNotEmpty)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, minimumSize: Size.fromHeight(46)),
              onPressed: () => openUrl(a.url),
              icon: Icon(Icons.open_in_new, size: 18),
              label: Text('${t('اقرأ الخبر كامل على', 'Read full story on')} ${a.source}'),
            ),
        ]),
      ),
    );
  }

  Widget topStory(NewsItem a) {
    return GestureDetector(
      onTap: () => openArticle(a),
      child: boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: a.img.isEmpty ? Container(color: headerBg) : Image.network(a.img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: headerBg)),
            ),
            PositionedDirectional(
              top: 10,
              start: 10,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: flagRed, borderRadius: BorderRadius.circular(10)),
                child: Text(t('الخبر الأبرز', 'Top story'), style: TextStyle(fontSize: 11, color: Colors.white)),
              ),
            ),
          ]),
          Padding(
            padding: EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.tag.isEmpty ? a.source : '${a.source} · ${a.tag}', style: TextStyle(fontSize: 11, color: greenL)),
              SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: Text(a.title, textDirection: a.rtl ? TextDirection.rtl : TextDirection.ltr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.4)),
              ),
              SizedBox(height: 6),
              Text(ago(a.date), style: TextStyle(fontSize: 11, color: mute)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget newsRow(NewsItem a) {
    return InkWell(
      onTap: () => openArticle(a),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 84,
              height: 64,
              child: a.img.isEmpty ? Container(color: headerBg, child: Icon(Icons.article_outlined, color: mute)) : Image.network(a.img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: headerBg)),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.tag.isEmpty ? a.source : '${a.source} · ${a.tag}', style: TextStyle(fontSize: 11, color: greenL)),
              SizedBox(height: 2),
              SizedBox(
                width: double.infinity,
                child: Text(a.title, maxLines: 3, overflow: TextOverflow.ellipsis, textDirection: a.rtl ? TextDirection.rtl : TextDirection.ltr, style: TextStyle(fontSize: 13, height: 1.4)),
              ),
              SizedBox(height: 4),
              Text(ago(a.date), style: TextStyle(fontSize: 11, color: mute)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget transferRow(dynamic x) {
    final who = '${x['athlete']?['displayName'] ?? x['athlete']?['fullName'] ?? ''}';
    final from = '${x['from']?['displayName'] ?? x['from']?['name'] ?? ''}';
    final to = '${x['to']?['displayName'] ?? x['to']?['name'] ?? ''}';
    final fee = '${x['displayAmount'] ?? x['amount'] ?? x['type'] ?? ''}';
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(who.isEmpty ? '${x['description'] ?? ''}' : who, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          if (fee.isNotEmpty && fee != 'null') Text(fee, style: TextStyle(fontSize: 12, color: greenL)),
        ]),
        if (from.isNotEmpty || to.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Row(children: [
              Flexible(child: Text(from, style: TextStyle(fontSize: 12, color: mute))),
              Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(isEn ? Icons.arrow_forward : Icons.arrow_back, size: 14, color: greenL)),
              Flexible(child: Text(to, style: TextStyle(fontSize: 12))),
            ]),
          ),
      ]),
    );
  }
}
// =====================================================================
// صور اللاعبين
// =====================================================================
String photoUrl(dynamic athlete) {
  final h = athlete is Map ? athlete['headshot'] : null;
  if (h is Map && h['href'] != null) return '${h['href']}';
  final id = athlete is Map ? '${athlete['id'] ?? ''}' : '';
  return id.isEmpty || id == 'null' ? '' : 'https://a.espncdn.com/i/headshots/soccer/players/full/$id.png';
}

Widget playerPhoto(dynamic athlete, double size, {String jersey = '', bool light = false, bool numberFallback = true}) {
  final fb = Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: light ? Color(0xFFF2F4F3) : chip2, shape: BoxShape.circle),
    child: numberFallback && jersey.isNotEmpty && jersey != 'null'
        ? Text(jersey, style: TextStyle(color: light ? Color(0xFF0E1110) : txt, fontSize: size * .36, fontWeight: FontWeight.w600))
        : Icon(Icons.person, size: size * .62, color: light ? Color(0xFF9AA39E) : mute),
  );
  final u = photoUrl(athlete);
  if (u.isEmpty) return fb;
  return ClipOval(
    child: Container(
      width: size,
      height: size,
      color: light ? Color(0xFFDDE3DF) : chip2,
      child: Image.network(u, width: size, height: size, fit: BoxFit.cover, alignment: Alignment.topCenter, errorBuilder: (_, __, ___) => fb),
    ),
  );
}

// يحوّل مباراة من "آخر 5 مباريات" إلى مباراة تنفتح
Game lastFiveGame(dynamic team, dynamic e) {
  final away = '${e['atVs']}' == '@';
  final me = {'id': '${team?['id']}', 'displayName': team?['displayName'], 'shortDisplayName': team?['shortDisplayName'] ?? team?['displayName'], 'logo': team?['logo']};
  final op = {'id': '${e['opponent']?['id']}', 'displayName': e['opponent']?['displayName'], 'shortDisplayName': e['opponent']?['shortDisplayName'] ?? e['opponent']?['displayName'], 'logo': e['opponentLogo']};
  final hs = '${e['homeTeamScore'] ?? ''}', as_ = '${e['awayTeamScore'] ?? ''}';
  return Game(<String, dynamic>{
    'id': '${e['id']}',
    'date': e['gameDate'],
    'status': {'type': {'state': 'post', 'name': 'STATUS_FULL_TIME'}},
    '_lname': e['leagueName'] ?? e['competitionName'],
    'competitions': <dynamic>[
      <String, dynamic>{
        'competitors': <dynamic>[
          <String, dynamic>{'homeAway': 'home', 'team': away ? op : me, 'score': hs},
          <String, dynamic>{'homeAway': 'away', 'team': away ? me : op, 'score': as_},
        ],
      }
    ],
  }, 'all');
}

// يحوّل مباراة من جدول الفريق إلى شكل مباريات اليوم
Game schedGame(dynamic e, String fallbackLeague) {
  final m = Map<String, dynamic>.from(e as Map);
  final c0 = (e['competitions'] as List?)?.isNotEmpty == true ? e['competitions'][0] : <String, dynamic>{};
  final c = Map<String, dynamic>.from(c0 as Map);
  c['competitors'] = <dynamic>[
    for (final x in (c['competitors'] as List? ?? []))
      {
        ...Map<String, dynamic>.from(x as Map),
        'score': x['score'] is Map ? '${x['score']['displayValue'] ?? x['score']['value'] ?? ''}' : x['score'],
        'team': {
          ...Map<String, dynamic>.from((x['team'] ?? {}) as Map),
          'logo': (x['team']?['logos'] is List && (x['team']['logos'] as List).isNotEmpty) ? x['team']['logos'][0]['href'] : x['team']?['logo'],
        },
      }
  ];
  m['competitions'] = <dynamic>[c];
  m['status'] = e['status'] ?? c['status'];
  m['_lname'] = e['league']?['name'] ?? e['league']?['abbreviation'];
  final lg = '${e['league']?['slug'] ?? ''}';
  return Game(m, lg.isEmpty || lg == 'null' ? fallbackLeague : lg);
}

// =====================================================================
// صفحة النادي
// =====================================================================
class TeamPage extends StatefulWidget {
  final String id;
  final String? leagueId, name, logoUrl;
  final int initialTab;
  TeamPage({super.key, required this.id, this.leagueId, this.name, this.logoUrl, this.initialTab = 0});
  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends StoreState<TeamPage> {
  late int tab = widget.initialTab;
  dynamic info, standings;
  List<Game> past = [], next = [];
  List roster = [];
  bool loading = true;
  String? league;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    league = (widget.leagueId == null || widget.leagueId == 'all') ? null : widget.leagueId;
    try {
      info = (await getJson('$api${league ?? 'all'}/teams/${widget.id}'))['team'];
    } catch (_) {}
    if (league == null) {
      final sl = '${info?['defaultLeague']?['slug'] ?? ''}';
      if (sl.isNotEmpty && sl != 'null') league = sl;
    }
    final lg = league ?? 'all';
    await Future.wait([
      () async {
        try {
          final r = await getJson('${api}all/teams/${widget.id}/schedule');
          final evs = <dynamic>[...((r['events'] as List?) ?? [])];
          // الموسم السابق حتى نوصل 50 مباراة
          final yr = int.tryParse('${r['season']?['year'] ?? ''}') ?? nowZ().year;
          for (final y in [yr - 1, yr - 2]) {
            if (evs.where((e) => '${e['competitions']?[0]?['status']?['type']?['state']}' == 'post').length >= 50) break;
            try {
              final o = await getJson('${api}all/teams/${widget.id}/schedule?season=$y');
              evs.addAll((o['events'] as List?) ?? []);
            } catch (_) {}
          }
          final seen = <String>{};
          past = evs.where((e) => seen.add('${e['id']}')).map((e) => schedGame(e, lg)).where((g) => g.isPost).toList()..sort((a, b) => b.date.compareTo(a.date));
          if (past.length > 50) past = past.sublist(0, 50);
        } catch (_) {}
      }(),
      () async {
        try {
          final r = await getJson('${api}all/teams/${widget.id}/schedule?fixture=true');
          next = ((r['events'] as List?) ?? []).map((e) => schedGame(e, lg)).where((g) => !g.isPost).toList()..sort((a, b) => a.date.compareTo(b.date));
        } catch (_) {}
      }(),
      () async {
        if (league == null) return;
        try {
          final r = await getJson('$api$league/teams/${widget.id}/roster');
          final a = (r['athletes'] as List?) ?? [];
          roster = (a.isNotEmpty && a.first is Map && a.first['items'] is List) ? [for (final g in a) ...((g['items'] as List?) ?? [])] : a;
        } catch (_) {}
      }(),
      () async {
        if (league == null) return;
        try {
          standings = await getJson('https://site.api.espn.com/apis/v2/sports/soccer/$league/standings');
        } catch (_) {}
      }(),
    ]);
    if (mounted) setState(() => loading = false);
  }

  String get name => '${info?['displayName'] ?? widget.name ?? ''}';
  String? get logoUrl {
    final l = info?['logos'];
    if (l is List && l.isNotEmpty) return '${l[0]['href']}';
    return widget.logoUrl;
  }

  Color get teamColor {
    final v = int.tryParse('${info?['color'] ?? ''}', radix: 16);
    return v == null ? headerBg : Color(0xFF000000 | v);
  }

  // ----- الترتيب -----
  List get entries {
    final ch = standings?['children'] as List?;
    if (ch != null && ch.isNotEmpty) {
      for (final g in ch) {
        final es = (g?['standings']?['entries'] as List?) ?? [];
        if (es.any((e) => e['team'] is Map && '${e['team']['id']}' == widget.id)) return es;
      }
      return (ch.first?['standings']?['entries'] as List?) ?? [];
    }
    return (standings?['standings']?['entries'] as List?) ?? [];
  }

  num sv(dynamic en, String k) {
    for (final x in (en['stats'] as List? ?? [])) {
      if (x['name'] == k) return (x['value'] is num) ? x['value'] as num : num.tryParse('${x['displayValue']}') ?? 0;
    }
    return 0;
  }

  dynamic get myEntry {
    for (final e in entries) {
      if (e['team'] is Map && '${e['team']['id']}' == widget.id) return e;
    }
    return null;
  }

  // ----- إحصائيات اللاعب من القائمة -----
  num pstat(dynamic a, String n) {
    final cats = a?['statistics']?['splits']?['categories'] as List? ?? [];
    for (final c in cats) {
      for (final x in (c['stats'] as List? ?? [])) {
        if (x['name'] == n) return (x['value'] is num) ? x['value'] as num : num.tryParse('${x['displayValue']}') ?? 0;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final f = store.isFav(widget.id);
    final summary = '${info?['standingSummary'] ?? ''}';
    final rec = (info?['record']?['items'] as List?)?.isNotEmpty == true ? '${info['record']['items'][0]['summary'] ?? ''}' : '';
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          FlagStrip(),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [teamColor.withValues(alpha: .55), store.bgColor]),
            ),
            padding: EdgeInsets.fromLTRB(4, 6, 16, 14),
            child: Column(children: [
              Row(children: [
                IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
                Spacer(),
                OutlinedButton(
                  onPressed: () => store.toggle(widget.id, team: info ?? {'displayName': widget.name, 'logo': widget.logoUrl}),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: f ? Colors.white : greenL,
                    backgroundColor: f ? green : Colors.black26,
                    side: BorderSide(color: f ? green : greenBorder),
                    shape: StadiumBorder(),
                    minimumSize: Size(0, 36),
                  ),
                  child: Text(f ? t('متابَع ✓', 'Following ✓') : t('متابعة', 'Follow'), style: TextStyle(fontSize: 13)),
                ),
              ]),
              Row(children: [
                SizedBox(width: 12),
                Container(
                  width: 72,
                  height: 72,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(20)),
                  child: logo(logoUrl, 52, fallback: name.isEmpty ? '' : name.substring(0, 1)),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, height: 1.3)),
                    if (league != null) Text(leagueName(league!), style: TextStyle(fontSize: 12, color: gray)),
                    if (summary.isNotEmpty && summary != 'null') Text(summary, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11, color: mute)),
                    if (rec.isNotEmpty && rec != 'null')
                      Text('${t('فوز-تعادل-خسارة', 'W-D-L')}: $rec', style: TextStyle(fontSize: 11, color: mute)),
                  ]),
                ),
              ]),
            ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
            child: Row(children: [
              underlineTab(t('نظرة عامة', 'Overview'), tab == 0, () => setState(() => tab = 0), inset: 10),
              underlineTab(t('المباريات', 'Matches'), tab == 1, () => setState(() => tab = 1), inset: 10),
              underlineTab(t('الترتيب', 'Table'), tab == 2, () => setState(() => tab = 2), inset: 10),
              underlineTab(t('اللاعبين', 'Squad'), tab == 3, () => setState(() => tab = 3), inset: 10),
            ]),
          ),
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator(color: greenL))
                : RefreshIndicator(
                    color: greenL,
                    onRefresh: fetch,
                    child: ListView(padding: EdgeInsets.only(top: 10, bottom: 20), children: [
                      switch (tab) {
                        1 => matchesTab(),
                        2 => tableTab(),
                        3 => squadTab(),
                        _ => overview(),
                      },
                    ]),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget overview() {
    Game? live;
    for (final g in store.allGames) {
      if ((g.homeId == widget.id || g.awayId == widget.id) && g.isLive) live = g;
    }
    final out = <Widget>[];
    if (live != null) {
      out.add(sectionTitle(t('مباشر الآن', 'Live now')));
      out.add(boxCard(margin: EdgeInsets.fromLTRB(12, 0, 12, 12), child: BigMatchRow(g: live, last: true)));
    }
    if (next.isNotEmpty) {
      final g = next.first;
      out.add(sectionTitle(t('المباراة الجاية', 'Next match')));
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(children: [
          Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text('${g.leagueName_.isEmpty ? '' : g.leagueName_} · ${wd(g.date)} ${dm(g.date)}', style: TextStyle(fontSize: 11, color: mute)),
          ),
          BigMatchRow(g: g, last: true, dayOffset: DateTime(g.date.year, g.date.month, g.date.day).difference(store.dayDate(0)).inDays),
        ]),
      ));
    }
    // الفورمة
    if (past.isNotEmpty) {
      out.add(sectionTitle(t('آخر 5 مباريات', 'Last 5 matches')));
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Row(children: [
          for (final g in past.take(5).toList().reversed)
            Expanded(
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
                child: Column(children: [
                  teamLogo(g.homeId == widget.id ? g.away : g.home, 30),
                  SizedBox(height: 6),
                  () {
                    final mine = g.homeId == widget.id ? g.hs ?? 0 : g.as_ ?? 0;
                    final other = g.homeId == widget.id ? g.as_ ?? 0 : g.hs ?? 0;
                    final r = mine > other ? 'W' : mine == other ? 'D' : 'L';
                    final c = r == 'W' ? green : r == 'D' ? Color(0xFF5F6863) : lossRed;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(7)),
                      child: ScoreText(g.hsS, g.asS, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    );
                  }(),
                  SizedBox(height: 4),
                  Text('${g.date.day}/${g.date.month}', style: TextStyle(fontSize: 10, color: mute)),
                ]),
              ),
            ),
        ]),
      ));
    }
    // موقعه بالترتيب
    final me = myEntry;
    if (me != null) {
      final es = [...entries]..sort((a, b) => sv(a, 'rank').compareTo(sv(b, 'rank')));
      final i = es.indexWhere((e) => e['team'] is Map && '${e['team']['id']}' == widget.id);
      final from = (i - 2).clamp(0, es.length).toInt(), to = (i + 3).clamp(0, es.length).toInt();
      out.add(sectionTitle(t('الترتيب', 'Table')));
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              bigNum('${sv(me, 'rank').toInt()}', t('المركز', 'Position')),
              bigNum('${sv(me, 'points').toInt()}', t('النقاط', 'Points')),
              bigNum('${sv(me, 'gamesPlayed').toInt()}', t('لعب', 'Played')),
              bigNum('${sv(me, 'pointsFor').toInt()}:${sv(me, 'pointsAgainst').toInt()}', t('الأهداف', 'Goals')),
            ]),
          ),
          for (final e in es.sublist(from, to)) tableRow(e),
          TextButton(onPressed: () => setState(() => tab = 2), child: Text(t('الترتيب الكامل', 'Full table'), style: TextStyle(color: greenL, fontSize: 12))),
        ]),
      ));
    }
    // هدافو الفريق
    if (roster.isNotEmpty) {
      final sc = [...roster]..sort((a, b) => pstat(b, 'totalGoals').compareTo(pstat(a, 'totalGoals')));
      final top = sc.where((a) => pstat(a, 'totalGoals') > 0).take(3).toList();
      if (top.isNotEmpty) {
        out.add(sectionTitle(t('هدافو الفريق', 'Top scorers')));
        out.add(boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(children: [for (final a in top) squadRow(a, value: '${pstat(a, 'totalGoals').toInt()}', unit: t('هدف', 'goals'))]),
        ));
      }
    }
    if (out.isEmpty) return emptyMsg(t('ماكو معلومات متوفرة لهذا الفريق.', 'No information available for this team.'));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  Widget bigNum(String v, String l) => Column(children: [
        Text(v, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        Text(l, style: TextStyle(fontSize: 11, color: mute)),
      ]);

  Widget matchesTab() {
    if (past.isEmpty && next.isEmpty) return emptyMsg(t('ماكو مباريات.', 'No matches.'));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (next.isNotEmpty) ...[
        sectionTitle(t('القادمة', 'Upcoming')),
        boxCard(margin: EdgeInsets.fromLTRB(12, 0, 12, 12), child: Column(children: [for (final g in next.take(10)) MatchRow(g: g)])),
      ],
      if (past.isNotEmpty) ...[
        sectionTitle(t('آخر ${past.length} مباراة', 'Last ${past.length} matches')),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Builder(builder: (_) {
            var w = 0, d = 0, l = 0;
            for (final g in past) {
              final mine = g.homeId == widget.id ? g.hs ?? 0 : g.as_ ?? 0;
              final other = g.homeId == widget.id ? g.as_ ?? 0 : g.hs ?? 0;
              mine > other ? w++ : mine == other ? d++ : l++;
            }
            return Text(t('فوز $w · تعادل $d · خسارة $l — اضغط على أي مباراة لتفاصيلها', 'W $w · D $d · L $l — tap a match for details'), style: TextStyle(fontSize: 12, color: mute));
          }),
        ),
        boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(children: [
            for (var i = 0; i < past.length; i++) ...[
              if (i == 0 || past[i].leagueName_ != past[i - 1].leagueName_ || past[i].date.month != past[i - 1].date.month)
                Container(
                  width: double.infinity,
                  color: chip,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  child: Text('${monthName(past[i].date)} ${past[i].date.year} · ${past[i].leagueName_}', style: TextStyle(fontSize: 11, color: mute)),
                ),
              MatchRow(g: past[i]),
            ],
          ]),
        ),
      ],
    ]);
  }

  Widget tableRow(dynamic e) {
    final tm = e['team'];
    final me = tm is Map && '${tm['id']}' == widget.id;
    final nm = tm is Map ? '${tm['shortDisplayName'] ?? tm['displayName'] ?? ''}' : '$tm';
    final lg = tm is Map && (tm['logos'] as List?)?.isNotEmpty == true ? '${tm['logos'][0]['href']}' : null;
    final c = TextStyle(fontSize: 12, color: gray);
    return InkWell(
      onTap: tm is Map && !me
          ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: '${tm['id']}', leagueId: league, name: nm, logoUrl: lg)))
          : null,
      child: Container(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: me ? green.withValues(alpha: .22) : null, border: Border(top: BorderSide(color: rowLine))),
        child: Row(children: [
          SizedBox(width: 24, child: Text('${sv(e, 'rank').toInt()}', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: me ? FontWeight.w600 : FontWeight.w400))),
          SizedBox(width: 6),
          logo(lg, 20, fallback: nm.isEmpty ? '' : nm.substring(0, 1)),
          SizedBox(width: 8),
          Expanded(child: Text(nm, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: me ? FontWeight.w600 : FontWeight.w400))),
          SizedBox(width: 30, child: Text('${sv(e, 'gamesPlayed').toInt()}', textAlign: TextAlign.center, style: c)),
          SizedBox(width: 40, child: Text('${sv(e, 'pointDifferential').toInt()}', textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: c)),
          SizedBox(width: 32, child: Text('${sv(e, 'points').toInt()}', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }

  Widget tableTab() {
    final es = [...entries]..sort((a, b) => sv(a, 'rank').compareTo(sv(b, 'rank')));
    if (es.isEmpty) return emptyMsg(t('الترتيب غير متوفر.', 'Table not available.'));
    final h = TextStyle(fontSize: 11, color: mute);
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            SizedBox(width: 24, child: Text('#', textAlign: TextAlign.center, style: h)),
            SizedBox(width: 34),
            Expanded(child: Text(t('الفريق', 'Team'), style: h)),
            SizedBox(width: 30, child: Text(t('لعب', 'P'), textAlign: TextAlign.center, style: h)),
            SizedBox(width: 40, child: Text('+/-', textAlign: TextAlign.center, style: h)),
            SizedBox(width: 32, child: Text(t('ن', 'Pts'), textAlign: TextAlign.center, style: h)),
          ]),
        ),
        for (final e in es) tableRow(e),
      ]),
    );
  }

  Widget squadRow(dynamic a, {String? value, String? unit}) {
    final pos = '${a['position']?['abbreviation'] ?? ''}';
    final age = a['age'];
    final nat = '${a['citizenship'] ?? a['flag']?['alt'] ?? ''}';
    return InkWell(
      onTap: () => openPlayer(context, a),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
        child: Row(children: [
          playerPhoto(a, 40, jersey: '${a['jersey'] ?? ''}'),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${a['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14)),
              Text(
                [
                  if ('${a['jersey'] ?? ''}'.isNotEmpty && '${a['jersey']}' != 'null') '#${a['jersey']}',
                  (isEn ? posNamesEn : posNames)[pos.isEmpty ? '' : pos[0]] ?? pos,
                  if (age != null) t('$age سنة', '$age yrs'),
                  if (nat.isNotEmpty && nat != 'null') nat,
                ].where((x) => x.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: mute),
              ),
            ]),
          ),
          if (value != null)
            Column(children: [
              Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: greenL)),
              if (unit != null) Text(unit, style: TextStyle(fontSize: 10, color: mute)),
            ]),
        ]),
      ),
    );
  }

  Widget squadTab() {
    if (roster.isEmpty) return emptyMsg(t('قائمة اللاعبين غير متوفرة.', 'Squad not available.'));
    final groups = <String, List>{'G': [], 'D': [], 'M': [], 'F': [], '': []};
    for (final a in roster) {
      final p = '${a['position']?['abbreviation'] ?? ''}';
      final k = p.isEmpty ? '' : p[0];
      (groups[k] ?? groups[''])!.add(a);
    }
    final titles = {
      'G': t('حراس المرمى', 'Goalkeepers'),
      'D': t('المدافعين', 'Defenders'),
      'M': t('لاعبي الوسط', 'Midfielders'),
      'F': t('المهاجمين', 'Forwards'),
      '': t('آخرين', 'Others'),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final k in groups.keys)
        if (groups[k]!.isNotEmpty) ...[
          sectionTitle('${titles[k]} (${groups[k]!.length})'),
          boxCard(
            margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(children: [
              for (final a in groups[k]!)
                squadRow(a, value: pstat(a, 'appearances') > 0 ? '${pstat(a, 'appearances').toInt()}' : null, unit: t('مباراة', 'apps')),
            ]),
          ),
        ],
    ]);
  }

  void showAthlete(dynamic a) {
    final rows = <Widget>[];
    void add(String l, String v) {
      if (v.isEmpty || v == 'null') return;
      rows.add(Padding(
        padding: EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [Text(l, style: TextStyle(color: mute)), Spacer(), Text(v, style: TextStyle(fontWeight: FontWeight.w600))]),
      ));
    }

    add(t('العمر', 'Age'), '${a['age'] ?? ''}');
    add(t('الجنسية', 'Nationality'), '${a['citizenship'] ?? ''}');
    add(t('الطول', 'Height'), '${a['displayHeight'] ?? ''}');
    add(t('الوزن', 'Weight'), '${a['displayWeight'] ?? ''}');
    for (final e in {
      'appearances': t('المباريات', 'Appearances'),
      'subIns': t('دخل بديل', 'Sub appearances'),
      'totalGoals': t('الأهداف', 'Goals'),
      'goalAssists': t('صناعة الأهداف', 'Assists'),
      'totalShots': t('التسديدات', 'Shots'),
      'shotsOnTarget': t('على المرمى', 'On target'),
      'saves': t('التصديات', 'Saves'),
      'goalsConceded': t('أهداف مستقبلة', 'Goals conceded'),
      'yellowCards': t('بطاقات صفراء', 'Yellow cards'),
      'redCards': t('بطاقات حمراء', 'Red cards'),
    }.entries) {
      final v = pstat(a, e.key);
      if (v > 0) add(e.value, '${v.toInt()}');
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .8),
          child: ListView(shrinkWrap: true, padding: EdgeInsets.all(18), children: [
            Center(child: playerPhoto(a, 96, jersey: '${a['jersey'] ?? ''}')),
            SizedBox(height: 10),
            Text('${a['displayName'] ?? ''}', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text('${a['position']?['displayName'] ?? ''}${a['jersey'] != null ? ' · #${a['jersey']}' : ''}', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: mute)),
            SizedBox(height: 8),
            Divider(color: divider),
            if (rows.isEmpty) emptyMsg(t('ماكو معلومات إضافية.', 'No more info.')) else ...rows,
          ]),
        ),
      ),
    );
  }
}

// =====================================================================
// كل المواجهات بين فريقين (آخر 50 مواجهة)
// =====================================================================
class H2HPage extends StatelessWidget {
  final dynamic a, b;
  final String leagueId;
  H2HPage({super.key, required this.a, required this.b, required this.leagueId});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            pageTop(context, t('المواجهات المباشرة', 'Head to head')),
            Expanded(child: ListView(padding: EdgeInsets.only(bottom: 20), children: [H2HView(a: a, b: b, leagueId: leagueId)])),
          ]),
        ),
      );
}

class H2HView extends StatefulWidget {
  final dynamic a, b; // competitor objects
  final String leagueId;
  H2HView({super.key, required this.a, required this.b, required this.leagueId});
  @override
  State<H2HView> createState() => _H2HViewState();
}

class _H2HViewState extends State<H2HView> {
  static final Map<String, List<Game>> _cache = {};
  List<Game> games = [];
  bool done = false;
  int? searching;

  String get aId => '${widget.a['team']?['id']}';
  String get bId => '${widget.b['team']?['id']}';
  String get key => '$aId-$bId';

  @override
  void initState() {
    super.initState();
    final c = _cache[key];
    if (c != null) {
      games = c;
      done = true;
    } else {
      run();
    }
  }

  Future<void> run() async {
    final seen = <String>{};
    int? year;
    var empty = 0;
    final found = <Game>[];
    void addFrom(dynamic r) {
      for (final e in ((r['events'] as List?) ?? [])) {
        final cs = (e['competitions']?[0]?['competitors'] as List?) ?? [];
        final ids = cs.map((c) => '${c['team']?['id'] ?? c['id']}').toSet();
        if (!ids.contains(bId) || !seen.add('${e['id']}')) continue;
        final g = schedGame(e, widget.leagueId);
        if (g.isPost) found.add(g);
      }
    }

    try {
      final r = await getJson('${api}all/teams/$aId/schedule');
      year = int.tryParse('${r['season']?['year'] ?? ''}');
      addFrom(r);
    } catch (_) {}
    year ??= nowZ().year;
    for (var y = year - 1; y > year - 31 && found.length < 50 && mounted; y -= 5) {
      if (mounted) setState(() => searching = y);
      final before = found.length;
      final rs = await Future.wait([
        for (var k = 0; k < 5; k++)
          () async {
            try {
              return await getJson('${api}all/teams/$aId/schedule?season=${y - k}');
            } catch (_) {
              return null;
            }
          }()
      ]);
      for (final r in rs) {
        if (r != null) addFrom(r);
      }
      found.sort((x, z) => z.date.compareTo(x.date));
      if (found.length == before) {
        empty++;
        if (empty >= 2) break;
      } else {
        empty = 0;
      }
      if (mounted) setState(() => games = [...found]);
    }
    if (found.length > 50) found.removeRange(50, found.length);
    _cache[key] = found;
    if (mounted) {
      setState(() {
        games = found;
        done = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var w = 0, d = 0, l = 0, ga = 0, gb = 0;
    for (final g in games) {
      final aHome = g.homeId == aId;
      final sa = (aHome ? g.hs : g.as_) ?? 0, sb = (aHome ? g.as_ : g.hs) ?? 0;
      ga += sa;
      gb += sb;
      sa > sb ? w++ : sa == sb ? d++ : l++;
    }
    final an = teamName(widget.a), bn = teamName(widget.b);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Expanded(child: Column(children: [teamLogo(widget.a, 40), SizedBox(height: 6), Text(an, textAlign: TextAlign.center, style: TextStyle(fontSize: 13))])),
            Column(children: [
              Text('${games.length}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
              Text(t('مواجهة', 'meetings'), style: TextStyle(fontSize: 11, color: mute)),
            ]),
            Expanded(child: Column(children: [teamLogo(widget.b, 40), SizedBox(height: 6), Text(bn, textAlign: TextAlign.center, style: TextStyle(fontSize: 13))])),
          ]),
          SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Column(children: [Text('$w', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: greenL)), Text('${t('فوز', 'Wins')} $an', style: TextStyle(fontSize: 11, color: mute))]),
            Column(children: [Text('$d', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)), Text(t('تعادل', 'Draws'), style: TextStyle(fontSize: 11, color: mute))]),
            Column(children: [Text('$l', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: gray)), Text('${t('فوز', 'Wins')} $bn', style: TextStyle(fontSize: 11, color: mute))]),
          ]),
          SizedBox(height: 10),
          Text('${t('الأهداف', 'Goals')}: $ga - $gb', style: TextStyle(fontSize: 12, color: mute)),
        ]),
      ),
      if (!done)
        Padding(
          padding: EdgeInsets.all(12),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: greenL)),
            SizedBox(width: 10),
            Text(searching == null ? t('جاري البحث عن المواجهات...', 'Searching meetings...') : t('جاري البحث بمواسم قبل ${searching! + 1}...', 'Searching seasons before ${searching! + 1}...'),
                style: TextStyle(fontSize: 12, color: mute)),
          ]),
        ),
      if (done && games.isEmpty) emptyMsg(t('ما لكيت مواجهات سابقة بين الفريقين.', 'No previous meetings found.')),
      if (games.isNotEmpty)
        boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(children: [
            for (var i = 0; i < games.length; i++) ...[
              if (i == 0 || games[i].date.year != games[i - 1].date.year)
                Container(
                  width: double.infinity,
                  color: chip,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  child: Text('${games[i].date.year}', style: TextStyle(fontSize: 11, color: mute)),
                ),
              MatchRow(g: games[i]),
            ],
          ]),
        ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text(t('آخر ${games.length < 50 ? games.length : 50} مواجهة حسب أرشيف ESPN، والمواسم القديمة ممكن تكون ناقصة.', 'Based on the ESPN archive; older seasons may be incomplete.'),
            textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: faint)),
      ),
    ]);
  }
}

// =====================================================================
// صفحة اللاعب (بروفايل كامل)
// =====================================================================
const athleteApi = 'https://site.web.api.espn.com/apis/common/v3/sports/soccer/athletes/';

void openPlayer(BuildContext context, dynamic athlete) {
  final id = '${athlete?['id'] ?? ''}';
  if (id.isEmpty || id == 'null') return;
  Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(id: id, name: '${athlete['displayName'] ?? ''}')));
}

class PlayerPage extends StatefulWidget {
  final String id, name;
  final dynamic matchEntry; // إذا جاي من تشكيلة مباراة
  final double? matchRating;
  final String? matchTitle;
  final Map<String, int>? matchMarks;
  PlayerPage({super.key, required this.id, required this.name, this.matchEntry, this.matchRating, this.matchTitle, this.matchMarks});
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  int tab = 0;
  dynamic info, stats, log;
  bool loading = true;

  bool get hasMatch => widget.matchEntry != null;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    await Future.wait([
      () async {
        try {
          info = (await getJson('$athleteApi${widget.id}'))['athlete'];
        } catch (_) {}
      }(),
      () async {
        try {
          stats = await getJson('$athleteApi${widget.id}/stats');
        } catch (_) {}
      }(),
      () async {
        try {
          log = await getJson('$athleteApi${widget.id}/gamelog');
        } catch (_) {}
      }(),
    ]);
    if (mounted) setState(() => loading = false);
  }

  String v(dynamic x) => x == null || '$x' == 'null' ? '' : '$x';

  @override
  Widget build(BuildContext context) {
    final a = info;
    final teamName = v(a?['team']?['displayName'] ?? a?['team']?['name']);
    final teamLogoUrl = (a?['team']?['logos'] as List?)?.isNotEmpty == true ? '${a['team']['logos'][0]['href']}' : v(a?['team']?['logo']);
    final pos = v(a?['position']?['displayName'] ?? a?['position']?['name']);
    final tabs = [
      if (hasMatch) t('بهذي المباراة', 'This match'),
      t('البروفايل', 'Profile'),
      t('الإحصائيات', 'Stats'),
      t('المباريات', 'Matches'),
    ];
    final k = hasMatch ? tab : tab + 1; // 0 مباراة، 1 بروفايل، 2 إحصائيات، 3 مباريات
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          FlagStrip(),
          Container(
            color: headerBg,
            padding: EdgeInsets.fromLTRB(4, 4, 16, 16),
            child: Column(children: [
              Row(children: [IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt))]),
              Row(children: [
                SizedBox(width: 12),
                playerPhoto({'id': widget.id, 'headshot': a?['headshot'] ?? widget.matchEntry?['athlete']?['headshot']}, 84, jersey: v(a?['jersey'] ?? widget.matchEntry?['jersey'])),
                SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(v(a?['displayName']).isEmpty ? widget.name : v(a?['displayName']), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3)),
                    if (teamName.isNotEmpty)
                      Row(children: [
                        logo(teamLogoUrl, 18),
                        SizedBox(width: 6),
                        Flexible(child: Text(teamName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: gray))),
                      ]),
                    Text([if (pos.isNotEmpty) pos, if (v(a?['jersey']).isNotEmpty) '#${a['jersey']}', if (v(a?['citizenship']).isNotEmpty) v(a?['citizenship'])].join(' · '),
                        style: TextStyle(fontSize: 12, color: mute)),
                  ]),
                ),
              ]),
            ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
            child: Row(children: [for (var i = 0; i < tabs.length; i++) underlineTab(tabs[i], tab == i, () => setState(() => tab = i), inset: 6)]),
          ),
          Expanded(
            child: loading && k != 0
                ? Center(child: CircularProgressIndicator(color: greenL))
                : ListView(padding: EdgeInsets.fromLTRB(0, 12, 0, 24), children: [
                    switch (k) {
                      0 => matchTab(),
                      1 => profileTab(),
                      2 => statsTab(),
                      _ => gamesTab(),
                    },
                  ]),
          ),
        ]),
      ),
    );
  }

  Widget infoRow(String l, String val) => val.isEmpty
      ? SizedBox()
      : Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Text(l, style: TextStyle(fontSize: 13, color: mute)),
            Spacer(),
            Flexible(child: Text(val, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          ]),
        );

  Widget matchTab() {
    final p = widget.matchEntry;
    final r = widget.matchRating;
    final mk = widget.matchMarks ?? {};
    final rows = <Widget>[];
    for (final s in (p['stats'] as List?) ?? []) {
      final l = (isEn ? playerStatNamesEn : playerStatNames)['${s['name']}'] ?? '${s['displayName'] ?? ''}';
      if (l.isEmpty) continue;
      final val = '${s['displayValue'] ?? s['value'] ?? ''}';
      rows.add(infoRow(l, val));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.matchTitle != null) Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 10), child: Text(widget.matchTitle!, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: mute))),
      boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.all(14),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          Column(children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: r == null ? chip2 : ratingColor(r), borderRadius: BorderRadius.circular(10)),
              child: Text(r == null ? '-' : r.toStringAsFixed(1), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
            SizedBox(height: 4),
            Text(t('التقييم (تقديري)', 'Rating (est.)'), style: TextStyle(fontSize: 11, color: mute)),
          ]),
          Column(children: [Text('${mk['g'] ?? 0}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)), Text(t('أهداف', 'Goals'), style: TextStyle(fontSize: 11, color: mute))]),
          Column(children: [
            Text(p['starter'] == true ? t('أساسي', 'Starter') : p['subbedIn'] == true ? t('بديل', 'Sub') : t('احتياط', 'Bench'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text(t('المشاركة', 'Role'), style: TextStyle(fontSize: 11, color: mute)),
          ]),
        ]),
      ),
      boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: rows.isEmpty ? emptyMsg(t('ماكو إحصائيات لهذا اللاعب بهذي المباراة لحد الآن.', 'No stats for this player in this match yet.')) : Column(children: rows),
      ),
    ]);
  }

  Widget profileTab() {
    final a = info;
    if (a == null) return emptyMsg(t('معلومات اللاعب غير متوفرة.', 'Player info not available.'));
    final summ = (a['statsSummary']?['statistics'] as List?) ?? [];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (summ.isNotEmpty) ...[
        sectionTitle(v(a['statsSummary']?['displayName']).isEmpty ? t('هذا الموسم', 'This season') : v(a['statsSummary']['displayName'])),
        boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Row(children: [
            for (final x in summ.take(4))
              Expanded(
                child: Column(children: [
                  Text(v(x['displayValue']), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: greenL)),
                  SizedBox(height: 2),
                  Text((isEn ? playerStatNamesEn : playerStatNames)['${x['name']}'] ?? (x['name'] == 'starts-subIns' ? t('أساسي (بديل)', 'Starts (sub)') : v(x['shortDisplayName'] ?? x['displayName'])),
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: mute)),
                ]),
              ),
          ]),
        ),
      ],
      sectionTitle(t('معلومات اللاعب', 'Player info')),
      boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(children: [
          infoRow(t('الاسم الكامل', 'Full name'), v(a['fullName'])),
          infoRow(t('العمر', 'Age'), v(a['age']).isEmpty ? '' : t('${a['age']} سنة', '${a['age']} yrs')),
          infoRow(t('تاريخ الميلاد', 'Date of birth'), v(a['displayDOB'])),
          infoRow(t('مكان الولادة', 'Birthplace'), v(a['displayBirthPlace'] ?? a['birthPlace']?['city'])),
          infoRow(t('الجنسية', 'Nationality'), v(a['citizenship'])),
          infoRow(t('المركز', 'Position'), v(a['position']?['displayName'] ?? a['position']?['name'])),
          infoRow(t('الرقم', 'Shirt'), v(a['jersey'])),
          infoRow(t('الطول', 'Height'), v(a['displayHeight'])),
          infoRow(t('الوزن', 'Weight'), v(a['displayWeight'])),
          infoRow(t('الفريق', 'Team'), v(a['team']?['displayName'] ?? a['team']?['name'])),
        ]),
      ),
    ]);
  }

  Widget statsTab() {
    final cats = (stats?['categories'] as List?) ?? [];
    if (cats.isEmpty) return emptyMsg(t('إحصائيات اللاعب غير متوفرة.', 'Stats not available.'));
    final out = <Widget>[];
    for (final c in cats) {
      final names = ((c['names'] as List?) ?? []).map((x) => '$x').toList();
      final dn = ((c['displayNames'] as List?) ?? []).map((x) => '$x').toList();
      for (final row in ((c['statistics'] as List?) ?? []).reversed) {
        final vals = ((row['stats'] as List?) ?? []).map((x) => '$x').toList();
        final season = v(row['season']?['displayName'] ?? row['season']?['year']);
        final lg = v(row['leagueSlug']);
        out.add(sectionTitle('$season${lg.isEmpty ? '' : ' · ${leagueName(lg)}'}'));
        out.add(boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: EdgeInsets.all(12),
          child: Wrap(runSpacing: 12, children: [
            for (var i = 0; i < vals.length && i < names.length; i++)
              SizedBox(
                width: (MediaQuery.of(context).size.width - 48) / 3,
                child: Column(children: [
                  Text(vals[i], style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  Text((isEn ? playerStatNamesEn : playerStatNames)[names[i]] ?? (names[i] == 'starts' ? t('أساسي', 'Starts') : (i < dn.length ? dn[i] : names[i])),
                      textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 11, color: mute)),
                ]),
              ),
          ]),
        ));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  Widget gamesTab() {
    final evs = (log?['events'] as Map?) ?? {};
    if (evs.isEmpty) return emptyMsg(t('ماكو مباريات مسجلة لهذا اللاعب.', 'No matches recorded.'));
    final labels = ((log?['labels'] as List?) ?? []).map((x) => '$x').toList();
    final statsBy = <String, List<String>>{};
    for (final st in ((log?['seasonTypes'] as List?) ?? [])) {
      for (final c in ((st['categories'] as List?) ?? [])) {
        for (final e in ((c['events'] as List?) ?? [])) {
          statsBy['${e['eventId']}'] = ((e['stats'] as List?) ?? []).map((x) => '$x').toList();
        }
      }
    }
    String stat(String id, String lab) {
      final i = labels.indexOf(lab);
      final s = statsBy[id];
      return (i < 0 || s == null || i >= s.length) ? '0' : s[i];
    }

    final ids = evs.keys.map((k) => '$k').toList()..sort((x, y) => '${evs[y]['gameDate']}'.compareTo('${evs[x]['gameDate']}'));
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(children: [
        for (final id in ids.take(40))
          Builder(builder: (_) {
            final e = evs[id];
            final d = parseZ(e['gameDate']);
            final g = stat(id, 'G'), as_ = stat(id, 'A');
            final opp = e['opponent'];
            return InkWell(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MatchPage(
                          game: lastFiveGame(e['team'], {
                            'id': id,
                            'atVs': e['atVs'],
                            'opponent': opp,
                            'opponentLogo': opp?['logo'],
                            'homeTeamScore': e['homeTeamScore'],
                            'awayTeamScore': e['awayTeamScore'],
                            'gameDate': e['gameDate'],
                            'leagueName': e['leagueName'],
                          })))),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
                child: Row(children: [
                  SizedBox(width: 44, child: Text(d == null ? '' : '${d.day}/${d.month}', style: TextStyle(fontSize: 11, color: mute))),
                  formChip(v(e['gameResult'])),
                  SizedBox(width: 8),
                  logo(v(opp?['logo']), 22),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${e['atVs'] == '@' ? t('خارج ضد', 'at') : t('ضد', 'vs')} ${v(opp?['displayName'])}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13)),
                      Text(v(e['leagueShortName'] ?? e['leagueName']), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: mute)),
                    ]),
                  ),
                  if (g != '0') Padding(padding: EdgeInsets.symmetric(horizontal: 3), child: Text('⚽$g', style: TextStyle(fontSize: 12))),
                  if (as_ != '0') Padding(padding: EdgeInsets.symmetric(horizontal: 3), child: Text('🅰️$as_', style: TextStyle(fontSize: 12))),
                  SizedBox(width: 6),
                  Text(v(e['score']), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
              ),
            );
          }),
      ]),
    );
  }
}

// =====================================================================
// الإحصائيات
// =====================================================================
class StatsScreen extends StatefulWidget {
  StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  static const ids = ['esp.1', 'eng.1', 'ita.1', 'ger.1', 'fra.1', 'uefa.champions', 'ksa.1'];
  String league = 'esp.1';
  final Map<String, dynamic> stats = {}, tables = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    final l = league;
    if (stats.containsKey(l)) {
      setState(() => loading = false);
      return;
    }
    setState(() => loading = true);
    try {
      stats[l] = await getJson('$api$l/statistics');
    } catch (_) {
      stats[l] = null;
    }
    try {
      tables[l] = await getJson('https://site.api.espn.com/apis/v2/sports/soccer/$l/standings');
    } catch (_) {
      tables[l] = null;
    }
    if (mounted && l == league) setState(() => loading = false);
  }

  List leadersOf(String name) {
    for (final x in (stats[league]?['stats'] as List? ?? [])) {
      if (x['name'] == name) return (x['leaders'] as List?) ?? [];
    }
    return [];
  }

  List entries() {
    final st = tables[league];
    final ch = st?['children'] as List?;
    final g = (ch != null && ch.isNotEmpty) ? ch.first : st;
    return ((g?['standings']?['entries'] as List?) ?? []).toList();
  }

  num statNum(dynamic en, String k) {
    for (final x in (en['stats'] as List? ?? [])) {
      if (x['name'] == k) return (x['value'] is num) ? x['value'] as num : num.tryParse('${x['displayValue']}') ?? 0;
    }
    return 0;
  }

  String teamOf(dynamic en) {
    final tm = en['team'];
    return tm is Map ? '${tm['shortDisplayName'] ?? tm['displayName'] ?? ''}' : '$tm';
  }

  String? teamLogoOf(dynamic en) {
    final tm = en['team'];
    return tm is Map && (tm['logos'] as List?)?.isNotEmpty == true ? '${tm['logos'][0]['href']}' : null;
  }

  Widget header(String title, String more, VoidCallback onMore) => Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 6, 4),
        child: Row(children: [
          Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
          TextButton(onPressed: onMore, style: TextButton.styleFrom(foregroundColor: greenL, visualDensity: VisualDensity.compact), child: Text(more, style: TextStyle(fontSize: 12))),
        ]),
      );

  Widget rankBox(int r) => SizedBox(width: 22, child: Text('$r', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: r == 1 ? greenL : mute, fontWeight: r == 1 ? FontWeight.w600 : FontWeight.w400)));

  Widget valueChip(String v, String unit, {bool first = false}) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: first ? greenL : txt, height: 1.1)),
        Text(unit, style: TextStyle(fontSize: 10, color: mute)),
      ]);

  Widget playersCard(String title, String unit, List ls) {
    if (ls.isEmpty) return SizedBox();
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(children: [
        header(title, t('عرض الكل', 'See all'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league, initialTab: 2)))),
        for (var i = 0; i < ls.length && i < 5; i++)
          InkWell(
           onTap: () => openPlayer(context, ls[i]['athlete']),
           child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              rankBox(i + 1),
              SizedBox(width: 8),
              logo((ls[i]['athlete']?['team']?['logos'] as List?)?.isNotEmpty == true ? '${ls[i]['athlete']['team']['logos'][0]['href']}' : null, 30,
                  fallback: '${ls[i]['athlete']?['displayName'] ?? ' '}'.substring(0, 1)),
              SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${ls[i]['athlete']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14)),
                  Text('${ls[i]['athlete']?['team']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: mute)),
                ]),
              ),
              valueChip('${(ls[i]['value'] is num) ? (ls[i]['value'] as num).toInt() : ls[i]['value']}', unit, first: i == 0),
            ]),
           ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ents = entries();
    final byGoals = [...ents]..sort((a, b) => statNum(b, 'pointsFor').compareTo(statNum(a, 'pointsFor')));
    final maxG = byGoals.isEmpty ? 1 : (statNum(byGoals.first, 'pointsFor') == 0 ? 1 : statNum(byGoals.first, 'pointsFor'));
    final byRank = [...ents]..sort((a, b) => statNum(a, 'rank').compareTo(statNum(b, 'rank')));
    final season = '${stats[league]?['season']?['displayName'] ?? tables[league]?['seasons']?[0]?['displayName'] ?? ''}';
    final scorers = leadersOf('goalsLeaders'), assists = leadersOf('assistsLeaders');
    return Column(children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(t('الإحصائيات', 'Stats'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
          SizedBox(width: 10),
          if (season.isNotEmpty && season != 'null') Padding(padding: EdgeInsets.only(bottom: 4), child: Text(season, style: TextStyle(fontSize: 12, color: mute))),
        ]),
      ),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4), children: [
          for (final id in ids)
            pillButton(leagueName(id), selected: league == id, onTap: () {
              league = id;
              fetch();
            }),
        ]),
      ),
      Expanded(
        child: loading
            ? Center(child: CircularProgressIndicator(color: greenL))
            : ListView(padding: EdgeInsets.only(top: 8, bottom: 16), children: [
                if (scorers.isEmpty && assists.isEmpty && ents.isEmpty) emptyMsg(t('الإحصائيات غير متوفرة لهذي البطولة.', 'Stats not available for this league.')),
                playersCard(t('الهدافون', 'Top scorers'), t('هدف', 'goals'), scorers),
                playersCard(t('صناع الأهداف', 'Top assists'), t('صناعة', 'assists'), assists),
                if (byGoals.isNotEmpty)
                  boxCard(
                    margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(children: [
                      header(t('أكثر الفرق تسجيلاً', 'Most goals scored'), t('عرض الكل', 'See all'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league)))),
                      for (var i = 0; i < byGoals.length && i < 5; i++)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
                          child: Row(children: [
                            rankBox(i + 1),
                            SizedBox(width: 8),
                            logo(teamLogoOf(byGoals[i]), 26),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(teamOf(byGoals[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14)),
                                SizedBox(height: 5),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: statNum(byGoals[i], 'pointsFor') / maxG,
                                    minHeight: 5,
                                    backgroundColor: chip2,
                                    color: i == 0 ? greenL : green,
                                  ),
                                ),
                              ]),
                            ),
                            SizedBox(width: 12),
                            Text('${statNum(byGoals[i], 'pointsFor').toInt()}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: i == 0 ? greenL : txt)),
                          ]),
                        ),
                    ]),
                  ),
                if (byRank.isNotEmpty)
                  boxCard(
                    margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(children: [
                      header(t('الترتيب', 'Table'), t('الترتيب الكامل', 'Full table'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league)))),
                      for (var i = 0; i < byRank.length && i < 4; i++)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(border: Border(top: BorderSide(color: divider))),
                          child: Row(children: [
                            rankBox(i + 1),
                            SizedBox(width: 8),
                            logo(teamLogoOf(byRank[i]), 26),
                            SizedBox(width: 10),
                            Expanded(child: Text(teamOf(byRank[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14))),
                            Text('${t('لعب', 'P')} ${statNum(byRank[i], 'gamesPlayed').toInt()}', style: TextStyle(fontSize: 12, color: mute)),
                            SizedBox(width: 14),
                            valueChip('${statNum(byRank[i], 'points').toInt()}', t('نقطة', 'pts'), first: i == 0),
                          ]),
                        ),
                    ]),
                  ),
              ]),
      ),
    ]);
  }
}

// =====================================================================
// صفحة المباراة
// =====================================================================
class MatchPage extends StatefulWidget {
  final Game game;
  MatchPage({super.key, required this.game});
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  dynamic sm; // summary
  bool loading = true;
  String tab = 'events';
  int side = 0;
  Timer? timer;

  Game get m => widget.game;
  String get homeId => m.homeId;
  String? weather; // مثل: 14°C ☁️
  bool _wTried = false;

  Future<void> loadWeather() async {
    if (_wTried) return;
    final city = '${sm?['gameInfo']?['venue']?['address']?['city'] ?? ''}';
    if (city.isEmpty || city == 'null') return;
    _wTried = true;
    try {
      final g = await getJson('https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(city.split(',').first.trim())}&count=1&language=en');
      final r = (g['results'] as List?)?.isNotEmpty == true ? g['results'][0] : null;
      if (r == null) return;
      final ko = (DateTime.tryParse('${m.e['date']}') ?? DateTime.now()).toUtc();
      final day = '${ko.year}-${two(ko.month)}-${two(ko.day)}';
      final old = DateTime.now().toUtc().difference(ko).inDays > 80;
      final base = old ? 'https://archive-api.open-meteo.com/v1/archive' : 'https://api.open-meteo.com/v1/forecast';
      final w = await getJson('$base?latitude=${r['latitude']}&longitude=${r['longitude']}&hourly=temperature_2m,weather_code&start_date=$day&end_date=$day&timezone=UTC');
      final times = (w['hourly']?['time'] as List?) ?? [];
      final temps = (w['hourly']?['temperature_2m'] as List?) ?? [];
      final codes = (w['hourly']?['weather_code'] as List?) ?? [];
      final i = times.indexWhere((x) => '$x'.startsWith('${day}T${two(ko.hour)}'));
      if (i < 0 || i >= temps.length || temps[i] == null) return;
      final c = i < codes.length && codes[i] is num ? (codes[i] as num).toInt() : -1;
      final ic = c == 0 ? '☀️' : c <= 3 ? '⛅' : c <= 48 ? '🌫️' : c <= 67 ? '🌧️' : c <= 77 ? '❄️' : c <= 82 ? '🌦️' : c >= 95 ? '⛈️' : '☁️';
      if (mounted) setState(() => weather = '${(temps[i] as num).round()}°C $ic');
    } catch (_) {}
  }

  void alertSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, ss) {
        final on = store.matchAlerts[m.id];
        void set(List<String>? v) {
          store.setMatchAlerts(m.id, v);
          ss(() {});
        }

        Widget k(IconData i, String key, String l) => settingsSwitch(i, l, on?.contains(key) ?? false, (v) {
              final cur = on ?? <String>[];
              set(v ? [...cur.where((x) => x != key), key] : cur.where((x) => x != key).toList());
            });
        return Directionality(
          textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
          child: SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: EdgeInsets.all(14), child: Text('${m.homeName} - ${m.awayName}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
              settingsSwitch(Icons.notifications_active_outlined, t('تنبيهات هذي المباراة', 'Alerts for this match'), on != null,
                  (v) => set(v ? ['goal', 'lineup', 'pen', 'red', 'kick', 'half', 'end'] : null)),
              k(Icons.sports_soccer, 'goal', t('الأهداف', 'Goals')),
              k(Icons.groups_outlined, 'lineup', t('نزول التشكيلة الرسمية', 'Official line-ups')),
              k(Icons.adjust, 'pen', t('ركلة جزاء', 'Penalty')),
              k(Icons.style_outlined, 'red', t('بطاقة حمراء', 'Red card')),
              k(Icons.play_circle_outline, 'kick', t('بداية المباراة', 'Kick-off')),
              k(Icons.timelapse, 'half', t('الاستراحة', 'Half-time')),
              k(Icons.flag_outlined, 'end', t('نهاية المباراة', 'Full-time')),
              SizedBox(height: 8),
            ]),
          ),
        );
      }),
    );
  }

  // ----- متتبع المباراة المباشر (آخر حدث على الملعب) -----
  Map<String, dynamic>? lastPlay() {
    final cs = (sm?['commentary'] as List?) ?? [];
    if (cs.isEmpty) return null;
    dynamic c = cs.last;
    var best = -1;
    for (final x in cs) {
      final q = int.tryParse('${x['sequence'] ?? ''}') ?? -1;
      if (q >= best) {
        best = q;
        c = x;
      }
    }
    final text = '${c['text'] ?? ''}';
    final type = '${c['play']?['type']?['text'] ?? text.split(RegExp(r'[,.!]')).first}';
    final side = sideOf(c['play']?['team'], text);
    return {'type': type, 'text': text, 'home': side, 'min': '${c['time']?['displayValue'] ?? ''}', 'seq': best};
  }

  // true = صاحب الأرض، false = الضيف، null = ما معروف
  bool? sideOf(dynamic team, String text) {
    final tid = team is Map ? '${team['id'] ?? ''}' : '';
    if (tid.isNotEmpty && tid != 'null') return tid == homeId;
    final tn = team is Map ? '${team['displayName'] ?? ''}'.toLowerCase() : '';
    List<String> names(dynamic tm) => [
          '${tm['team']?['displayName'] ?? ''}',
          '${tm['team']?['shortDisplayName'] ?? ''}',
          '${tm['team']?['name'] ?? ''}',
        ].map((x) => x.toLowerCase()).where((x) => x.isNotEmpty && x != 'null').toList();
    final hn = names(m.home), an = names(m.away);
    final src = tn.isNotEmpty ? tn : text.toLowerCase();
    var hi = 1 << 30, ai = 1 << 30;
    for (final x in hn) {
      final i = src.indexOf(x);
      if (i >= 0 && i < hi) hi = i;
    }
    for (final x in an) {
      final i = src.indexOf(x);
      if (i >= 0 && i < ai) ai = i;
    }
    if (hi == 1 << 30 && ai == 1 << 30) return null;
    return hi <= ai;
  }

  static const playNames = {
    'corner': ['ركنية', 'Corner'],
    'throw': ['رمية تماس', 'Throw-in'],
    'goal kick': ['ركلة مرمى', 'Goal kick'],
    'foul': ['خطأ', 'Foul'],
    'free kick': ['ركلة حرة', 'Free kick'],
    'offside': ['تسلل', 'Offside'],
    'attempt': ['محاولة على المرمى', 'Attempt'],
    'shot': ['تسديدة', 'Shot'],
    'save': ['تصدي', 'Save'],
    'goal': ['هدف!', 'Goal!'],
    'substitution': ['تبديل', 'Substitution'],
    'yellow': ['بطاقة صفراء', 'Yellow card'],
    'red': ['بطاقة حمراء', 'Red card'],
    'penalty': ['ركلة جزاء', 'Penalty'],
    'hand': ['لمسة يد', 'Handball'],
    'kick off': ['ضربة البداية', 'Kick-off'],
    'delay': ['توقف اللعب', 'Delay'],
  };

  Widget trackerCard() {
    if (state != 'in') return SizedBox();
    final ev = lastPlay();
    final lt = '${ev?['type'] ?? ''} ${ev?['text'] ?? ''}'.toLowerCase();
    String label = '';
    for (final e in playNames.entries) {
      if (lt.contains(e.key)) {
        label = isEn ? e.value[1] : e.value[0];
        break;
      }
    }
    if (label.isEmpty) label = '${ev?['type'] ?? ''}';
    final home = ev?['home'] as bool?;
    double att(double x) => home == false ? 1 - x : x;
    final seq = (ev?['seq'] as int?) ?? 0;
    final side = seq.isEven ? .04 : .96;
    double l = .5, w = .5;
    if (lt.contains('corner')) {
      l = att(.985);
      w = side;
    } else if (lt.contains('throw')) {
      l = att(.6);
      w = side < .5 ? .01 : .99;
    } else if (lt.contains('goal kick')) {
      l = att(.05);
    } else if (lt.contains('offside')) {
      l = att(.78);
      w = .4;
    } else if (lt.contains('foul') || lt.contains('free kick')) {
      l = att(.64);
      w = .38;
    } else if (lt.contains('goal!') || lt.startsWith('goal')) {
      l = att(.995);
    } else if (lt.contains('penalty')) {
      l = att(.895);
    } else if (lt.contains('attempt') || lt.contains('shot') || lt.contains('save') || lt.contains('blocked')) {
      l = att(.88);
      w = .46;
    }
    final teamName_ = home == null ? '' : home ? m.homeName : m.awayName;
    final bubble = home == null ? Color(0xFF455A64) : home ? Color(0xFF2E7D32) : Color(0xFFE5484D);
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(children: [
        Padding(
          padding: EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(children: [
            Text(t('متتبع المباراة المباشر', 'Live match tracker'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            Spacer(),
            Icon(Icons.timer_outlined, size: 16, color: mute),
            SizedBox(width: 4),
            Text(clockText(), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: liveT, fontFeatures: [FontFeature.tabularFigures()])),
          ]),
        ),
        SizedBox(
          height: 190,
          child: LayoutBuilder(builder: (c, cons) {
            final size = Size(cons.maxWidth, 190);
            final o = Pitch3D.proj(l, w, size, horizontal: true);
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: CustomPaint(painter: Pitch3D(horizontal: true))),
              Positioned.fill(child: Center(child: Opacity(opacity: .22, child: appLogo(70)))),
              // أسماء الفريقين على جهة مرماهم
              Positioned(left: 14, bottom: 8, child: Text(m.homeName, style: TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600))),
              Positioned(right: 14, bottom: 8, child: Text(m.awayName, style: TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600))),
              AnimatedPositioned(
                duration: Duration(milliseconds: 700),
                curve: Curves.easeOut,
                left: o.dx - 9,
                top: o.dy - 9,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 4)]),
                  child: Icon(Icons.sports_soccer, size: 16, color: Colors.black87),
                ),
              ),
              if (ev != null)
                AnimatedPositioned(
                  duration: Duration(milliseconds: 700),
                  curve: Curves.easeOut,
                  left: (o.dx - 70).clamp(4.0, size.width - 144).toDouble(),
                  top: (o.dy - 58).clamp(2.0, size.height - 50).toDouble(),
                  child: Container(
                    width: 140,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 6)]),
                    clipBehavior: Clip.antiAlias,
                    child: Column(children: [
                      if (teamName_.isNotEmpty)
                        Container(
                          width: double.infinity,
                          color: bubble,
                          padding: EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                          child: Text(teamName_, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      Container(
                        width: double.infinity,
                        color: Color(0xE6202523),
                        padding: EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                        child: Text('$label · ${ev['min']}', textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.white)),
                      ),
                    ]),
                  ),
                ),
            ]);
          }),
        ),
      ]),
    );
  }

  String clockText() {
    final st = comp?['status'] ?? m.e['status'];
    if ('${st?['type']?['name']}' == 'STATUS_HALFTIME') return t('استراحة', 'HT');
    final period = int.tryParse('${st?['period'] ?? 1}') ?? 1;
    final now = _clockSec + DateTime.now().difference(_clockAt).inMilliseconds / 1000;
    final cap = period <= 1 ? 2700.0 : period == 2 ? 5400.0 : period == 3 ? 6300.0 : 7200.0;
    String f(double x) => '${two(x ~/ 60)}:${two(x.toInt() % 60)}';
    return now <= cap ? f(now) : '${f(cap)} +${f(now - cap)}';
  }

  // ----- الساعة الحية -----
  Timer? _tick1;
  double _clockSec = 0;
  DateTime _clockAt = DateTime.now();

  void syncClock() {
    final st = comp?['status'] ?? m.e['status'];
    final c = st?['clock'];
    var sec = c is num ? c.toDouble() : double.tryParse('$c') ?? 0;
    if (sec <= 0) {
      final mm = RegExp(r'(\d+)').allMatches('${st?['displayClock'] ?? ''}').map((x) => int.parse(x.group(1)!)).toList();
      if (mm.isNotEmpty) sec = (mm.first + (mm.length > 1 ? mm[1] : 0)) * 60.0;
    }
    _clockSec = sec;
    _clockAt = DateTime.now();
    _tick1 ??= Timer.periodic(Duration(seconds: 1), (_) {
      if (mounted && state == 'in') setState(() {});
    });
  }

  Widget liveClockWidget() {
    final st = comp?['status'] ?? m.e['status'];
    final half = '${st?['type']?['name']}' == 'STATUS_HALFTIME';
    final period = int.tryParse('${st?['period'] ?? 1}') ?? 1;
    if (half) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(color: Color(0xFF3A1519), borderRadius: BorderRadius.circular(10)),
        child: Text(t('استراحة', 'HT'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFFF8A91))),
      );
    }
    final now = _clockSec + DateTime.now().difference(_clockAt).inMilliseconds / 1000;
    final cap = period <= 1 ? 2700.0 : period == 2 ? 5400.0 : period == 3 ? 6300.0 : 7200.0;
    final main = now < cap ? now : cap;
    final extra = now - cap;
    String f(double x) => '${two(x ~/ 60)}:${two(x.toInt() % 60)}';
    return Column(children: [
      Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(color: Color(0xFF3A1519), borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          liveDot(s: 6),
          SizedBox(width: 6),
          Text(f(main), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFFF8A91), fontFeatures: [FontFeature.tabularFigures()])),
        ]),
      ),
      if (extra > 0)
        Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('+${f(extra)}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: yellowCard, fontFeatures: [FontFeature.tabularFigures()])),
        ),
    ]);
  }

  void shareMatch() {
    final st = state == 'pre' ? '${wd(m.date)} ${dm(m.date)} · ${hm(m.date)}' : state == 'in' ? clock : t('انتهت', 'Full-time');
    final score = state == 'pre' ? 'vs' : '${scoreOf('home')} - ${scoreOf('away')}';
    final text = '⚽ ${m.homeName} $score ${m.awayName}\n${m.leagueName_} · $st\n\n${t('تابعها على تطبيق هدف', 'Follow it on the Hadaf app')} 📲';
    try {
      Share.share(text);
    } catch (_) {
      Clipboard.setData(ClipboardData(text: text));
      toast(t('انتسخت تفاصيل المباراة', 'Match details copied'));
    }
  }

  Future<void> openMap() async {
    final v = sm?['gameInfo']?['venue'];
    final q = [v?['fullName'] ?? m.venue, v?['address']?['city'], v?['address']?['country']].where((x) => x != null && '$x'.isNotEmpty && '$x' != 'null').join(', ');
    if (q.isEmpty) return;
    try {
      await launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(q)}'), mode: LaunchMode.externalApplication);
    } catch (_) {
      toast(t('ما كدرت أفتح الخريطة', 'Could not open maps'));
    }
  }

  @override
  void initState() {
    super.initState();
    fetch();
    if (m.isLive) timer = Timer.periodic(Duration(seconds: 30), (_) => fetch());
    store.addListener(_r);
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    _tick1?.cancel();
    store.removeListener(_r);
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      sm = await getJson('$api${m.leagueId}/summary?event=${m.id}');
    } catch (_) {
      try {
        sm = await getJson('${api}all/summary?event=${m.id}');
      } catch (_) {}
    }
    loadWeather();
    syncClock();
    if (mounted) setState(() => loading = false);
  }

  Widget safe(Widget Function() b) {
    try {
      return b();
    } catch (e) {
      return emptyMsg('${t('صار خطأ بعرض هذا القسم:', 'Error showing this section:')}\n$e');
    }
  }

  // ----- حالة حية من الملخص -----
  dynamic get comp {
    final c = sm?['header']?['competitions'];
    return (c is List && c.isNotEmpty) ? c.first : null;
  }

  String scoreOf(String s) {
    final cs = comp?['competitors'];
    if (cs is List) {
      for (final tm in cs) {
        if (tm['homeAway'] == s) return '${tm['score'] ?? ''}';
      }
    }
    return s == 'home' ? '${m.home['score']}' : '${m.away['score']}';
  }

  String get state => '${comp?['status']?['type']?['state'] ?? m.state}';
  String get clock {
    final st = comp?['status'] ?? m.e['status'];
    if ('${st?['type']?['name']}' == 'STATUS_HALFTIME') return t('استراحة', 'HT');
    return '${st?['displayClock'] ?? ''}';
  }

  List get keyEvents {
    final k = sm?['keyEvents'];
    if (k is List && k.isNotEmpty) return k;
    return (m.c['details'] as List?) ?? [];
  }

  List<String> names(dynamic e) => (((e['participants'] as List?) ?? (e['athletesInvolved'] as List?) ?? []))
      .map((x) => '${x['athlete']?['displayName'] ?? x['displayName'] ?? ''}')
      .where((s) => s.isNotEmpty)
      .toList();

  String scorersFor(String teamId) {
    final out = <String, List<String>>{};
    for (final e in keyEvents) {
      if (e['scoringPlay'] != true || '${e['team']?['id']}' != teamId) continue;
      final n = names(e);
      final who = n.isEmpty ? t('هدف', 'Goal') : lastName(n.first);
      var c = '${e['clock']?['displayValue'] ?? ''}';
      final tm = '${e['type']?['text'] ?? ''}'.toLowerCase();
      if (e['penaltyKick'] == true || tm.contains('penalty')) c += t(' ج', ' pen');
      if (e['ownGoal'] == true || tm.contains('own')) c += t(' ذ', ' og');
      out.putIfAbsent(who, () => []).add(c);
    }
    return out.entries.map((e) => '${e.key} ${e.value.join(' ، ')}').join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final fav = store.isFav('M:${m.id}');
    final round = '${comp?['series']?['summary'] ?? sm?['header']?['week'] ?? ''}';
    final sub = [if (round.isNotEmpty && round != 'null') t('الجولة $round', 'Round $round')].join(' · ');
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          FlagStrip(),
          Container(
            color: headerBg,
            padding: EdgeInsets.fromLTRB(8, 0, 8, 14),
            child: Column(children: [
              SizedBox(
                height: 52,
                child: Row(children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
                  IconButton(tooltip: t('مشاركة', 'Share'), onPressed: shareMatch, icon: Icon(Icons.share_outlined, color: greenL, size: 22)),
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(m.leagueName_, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25)),
                      if (sub.isNotEmpty) Text(sub, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: mute, height: 1.25)),
                    ]),
                  ),
                  IconButton(
                    tooltip: t('تنبيهات المباراة', 'Match alerts'),
                    onPressed: alertSheet,
                    icon: Icon(store.matchAlerts.containsKey(m.id) ? Icons.notifications_active : Icons.notifications_none, color: greenL),
                  ),
                  IconButton(
                    tooltip: t('المفضلة', 'Favourite'),
                    onPressed: () => store.toggle('M:${m.id}'),
                    icon: Icon(fav ? icStarOn : icStar, color: greenL),
                  ),
                ]),
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: teamHead(m.home)),
                SizedBox(
                  width: 130,
                  child: Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Column(children: [
                      if (state == 'pre')
                        Text(hm(m.date), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1))
                      else
                        ScoreText(scoreOf('home'), scoreOf('away'), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, height: 1)),
                      SizedBox(height: 8),
                      if (state == 'in') liveClockWidget()
                      else
                        Text(state == 'pre' ? '${wd(m.date)} ${dm(m.date)}' : t('انتهت', 'Full-time'), style: TextStyle(fontSize: 12, color: mute)),
                    ]),
                  ),
                ),
                Expanded(child: teamHead(m.away)),
              ]),
            ]),
          ),
          // التبويبات
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF222826)))),
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              for (final tm in [
                ['events', t('الأحداث', 'Events')],
                ['stats', t('الإحصائيات', 'Stats')],
                ['lineup', t('التشكيلة', 'Lineups')],
                ['h2h', t('المواجهات', 'H2H')],
                ['comm', t('التعليق', 'Commentary')],
              ])
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => tab = tm[0]),
                    child: SizedBox(
                      height: 46,
                      child: Stack(alignment: Alignment.center, children: [
                        FittedBox(
                          child: Text(tm[1], style: TextStyle(fontSize: 14, fontWeight: tab == tm[0] ? FontWeight.w500 : FontWeight.w600, color: tab == tm[0] ? greenL : mute)),
                        ),
                        if (tab == tm[0])
                          Positioned(
                            bottom: 0,
                            left: 14,
                            right: 14,
                            child: SizedBox(height: 3, child: DecoratedBox(decoration: BoxDecoration(color: greenL, borderRadius: BorderRadius.vertical(top: Radius.circular(3))))),
                          ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator(color: greenL))
                : RefreshIndicator(
                    color: greenL,
                    onRefresh: fetch,
                    child: ListView(padding: EdgeInsets.fromLTRB(0, 8, 0, 20), children: [
                      safe(() => switch (tab) {
                            'stats' => stats(),
                            'lineup' => lineup(),
                            'h2h' => h2h(),
                            'comm' => commentary(),
                            _ => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [trackerCard(), oddsCard(), events()]),
                          }),
                    ]),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget teamHead(dynamic tm) {
    final id = '${tm['team']?['id']}';
    final f = store.isFav(id);
    final sc = loading ? '' : scorersFor(id);
    return Column(children: [
      GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: id, leagueId: m.leagueId, name: teamName(tm), logoUrl: '${tm['team']?['logo'] ?? ''}'))),
        onLongPress: () => store.toggle(id, team: tm['team']),
        child: teamLogo(tm, 46),
      ),
      SizedBox(height: 6),
      GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamPage(id: id, leagueId: m.leagueId, name: teamName(tm), logoUrl: '${tm['team']?['logo'] ?? ''}'))),
        child: Text(teamName(tm), textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.3)),
      ),
      if (sc.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text(sc, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: mute, height: 1.5)),
        ),
      SizedBox(height: 6),
      GestureDetector(
        onTap: () => store.toggle(id, team: tm['team']),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: f ? green : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: f ? green : greenBorder),
          ),
          child: Text(f ? t('متابَع', 'Following') : t('متابعة', 'Follow'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: f ? Colors.white : greenL)),
        ),
      ),
    ]);
  }

  // ----- الأحداث (مثل 365: خط زمني بالنص) -----
  static int minuteKey(String clk) {
    final ms = RegExp(r'(\d+)').allMatches(clk).map((x) => int.parse(x.group(1)!)).toList();
    if (ms.isEmpty) return 0;
    return ms.first * 100 + (ms.length > 1 ? ms[1] : 0);
  }

  // نجمع الأحداث من keyEvents ومن التعليق (العارضة، الإصابات، الأهداف الملغاة)
  List<Map<String, dynamic>> allEvents() {
    final out = <Map<String, dynamic>>[];
    var hasDisallowed = false, hasPenMiss = false;
    for (final e in keyEvents) {
      final team = e['team'];
      final type = '${e['type']?['text'] ?? ''}';
      final lt = type.toLowerCase();
      final clk = '${e['clock']?['displayValue'] ?? ''}';
      final ps = ((e['participants'] as List?) ?? (e['athletesInvolved'] as List?) ?? []);
      final ath = ps.map((x) => x['athlete'] ?? x).toList();
      String nm(int i) => i < ath.length ? '${ath[i]?['displayName'] ?? ''}' : '';
      final Map<String, dynamic> base = {'clk': clk, 'key': minuteKey(clk), 'home': team is Map ? '${team['id']}' == homeId : null, 'a': nm(0), 'b': nm(1), 'aAth': ath.isNotEmpty ? ath[0] : null, 'bAth': ath.length > 1 ? ath[1] : null};
      if (team is! Map) {
        out.add({...base, 'kind': 'period', 'label': isEn ? type : (eventNames[type] ?? type)});
      } else if (lt.contains('disallowed') || lt.contains('no goal') || lt.contains('var')) {
        hasDisallowed = true;
        out.add({...base, 'kind': 'disallowed'});
      } else if (e['scoringPlay'] == true) {
        final pen = e['penaltyKick'] == true || lt.contains('penalty');
        final og = e['ownGoal'] == true || lt.contains('own');
        out.add({...base, 'kind': 'goal', 'pen': pen, 'og': og});
      } else if (lt.contains('penalty') && (lt.contains('miss') || lt.contains('saved'))) {
        hasPenMiss = true;
        out.add({...base, 'kind': 'penmiss', 'saved': lt.contains('saved')});
      } else if (lt.contains('substitution') || e['substitution'] == true) {
        out.add({...base, 'kind': 'sub'});
      } else if (lt.contains('yellow') && lt.contains('red')) {
        out.add({...base, 'kind': 'yellowred'});
      } else if (lt.contains('red') || e['redCard'] == true) {
        out.add({...base, 'kind': 'red'});
      } else if (lt.contains('yellow') || e['yellowCard'] == true) {
        out.add({...base, 'kind': 'yellow'});
      } else {
        out.add({...base, 'kind': 'other', 'label': type});
      }
    }
    // من التعليق
    final nameTeam = RegExp(r"([A-ZÀ-Ýa-zà-ÿ][\w\.\'\- ]*?) \(([^)]+)\)");
    for (final c in ((sm?['commentary'] as List?) ?? [])) {
      final text = '${c['text'] ?? ''}';
      final lt = text.toLowerCase();
      final clk = '${c['time']?['displayValue'] ?? ''}';
      final mt = nameTeam.firstMatch(text);
      final who = mt?.group(1)?.trim() ?? '';
      final side = sideOf(c['play']?['team'], mt?.group(2) ?? text);
      final Map<String, dynamic> base = {'clk': clk, 'key': minuteKey(clk), 'home': side, 'a': who, 'b': ''};
      final ww = RegExp(r'hits the (bar|crossbar|left post|right post|post)').firstMatch(lt);
      if (ww != null) {
        out.add({...base, 'kind': 'woodwork', 'bar': ww.group(1)!.contains('bar')});
      } else if (lt.contains('because of an injury')) {
        final n = RegExp(r'injury\s+(.+?)\s*\(').firstMatch(text)?.group(1) ?? who;
        out.add({...base, 'kind': 'injury', 'a': n});
      } else if (!hasDisallowed && (lt.contains('no goal') || lt.contains('goal disallowed') || lt.contains('goal cancelled'))) {
        out.add({...base, 'kind': 'disallowed'});
      } else if (!hasPenMiss && (lt.startsWith('penalty missed') || lt.startsWith('penalty saved'))) {
        out.add({...base, 'kind': 'penmiss', 'saved': lt.startsWith('penalty saved')});
      }
    }
    out.sort((x, y) => (y['key'] as int).compareTo(x['key'] as int));
    return out;
  }

  Widget cardBox(Color c, {double w = 12, double h = 16}) => Container(width: w, height: h, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2.5)));

  Widget evIcon(Map<String, dynamic> e) {
    switch (e['kind']) {
      case 'goal':
        return Stack(clipBehavior: Clip.none, children: [
          Icon(Icons.sports_soccer, size: 20, color: e['og'] == true ? liveT : txt),
          if (e['pen'] == true)
            Positioned(right: -6, bottom: -4, child: Container(padding: EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: greenL, borderRadius: BorderRadius.circular(3)), child: Text('P', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.black)))),
        ]);
      case 'disallowed':
        return Stack(alignment: Alignment.center, children: [Icon(Icons.sports_soccer, size: 20, color: mute), Icon(Icons.block, size: 22, color: live)]);
      case 'penmiss':
        return Stack(alignment: Alignment.center, children: [Icon(Icons.sports_soccer, size: 18, color: mute), Positioned(right: 0, bottom: 0, child: Icon(Icons.close, size: 12, color: live))]);
      case 'sub':
        return Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.arrow_upward, size: 15, color: Color(0xFF4CD964)), Icon(Icons.arrow_downward, size: 15, color: live)]);
      case 'yellow':
        return cardBox(yellowCard);
      case 'red':
        return cardBox(live);
      case 'yellowred':
        return SizedBox(width: 18, height: 18, child: Stack(children: [Positioned(left: 0, top: 0, child: cardBox(yellowCard, w: 11, h: 15)), Positioned(right: 0, bottom: 0, child: cardBox(live, w: 11, h: 15))]));
      case 'injury':
        return Container(width: 18, height: 18, decoration: BoxDecoration(color: live, borderRadius: BorderRadius.circular(4)), child: Icon(Icons.add, size: 16, color: Colors.white));
      case 'woodwork':
        return SizedBox(
          width: 22,
          height: 20,
          child: Stack(children: [
            Positioned(left: 0, right: 0, top: 2, child: Container(height: 3, color: gray)),
            Positioned(left: 1, top: 2, bottom: 0, child: Container(width: 3, color: gray)),
            Positioned(right: 1, top: 2, bottom: 0, child: Container(width: 3, color: gray)),
            Positioned(left: 7, top: 6, child: Icon(Icons.sports_soccer, size: 10, color: txt)),
          ]),
        );
      default:
        return Icon(Icons.circle, size: 8, color: mute);
    }
  }

  List<Widget> evTexts(Map<String, dynamic> e, CrossAxisAlignment al) {
    TextAlign ta = al == CrossAxisAlignment.end ? TextAlign.end : TextAlign.start;
    Widget name(String s, dynamic ath, {Color? c, FontWeight fw = FontWeight.w600}) => GestureDetector(
          onTap: ath == null ? null : () => openPlayer(context, ath),
          child: Text(s, textAlign: ta, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: fw, color: c ?? txt)),
        );
    Widget note(String s, {Color? c}) => Text(s, textAlign: ta, style: TextStyle(fontSize: 11.5, color: c ?? mute));
    final a = '${e['a'] ?? ''}', b = '${e['b'] ?? ''}';
    switch (e['kind']) {
      case 'goal':
        return [
          name(a.isEmpty ? t('هدف', 'Goal') : a, e['aAth']),
          if (e['pen'] == true) note(t('هدف من ضربة جزاء', 'Penalty goal'), c: greenL),
          if (e['og'] == true) note(t('هدف عكسي', 'Own goal'), c: liveT),
          if (e['pen'] != true && e['og'] != true && b.isNotEmpty) note('${t('صناعة', 'Assist')}: $b'),
        ];
      case 'disallowed':
        return [
          name(a.isEmpty ? t('هدف ملغى', 'Goal disallowed') : a, e['aAth'], c: mute),
          note(t('هدف ملغى · مستبعد من قبل الحكم (VAR)', 'Goal disallowed by the referee (VAR)'), c: liveT),
        ];
      case 'penmiss':
        return [if (a.isNotEmpty) name(a, e['aAth']), note(e['saved'] == true ? t('ضربة جزاء تصدى لها الحارس', 'Penalty saved') : t('ضربة جزاء ضائعة', 'Penalty missed'), c: liveT)];
      case 'sub':
        return [name(a, e['aAth'], c: Color(0xFF4CD964)), name(b, e['bAth'], c: mute, fw: FontWeight.w400)];
      case 'yellow':
      case 'red':
      case 'yellowred':
        return [name(a, e['aAth']), if (e['kind'] == 'yellowred') note(t('إنذار ثاني وطرد', 'Second yellow'), c: liveT)];
      case 'injury':
        return [name(a, null), note(t('إصابة', 'Injury'), c: liveT)];
      case 'woodwork':
        return [if (a.isNotEmpty) name(a, null), note(e['bar'] == true ? t('ضربة بالعارضة', 'Hit the crossbar') : t('ضربة بالقائم', 'Hit the post'), c: yellowCard)];
      default:
        return [if (a.isNotEmpty) name(a, e['aAth']), note('${e['label'] ?? ''}')];
    }
  }

  Widget events() {
    final evs = allEvents();
    final rows = <Widget>[];
    for (final e in evs) {
      if (e['kind'] == 'period' || e['home'] == null && e['kind'] == 'other') {
        rows.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(children: [
            Expanded(child: Divider(color: divider)),
            Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('${e['label'] ?? ''}', style: TextStyle(fontSize: 11.5, color: mute, fontWeight: FontWeight.w600))),
            Expanded(child: Divider(color: divider)),
          ]),
        ));
        continue;
      }
      final isHome = e['home'] != false;
      // جهة صاحب الأرض: النص بعيد والأيقونة قريبة من الخط الزمني
      final homeSide = Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: evTexts(e, CrossAxisAlignment.end))),
        SizedBox(width: 10),
        evIcon(e),
      ]);
      final awaySide = Row(mainAxisAlignment: MainAxisAlignment.start, children: [
        evIcon(e),
        SizedBox(width: 10),
        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: evTexts(e, CrossAxisAlignment.start))),
      ]);
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: Padding(padding: EdgeInsets.symmetric(vertical: 10), child: isHome ? homeSide : SizedBox())),
          SizedBox(
            width: 58,
            child: Stack(alignment: Alignment.center, children: [
              Positioned(top: 0, bottom: 0, child: Container(width: 1.5, color: divider)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                color: bg,
                child: Text('${e['clk']}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          Expanded(child: Padding(padding: EdgeInsets.symmetric(vertical: 10), child: isHome ? SizedBox() : awaySide)),
        ]),
      ));
    }
    return Column(children: [
      bestPlayerCard(),
      if (rows.isEmpty)
        emptyMsg(state == 'pre' ? t('المباراة بعدها ما بدت.', 'Match has not started.') : t('ماكو أحداث مسجلة لحد الآن.', 'No events yet.'))
      else
        boxCard(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          color: bg,
          bordered: true,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Flexible(child: Text(m.homeName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: mute))), SizedBox(width: 6), teamLogo(m.home, 18)])),
                SizedBox(width: 58, child: Text(t('الأحداث', 'Events'), textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: mute))),
                Expanded(child: Row(children: [teamLogo(m.away, 18), SizedBox(width: 6), Flexible(child: Text(m.awayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: mute)))])),
              ]),
            ),
            ...rows,
          ]),
        ),
      infoCard(),
      leadersCard(),
    ]);
  }

  static const eventNames = {
    'Kickoff': 'بداية المباراة',
    'Halftime': 'نهاية الشوط الأول',
    'Start 2nd Half': 'بداية الشوط الثاني',
    'End Regular Time': 'نهاية الوقت الأصلي',
    'Full Time': 'نهاية المباراة',
    'Start Extra Time': 'بداية الوقت الإضافي',
    'Start Shootout': 'ركلات الترجيح',
  };

  static const refRoles = {
    'Referee': 'حكم الساحة',
    'Assistant Referee': 'حكم مساعد',
    'Assistant Referee 1': 'المساعد الأول',
    'Assistant Referee 2': 'المساعد الثاني',
    'Fourth Official': 'الحكم الرابع',
    'Video Assistant Referee': 'حكم الفيديو (VAR)',
    'VAR': 'حكم الفيديو (VAR)',
    'Assistant VAR': 'مساعد الـ VAR',
  };

  Widget infoCard() {
    final gi = sm?['gameInfo'];
    final v = gi?['venue'];
    final venue = '${v?['fullName'] ?? m.venue}';
    final city = '${v?['address']?['city'] ?? ''}';
    final country = '${v?['address']?['country'] ?? ''}';
    final cap = v?['capacity'];
    final grass = v?['grass'];
    final att = gi?['attendance'];
    final refs = [...((gi?['officials'] as List?) ?? [])]..sort((a, b) => ((a['order'] ?? 9) as num).compareTo((b['order'] ?? 9) as num));
    Widget row(IconData i, String l, String val) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(i, size: 18, color: greenL),
            SizedBox(width: 10),
            Text(l, style: TextStyle(fontSize: 12, color: mute)),
            SizedBox(width: 12),
            Expanded(child: Text(val, textAlign: TextAlign.end, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          ]),
        );
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Column(children: [
        Padding(
          padding: EdgeInsets.fromLTRB(14, 8, 14, 2),
          child: Align(alignment: AlignmentDirectional.centerStart, child: Text(t('معلومات المباراة', 'Match info'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        ),
        row(Icons.event_outlined, t('الموعد', 'Date'), '${wd(m.date)} ${dm(m.date)} · ${hm(m.date)}'),
        row(Icons.emoji_events_outlined, t('البطولة', 'Competition'), m.leagueName_),
        if (venue.isNotEmpty && venue != 'null')
          InkWell(
            onTap: openMap,
            child: Row(children: [
              Expanded(child: row(Icons.stadium_outlined, t('الملعب', 'Stadium'), venue)),
              Padding(padding: EdgeInsetsDirectional.only(end: 12), child: Icon(Icons.map_outlined, size: 18, color: greenL)),
            ]),
          ),
        if (weather != null) row(Icons.thermostat, t('حرارة الجو وقت المباراة', 'Temperature at kick-off'), weather!),
        if (city.isNotEmpty && city != 'null') row(Icons.location_on_outlined, t('المدينة', 'City'), country.isNotEmpty && country != 'null' ? '$city، $country' : city),
        if (cap != null && '$cap' != '0') row(Icons.event_seat_outlined, t('سعة الملعب', 'Capacity'), '$cap'),
        if (grass is bool) row(Icons.grass, t('نوع العشب', 'Surface'), grass ? t('عشب طبيعي', 'Natural grass') : t('عشب صناعي', 'Artificial turf')),
        if (att != null && '$att' != '0') row(Icons.groups_outlined, t('الحضور', 'Attendance'), '$att'),
        for (final r in refs)
          row(Icons.sports_outlined, isEn ? '${r['position']?['displayName'] ?? 'Official'}' : (refRoles['${r['position']?['name']}'] ?? t('حكم', 'Official')),
              '${r['displayName'] ?? r['fullName'] ?? ''}${r['citizenship'] != null ? ' (${r['citizenship']})' : ''}'),
        if (refs.isEmpty && state != 'pre') row(Icons.sports_outlined, t('الحكم', 'Referee'), t('غير معلن', 'Not announced')),
      ]),
    );
  }

  // ----- أفضل لاعب (تقديري من الإحصائيات) -----
  Widget bestPlayerCard() {
    if (state != 'post') return SizedBox();
    dynamic best, bestTeam;
    double bestR = 0;
    for (final r in rosters) {
      for (final p in ((r['roster'] as List?) ?? [])) {
        final v = rating(p);
        if (v != null && v > bestR) {
          bestR = v;
          best = p;
          bestTeam = r['team'];
        }
      }
    }
    if (best == null) return SizedBox();
    return GestureDetector(
      onTap: () => showPlayer(best),
      child: boxCard(
        margin: EdgeInsets.fromLTRB(12, 4, 12, 12),
        padding: EdgeInsets.all(14),
        child: Row(children: [
          playerPhoto(best['athlete'], 56, jersey: '${best['jersey'] ?? ''}'),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('⭐ أفضل لاعب بالمباراة', '⭐ Player of the match'), style: TextStyle(fontSize: 12, color: greenL)),
              Text('${best['athlete']?['displayName'] ?? ''}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text('${bestTeam?['displayName'] ?? ''} · ${t('حسب تقييم التطبيق من إحصائياته', 'by app rating from his stats')}', style: TextStyle(fontSize: 11, color: mute)),
            ]),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: ratingColor(bestR), borderRadius: BorderRadius.circular(10)),
            child: Text(bestR.toStringAsFixed(1), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  Widget leadersCard() {
    final ls = (sm?['leaders'] as List?) ?? [];
    final rows = <Widget>[];
    for (final tm in ls) {
      for (final cat in ((tm['leaders'] as List?) ?? []).take(2)) {
        final x = (cat['leaders'] as List?) ?? [];
        if (x.isEmpty) continue;
        rows.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            logo('${tm['team']?['logo'] ?? ''}', 26),
            SizedBox(width: 10),
            Expanded(child: Text('${x.first['athlete']?['displayName'] ?? ''}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            Text('${cat['displayName'] ?? ''}: ${x.first['displayValue'] ?? ''}', style: TextStyle(fontSize: 11, color: mute)),
          ]),
        ));
      }
    }
    if (rows.isEmpty) return SizedBox();
    return boxCard(
      bordered: true,
      margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('أبرز اللاعبين', 'Top players'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        SizedBox(height: 6),
        ...rows,
      ]),
    );
  }

  // ----- الإحصائيات -----
  Widget stats() {
    final teams = (sm?['boxscore']?['teams'] as List?) ?? [];
    if (teams.length < 2) return emptyMsg(t('الإحصائيات تطلع من تبدي المباراة.', 'Stats appear once the match starts.'));
    final h = teams.firstWhere((tm) => tm['homeAway'] == 'home' || '${tm['team']?['id']}' == homeId, orElse: () => teams.first);
    final a = teams.firstWhere((tm) => !identical(tm, h), orElse: () => teams.last);
    Map<String, String> mp(dynamic x) => {for (final s in (x['statistics'] as List? ?? [])) '${s['name']}': '${s['displayValue'] ?? ''}'};
    final hm_ = mp(h), am = mp(a);
    double num_(String v) => double.tryParse(v.replaceAll('%', '').trim()) ?? 0;
    String fmt(String n, String v) {
      if (n == 'possessionPct') return '${num_(v).round()}%';
      if (n.endsWith('Pct')) {
        final d = num_(v);
        return d <= 1 && d > 0 ? '${(d * 100).round()}%' : '${d.round()}%';
      }
      return v;
    }

    Widget pill(String v, bool hi, Color c) => Container(
          constraints: BoxConstraints(minWidth: 40),
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: hi ? c : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Text(v, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: hi ? (c == greenL ? bg : Colors.white) : txt)),
        );

    final out = <Widget>[];
    // الاستحواذ: شريط كبير مثل FotMob
    if (hm_.containsKey('possessionPct') && am.containsKey('possessionPct')) {
      final hp = num_(hm_['possessionPct']!), ap = num_(am['possessionPct']!);
      final tot = hp + ap == 0 ? 1 : hp + ap;
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.all(14),
        child: Column(children: [
          Text(t('الاستحواذ', 'Ball possession'), style: TextStyle(fontSize: 13, color: mute)),
          SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 30,
              child: Row(children: [
                Expanded(
                  flex: (hp / tot * 1000).round().clamp(1, 1000).toInt(),
                  child: Container(
                    color: greenL,
                    alignment: AlignmentDirectional.centerStart,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${hp.round()}%', style: TextStyle(color: bg, fontWeight: FontWeight.w600)),
                  ),
                ),
                SizedBox(width: 2),
                Expanded(
                  flex: (ap / tot * 1000).round().clamp(1, 1000).toInt(),
                  child: Container(
                    color: Color(0xFF3A4440),
                    alignment: AlignmentDirectional.centerEnd,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${ap.round()}%', style: TextStyle(color: txt, fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ));
    }
    for (final sec in statSections) {
      final rows = <Widget>[];
      for (final n in sec[2] as List<String>) {
        if (n == 'possessionPct') continue;
        if (!hm_.containsKey(n) || !am.containsKey(n)) continue;
        final hv = fmt(n, hm_[n]!), av = fmt(n, am[n]!);
        final hn = num_(hm_[n]!), an = num_(am[n]!);
        if (hn == 0 && an == 0 && (n == 'redCards' || n == 'penaltyKickGoals')) continue;
        // للبطاقات والأخطاء والتسلل: الأقل أفضل
        final lowerBetter = n == 'yellowCards' || n == 'redCards' || n == 'foulsCommitted' || n == 'offsides';
        final hHi = hn != an && (lowerBetter ? hn < an : hn > an);
        final aHi = hn != an && !hHi;
        final tot = hn + an;
        final label = isEn ? (statNamesEn[n] ?? n) : (statNames[n] ?? n);
        rows.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Column(children: [
            Row(children: [
              pill(hv, hHi, greenL),
              Expanded(child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: gray))),
              pill(av, aHi, Color(0xFF4B5852)),
            ]),
            SizedBox(height: 6),
            Row(children: [
              Expanded(child: bar(tot == 0 ? 0 : hn / tot, hHi ? greenL : Color(0xFF2F6E4A), AlignmentDirectional.centerEnd)),
              SizedBox(width: 4),
              Expanded(child: bar(tot == 0 ? 0 : an / tot, aHi ? Color(0xFFB9C2BD) : Color(0xFF4B5852), AlignmentDirectional.centerStart)),
            ]),
          ]),
        ));
      }
      if (rows.isEmpty) continue;
      out.add(boxCard(
        margin: EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.only(top: 12, bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              teamLogo(h, 20),
              Expanded(child: Text(isEn ? sec[1] as String : sec[0] as String, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
              teamLogo(a, 20),
            ]),
          ),
          SizedBox(height: 6),
          ...rows,
        ]),
      ));
    }
    if (out.isEmpty) return emptyMsg(t('الإحصائيات غير متوفرة لهذي المباراة.', 'Stats not available.'));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  // ----- الاحتمالات -----
  Widget oddsCard() {
    if (!store.showOdds || state == 'post') return SizedBox();
    final pc = (sm?['pickcenter'] as List?)?.isNotEmpty == true ? sm['pickcenter'][0] : ((sm?['odds'] as List?)?.isNotEmpty == true ? sm['odds'][0] : null);
    if (pc == null) return SizedBox();
    String dec(dynamic ml) {
      final v = ml is num ? ml.toDouble() : double.tryParse('$ml');
      if (v == null || v == 0) return '-';
      final d = v > 0 ? 1 + v / 100 : 1 + 100 / v.abs();
      return d.toStringAsFixed(2);
    }

    final cells = [
      ['1', m.homeName, dec(pc['homeTeamOdds']?['moneyLine'])],
      ['X', t('تعادل', 'Draw'), dec(pc['drawOdds']?['moneyLine'])],
      ['2', m.awayName, dec(pc['awayTeamOdds']?['moneyLine'])],
    ];
    if (cells.every((c) => c[2] == '-')) return SizedBox();
    return boxCard(
      margin: EdgeInsets.fromLTRB(12, 4, 12, 12),
      padding: EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text(t('الاحتمالات', 'Odds'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          Spacer(),
          Text('${pc['provider']?['name'] ?? ''}', style: TextStyle(fontSize: 11, color: mute)),
        ]),
        SizedBox(height: 10),
        Row(children: [
          for (final c in cells)
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 3),
                padding: EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(color: chip2, borderRadius: BorderRadius.circular(10)),
                child: Column(children: [
                  Text(c[0], style: TextStyle(fontSize: 11, color: mute)),
                  Text(c[2], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: greenL)),
                  Text(c[1], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: mute)),
                ]),
              ),
            ),
        ]),
      ]),
    );
  }

  Widget bar(double f, Color c, AlignmentGeometry al) => Container(
        height: 7,
        decoration: BoxDecoration(color: chip, borderRadius: BorderRadius.circular(4)),
        clipBehavior: Clip.antiAlias,
        alignment: al,
        child: FractionallySizedBox(widthFactor: f.clamp(0.0, 1.0).toDouble(), heightFactor: 1, child: ColoredBox(color: c)),
      );

  // ----- التشكيلة -----
  List get rosters {
    final r = ((sm?['rosters'] as List?) ?? []).where((x) => ((x['roster'] as List?) ?? []).isNotEmpty).toList();
    r.sort((x, y) => (x['homeAway'] == 'home' ? 0 : 1) - (y['homeAway'] == 'home' ? 0 : 1));
    return r;
  }

  List? predicted; // تشكيلة متوقعة = آخر تشكيلة لعب بيها كل فريق
  bool _predBusy = false;

  Future<void> loadPredicted() async {
    if (_predBusy || predicted != null) return;
    _predBusy = true;
    final out = [];
    for (final tm in [m.home, m.away]) {
      final tid = '${tm['team']?['id']}';
      String? last;
      for (final x in ((sm?['lastFiveGames'] as List?) ?? [])) {
        if ('${x['team']?['id']}' == tid && (x['events'] as List?)?.isNotEmpty == true) last = '${x['events'][0]['id']}';
      }
      if (last == null) {
        try {
          final r = await getJson('${api}all/teams/$tid/schedule');
          final ps = ((r['events'] as List?) ?? []).where((e) => '${e['competitions']?[0]?['status']?['type']?['state']}' == 'post').toList()
            ..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
          if (ps.isNotEmpty) last = '${ps.first['id']}';
        } catch (_) {}
      }
      if (last == null) continue;
      try {
        final j = await getJson('${api}all/summary?event=$last');
        for (final r in ((j['rosters'] as List?) ?? [])) {
          if ('${r['team']?['id']}' != tid) continue;
          final players = [
            for (final p in ((r['roster'] as List?) ?? []))
              {
                'starter': p['starter'],
                'jersey': p['jersey'],
                'athlete': p['athlete'],
                'position': p['position'],
                'formationPlace': p['formationPlace'],
              }
          ];
          if (players.where((p) => p['starter'] == true).length >= 11) {
            out.add({'team': tm['team'], 'homeAway': tm['homeAway'], 'formation': r['formation'], 'roster': players, '_from': j['header']?['competitions']?[0]?['date']});
          }
        }
      } catch (_) {}
    }
    if (mounted) setState(() => predicted = out);
  }

  // خط اللاعب بالملعب (0 حارس ... 5 هجوم) حسب مركزه الرسمي
  static int? lineOfPos(String a) {
    a = a.toUpperCase();
    if (a == 'G' || a == 'GK') return 0;
    if (['LWB', 'RWB', 'WB'].contains(a)) return 3;
    if (a.startsWith('DM') || a == 'CDM') return 2;
    if (a.startsWith('AM') || a == 'CAM') return 4;
    if (['LB', 'RB', 'CB', 'LCB', 'RCB', 'SW', 'D'].contains(a) || a.startsWith('CD')) return 1;
    if (['M', 'LM', 'RM'].contains(a) || a.startsWith('CM')) return 3;
    if (['F', 'ST', 'LF', 'RF', 'LW', 'RW', 'SS', 'FW', 'CF'].contains(a) || a.startsWith('CF')) return 5;
    if (a.isEmpty) return null;
    return {'D': 1, 'M': 3, 'A': 4, 'F': 5, 'S': 5}[a[0]];
  }

  // يسار (-1) ... يمين (1) من جهة الفريق
  static double sideOfPos(String a) {
    a = a.toUpperCase();
    if (a.endsWith('-L')) return -.5;
    if (a.endsWith('-R')) return .5;
    if (a.startsWith('L')) return -1;
    if (a.startsWith('R')) return 1;
    return 0;
  }

  List<List<dynamic>>? lines(dynamic r) {
    final st0 = ((r['roster'] as List?) ?? []).where((p) => p['starter'] == true).toList();
    if (st0.length == 11) {
      final rows = <int, List<List<dynamic>>>{};
      var ok = true;
      for (final p in st0) {
        final a = '${p['position']?['abbreviation'] ?? ''}';
        final ln = lineOfPos(a);
        if (ln == null) {
          ok = false;
          break;
        }
        rows.putIfAbsent(ln, () => []).add([sideOfPos(a), p]);
      }
      if (ok && rows[0]?.length == 1 && rows.values.every((v) => v.length <= 6)) {
        final keys = rows.keys.toList()..sort();
        return [
          for (final k in keys) ([...rows[k]!]..sort((x, y) => (x[0] as double).compareTo(y[0] as double))).map((e) => e[1]).toList(),
        ];
      }
    }
    final list = (r['roster'] as List?) ?? [];
    final st = list.where((p) => p['starter'] == true).toList()
      ..sort((x, y) => (int.tryParse('${x['formationPlace']}') ?? 99).compareTo(int.tryParse('${y['formationPlace']}') ?? 99));
    final f = '${r['formation'] ?? ''}'.split('-').map((s) => int.tryParse(s.trim()) ?? 0).where((n) => n > 0).toList();
    if (st.length != 11 || f.isEmpty || f.fold<int>(0, (a, b) => a + b) != 10) return null;
    final out = <List<dynamic>>[
      [st.first]
    ];
    var i = 1;
    for (final n in f) {
      out.add(st.sublist(i, i + n));
      i += n;
    }
    return out;
  }

  double? rating(dynamic p) {
    if (state == 'pre') return null;
    final st = (p['stats'] as List?) ?? [];
    if (st.isEmpty || (p['starter'] != true && p['subbedIn'] != true)) return null;
    double v(String n) {
      for (final s in st) {
        if (s['name'] == n) return s['value'] is num ? (s['value'] as num).toDouble() : double.tryParse('${s['displayValue']}') ?? 0;
      }
      return 0;
    }

    final gk = '${p['position']?['abbreviation'] ?? ''}'.startsWith('G');
    var r = 6.3 + v('totalGoals') + v('goalAssists') * .6 + v('shotsOnTarget') * .2 + v('foulsSuffered') * .06;
    r -= v('foulsCommitted') * .08 + v('offsides') * .05 + v('yellowCards') * .3 + v('redCards') * 1.5 + v('ownGoals') * .8;
    if (gk) r += v('saves') * .25 - v('goalsConceded') * .3;
    return r.clamp(3.0, 10.0).toDouble();
  }

  Map<String, int> marks(dynamic p) {
    var g = 0, y = 0, r = 0;
    for (final pl in (p['plays'] as List?) ?? []) {
      if (pl['scoringPlay'] == true && pl['didAssist'] != true && pl['ownGoal'] != true) g++;
      if (pl['yellowCard'] == true) y++;
      if (pl['redCard'] == true) r++;
    }
    return {'g': g, 'y': y, 'r': r};
  }

  String coachOf(dynamic r) {
    final c = r['coach'] ?? r['manager'] ?? r['team']?['coach'] ?? (r['coaches'] is List && (r['coaches'] as List).isNotEmpty ? r['coaches'][0] : null);
    if (c == null) return '';
    if (c is Map) return '${c['displayName'] ?? c['fullName'] ?? '${c['firstName'] ?? ''} ${c['lastName'] ?? ''}'}'.trim();
    return '$c';
  }

  Widget lineup() {
    var rs = rosters;
    final official = rs.any((r) => ((r['roster'] as List?) ?? []).any((p) => p['starter'] == true));
    var isPred = false;
    if (!official) {
      if (state != 'pre') return emptyMsg(t('التشكيلة غير متوفرة لهذي المباراة.', 'Lineups not available.'));
      if (predicted == null) {
        loadPredicted();
        return Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: greenL)));
      }
      if (predicted!.isEmpty) return emptyMsg(t('التشكيلة الرسمية تنزل عادةً قبل المباراة بساعة.', 'Lineups usually come an hour before kick-off.'));
      rs = predicted!;
      isPred = true;
    }
    final i = side >= rs.length ? 0 : side;
    final r = rs[i];
    final ls = lines(r);
    final list = (r['roster'] as List?) ?? [];
    final subs = list.where((p) => p['starter'] != true).toList();
    final cameOn = subs.where((p) => p['subbedIn'] == true).toList()..sort((x, y) => (subInfo(x)?[0] ?? 999).compareTo(subInfo(y)?[0] ?? 999));
    final bench = subs.where((p) => p['subbedIn'] != true).toList();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (isPred)
          Container(
            margin: EdgeInsets.only(bottom: 10),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(color: Color(0xFF3A2E12), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(Icons.info_outline, size: 18, color: Color(0xFFF5C451)),
              SizedBox(width: 8),
              Expanded(
                child: Text(t('تشكيلة متوقعة: هاي آخر تشكيلة بدأ بيها كل فريق. التشكيلة الرسمية تنزل قبل المباراة بساعة تقريباً.', 'Predicted line-up: the last starting XI of each team. Official line-ups come about an hour before kick-off.'),
                    style: TextStyle(fontSize: 12, color: Color(0xFFF5DFA0), height: 1.5)),
              ),
            ]),
          ),
        if (rs.length > 1)
          Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Row(children: [
              for (var k = 0; k < rs.length && k < 2; k++) pillButton('${rs[k]['team']?['shortDisplayName'] ?? rs[k]['team']?['displayName'] ?? ''}', selected: k == i, onTap: () => setState(() => side = k)),
            ]),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Text('${r['team']?['displayName'] ?? ''}${r['formation'] != null ? ' · ${r['formation']}' : ''}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Spacer(),
            if (state != 'pre') Text(t('التقييم تقديري', 'Estimated ratings'), style: TextStyle(fontSize: 12, color: mute)),
          ]),
        ),
        if (ls != null) pitch(ls, r),
        if (coachOf(r).isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 10),
            child: Row(children: [
              Icon(Icons.person_pin_outlined, size: 18, color: greenL),
              SizedBox(width: 8),
              Text(t('المدرب: ', 'Coach: '), style: TextStyle(fontSize: 13, color: mute)),
              Expanded(child: Text(coachOf(r), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
            ]),
          ),
        SizedBox(height: 12),
        if (ls == null) ...[
          Text(t('الأساسيين', 'Starters'), style: TextStyle(fontSize: 12, color: mute)),
          for (final p in list.where((p) => p['starter'] == true)) playerRow(p),
          SizedBox(height: 10),
        ],
        if (cameOn.isNotEmpty) ...[
          Text('${t('اللي نزلوا للملعب', 'Came on')} (${cameOn.length})', style: TextStyle(fontSize: 13, color: greenL)),
          for (final p in cameOn) playerRow(p),
          SizedBox(height: 12),
        ],
        if (bench.isNotEmpty) ...[
          Text('${state == 'pre' ? t('الاحتياط', 'Substitutes') : t('احتياط ما شاركوا', 'Unused substitutes')} (${bench.length})', style: TextStyle(fontSize: 13, color: mute)),
          for (final p in bench) playerRow(p),
        ],
      ]),
    );
  }

  bool showFlags = false;
  static final Map<String, String> _flags = {};

  Future<void> loadFlags(List players) async {
    await Future.wait(players.map((p) async {
      final id = '${p['athlete']?['id'] ?? ''}';
      if (id.isEmpty || _flags.containsKey(id)) return;
      try {
        final a = (await getJson('$athleteApi$id'))['athlete'];
        _flags[id] = '${a?['flag']?['href'] ?? ''}';
      } catch (_) {
        _flags[id] = '';
      }
    }));
    if (mounted) setState(() {});
  }

  Widget pitch(List<List<dynamic>> ls, [dynamic r]) {
    final formation = '${r?['formation'] ?? ''}'.isNotEmpty && '${r?['formation']}' != 'null' ? '${r['formation']}' : ls.skip(1).map((x) => x.length).join('-');
    const h = 560.0;
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0F3D21), Color(0xFF1B6334)]),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (c, cons) {
        final size = Size(cons.maxWidth, h - 50);
        final n = ls.length;
        final kids = <Widget>[
          Positioned(left: 0, top: 0, width: size.width, height: size.height, child: CustomPaint(painter: Pitch3D())),
        ];
        for (var i = 0; i < n; i++) {
          final row = ls[i];
          final lpos = i == 0 ? .935 : .80 - (i - 1) * (.72 / math.max(n - 2, 1));
          for (var j = 0; j < row.length; j++) {
            final w = .08 + .84 * (j + 1) / (row.length + 1);
            final o = Pitch3D.proj(lpos, w, size);
            final sc = .80 + .20 * Pitch3D.depth(lpos);
            kids.add(Positioned(
              left: o.dx - 38,
              top: o.dy - 30,
              child: Transform.scale(scale: sc, child: pitchPlayer(row[j])),
            ));
          }
        }
        kids.add(Positioned(
          left: 12,
          right: 12,
          bottom: 10,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              GestureDetector(
                onTap: () {
                  setState(() => showFlags = !showFlags);
                  if (showFlags) loadFlags([for (final row in ls) ...row]);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(color: showFlags ? Color(0xFF1E88E5) : Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(18)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.flag_outlined, size: 15, color: Colors.white),
                    SizedBox(width: 6),
                    Text(t('الجنسية', 'Nationality'), style: TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(18)),
                child: Text(formation, style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ));
        return Stack(clipBehavior: Clip.none, children: kids);
      }),
    );
  }

  Widget pitchPlayer(dynamic p) {
    final r = rating(p);
    final mk = marks(p);
    return GestureDetector(
      onTap: () => showPlayer(p),
      child: SizedBox(
        width: 76,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              child: playerPhoto(p['athlete'], 40, jersey: '${p['jersey'] ?? ''}', light: true, numberFallback: false),
            ),
            if ('${p['jersey'] ?? ''}'.isNotEmpty)
              Positioned(
                bottom: -3,
                left: -5,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(color: Color(0xFF0B3A20), borderRadius: BorderRadius.circular(6)),
                  child: Text('${p['jersey']}', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            if (r != null)
              Positioned(
                top: -6,
                left: -14,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
                  child: Text(r.toStringAsFixed(1), style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                ),
              ),
            if (mk['g']! > 0) Positioned(top: -6, right: -8, child: Icon(icBall, size: 15, color: Colors.white)),
            if (mk['r']! > 0 || mk['y']! > 0)
              Positioned(
                bottom: -2,
                right: -4,
                child: Container(width: 8, height: 11, decoration: BoxDecoration(color: mk['r']! > 0 ? live : yellowCard, borderRadius: BorderRadius.circular(1.5))),
              ),
            if (p['subbedOut'] == true) Positioned(bottom: -4, left: -6, child: Icon(Icons.south, size: 13, color: liveT)),
            if (showFlags && (_flags['${p['athlete']?['id']}'] ?? '').isNotEmpty)
              Positioned(
                top: -4,
                right: -8,
                child: Container(
                  width: 18,
                  height: 18,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                  child: Image.network(_flags['${p['athlete']?['id']}']!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => SizedBox()),
                ),
              ),
          ]),
          SizedBox(height: 3),
          Text(lastName('${p['athlete']?['displayName'] ?? ''}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
        ]),
      ),
    );
  }

  // [الدقيقة, اسم الطالع] للاعب الداخل
  List<dynamic>? subInfo(dynamic p) {
    final id = '${p['athlete']?['id'] ?? ''}';
    for (final e in keyEvents) {
      final tp = '${e['type']?['text'] ?? ''}'.toLowerCase();
      if (!tp.contains('substitution')) continue;
      final ps = (e['participants'] as List?) ?? (e['athletesInvolved'] as List?) ?? [];
      if (ps.isEmpty) continue;
      final inId = '${ps.first['athlete']?['id'] ?? ps.first['id'] ?? ''}';
      if (inId != id) continue;
      final clk = '${e['clock']?['displayValue'] ?? ''}';
      final mn = int.tryParse(RegExp(r'\d+').firstMatch(clk)?.group(0) ?? '') ?? 999;
      final out = ps.length > 1 ? '${ps[1]['athlete']?['displayName'] ?? ps[1]['displayName'] ?? ''}' : '';
      return [mn, out, clk];
    }
    return null;
  }

  Widget playerRow(dynamic p) {
    final r = rating(p);
    final si = p['subbedIn'] == true ? subInfo(p) : null;
    final pos = '${p['position']?['abbreviation'] ?? ''}';
    return InkWell(
      onTap: () => showPlayer(p),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
        child: Row(children: [
          playerPhoto(p['athlete'], 34, jersey: '${p['jersey'] ?? ''}'),
          SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${p['athlete']?['displayName'] ?? ''}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              if (si != null)
                Text('${si[2]} ${'${si[1]}'.isNotEmpty ? t('بدلاً من ${si[1]}', 'for ${si[1]}') : ''}', style: TextStyle(fontSize: 11, color: mute)),
            ]),
          ),
          if (p['subbedIn'] == true) Icon(Icons.north, size: 15, color: greenL),
          if (p['subbedOut'] == true) Icon(Icons.south, size: 15, color: liveT),
          SizedBox(width: 6),
          Text((isEn ? posNamesEn : posNames)[pos.isEmpty ? '' : pos[0]] ?? pos, style: TextStyle(fontSize: 11, color: mute)),
          if (r != null) ...[
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
              child: Text(r.toStringAsFixed(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ]),
      ),
    );
  }

  void showPlayer(dynamic p) {
    final id = '${p['athlete']?['id'] ?? ''}';
    if (id.isNotEmpty && id != 'null') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(id: id, name: '${p['athlete']?['displayName'] ?? ''}', matchEntry: p, matchRating: rating(p), matchTitle: '${m.homeName} ${scoreOf('home')} - ${scoreOf('away')} ${m.awayName}', matchMarks: marks(p))));
      return;
    }
    _showPlayerSheet(p);
  }

  void _showPlayerSheet(dynamic p) {
    final r = rating(p);
    final rows = <Widget>[];
    for (final s in (p['stats'] as List?) ?? []) {
      final l = (isEn ? playerStatNamesEn : playerStatNames)['${s['name']}'];
      if (l == null) continue;
      rows.add(Padding(
        padding: EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [Text(l, style: TextStyle(color: mute)), Spacer(), Text('${s['displayValue'] ?? s['value'] ?? ''}', style: TextStyle(fontWeight: FontWeight.w600))]),
      ));
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .75),
          child: ListView(shrinkWrap: true, padding: EdgeInsets.all(18), children: [
            Row(children: [
              playerPhoto(p['athlete'], 64, jersey: '${p['jersey'] ?? ''}', light: true),
              SizedBox(width: 12),
              Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
              if (r != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(10)),
                  child: Text(r.toStringAsFixed(1), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ),
            ]),
            SizedBox(height: 8),
            Divider(color: divider),
            if (rows.isEmpty) emptyMsg(t('ماكو إحصائيات لهذا اللاعب بهذي المباراة.', 'No stats for this player.')) else ...rows,
          ]),
        ),
      ),
    );
  }

  // ----- المواجهات بين الفريقين (حتى 50) -----
  Widget h2h() => Padding(padding: EdgeInsets.only(top: 4), child: H2HView(a: m.home, b: m.away, leagueId: m.leagueId));

  // ----- التعليق -----
  Widget commentary() {
    final cs = ((sm?['commentary'] as List?) ?? []).reversed.toList();
    if (cs.isEmpty) return emptyMsg(t('التعليق غير متوفر لهذي المباراة.', 'No commentary.'));
    return Column(children: [
      Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 6), child: Text(t('التعليق من المصدر بالإنجليزي · الأحدث فوق', 'Latest first'), style: TextStyle(fontSize: 11, color: mute))),
      for (final c in cs.take(80))
        Container(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c['play']?['scoringPlay'] == true ? Color(0xFF13261B) : card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 42, child: Text('${c['time']?['displayValue'] ?? ''}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: greenL))),
            Expanded(child: Text('${c['text'] ?? ''}', textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: TextStyle(fontSize: 12.5, height: 1.5))),
          ]),
        ),
    ]);
  }
}

// ملعب بمنظور ثلاثي الأبعاد (عمودي للتشكيلة، أفقي لمتتبع المباراة)
// L = على طول الملعب (0..1)، W = على عرض الملعب (0..1)
class Pitch3D extends CustomPainter {
  final bool horizontal;
  Pitch3D({this.horizontal = false});

  static double depth(double v) => v * (.74 + .26 * v);

  static Offset proj(double l, double w, Size s, {bool horizontal = false}) {
    final u = horizontal ? l : w; // يمين/يسار
    final v = horizontal ? w : l; // بعيد (فوق) / قريب (تحت)
    const pad = 8.0;
    final f = depth(v);
    final y = pad + (s.height - 2 * pad) * f;
    final wBot = s.width - 2 * pad;
    final wTop = wBot * (horizontal ? .80 : .68);
    final wd = wTop + (wBot - wTop) * f;
    return Offset(s.width / 2 + (u - .5) * wd, y);
  }

  Offset _p(double l, double w, Size s) => proj(l, w, s, horizontal: horizontal);

  @override
  void paint(Canvas canvas, Size s) {
    // خطوط عشب متناوبة
    const bands = 14;
    for (var i = 0; i < bands; i++) {
      final a = i / bands, b = (i + 1) / bands;
      final path = horizontal
          ? (Path()
            ..moveTo(_p(a, 0, s).dx, _p(a, 0, s).dy)
            ..lineTo(_p(b, 0, s).dx, _p(b, 0, s).dy)
            ..lineTo(_p(b, 1, s).dx, _p(b, 1, s).dy)
            ..lineTo(_p(a, 1, s).dx, _p(a, 1, s).dy))
          : (Path()
            ..moveTo(_p(a, 0, s).dx, _p(a, 0, s).dy)
            ..lineTo(_p(a, 1, s).dx, _p(a, 1, s).dy)
            ..lineTo(_p(b, 1, s).dx, _p(b, 1, s).dy)
            ..lineTo(_p(b, 0, s).dx, _p(b, 0, s).dy));
      path.close();
      canvas.drawPath(path, Paint()..color = i.isEven ? Color(0xFF2F9149) : Color(0xFF37A052));
    }
    // ظل خفيف بالبعيد حتى يبين العمق
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s.width, s.height),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .28), Colors.transparent, Colors.black.withValues(alpha: .08)])
            .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
    final ln = Paint()
      ..color = Colors.white.withValues(alpha: .78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    void rect(double l0, double w0, double l1, double w1) {
      final path = Path()
        ..moveTo(_p(l0, w0, s).dx, _p(l0, w0, s).dy)
        ..lineTo(_p(l0, w1, s).dx, _p(l0, w1, s).dy)
        ..lineTo(_p(l1, w1, s).dx, _p(l1, w1, s).dy)
        ..lineTo(_p(l1, w0, s).dx, _p(l1, w0, s).dy)
        ..close();
      canvas.drawPath(path, ln);
    }

    void ellipse(double cl, double cw, double rl, double rw, {double from = 0, double to = 6.2832, bool Function(double l)? keep}) {
      final path = Path();
      var started = false;
      for (var i = 0; i <= 64; i++) {
        final a = from + (to - from) * i / 64;
        final l = cl + rl * math.cos(a), w = cw + rw * math.sin(a);
        if (keep != null && !keep(l)) {
          started = false;
          continue;
        }
        final o = _p(l, w, s);
        if (!started) {
          path.moveTo(o.dx, o.dy);
          started = true;
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      canvas.drawPath(path, ln);
    }

    rect(0, 0, 1, 1);
    final h0 = _p(.5, 0, s), h1 = _p(.5, 1, s);
    canvas.drawLine(h0, h1, ln);
    ellipse(.5, .5, .087, .135);
    canvas.drawCircle(_p(.5, .5, s), 2.5, Paint()..color = Colors.white.withValues(alpha: .8));
    for (final end in [0.0, 1.0]) {
      final sg = end == 0 ? 1.0 : -1.0;
      rect(end, .21, end + sg * .157, .79);
      rect(end, .37, end + sg * .052, .63);
      canvas.drawCircle(_p(end + sg * .105, .5, s), 2, Paint()..color = Colors.white.withValues(alpha: .8));
      ellipse(end + sg * .105, .5, .087, .135, keep: (l) => end == 0 ? l > .157 : l < .843);
      // المرمى
      rect(end, .45, end - sg * .018, .55);
    }
  }

  @override
  bool shouldRepaint(covariant Pitch3D old) => old.horizontal != horizontal;
}

// خطوط الملعب
class PitchLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Color(0xFF2F7A4E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, s.height / 2), Offset(s.width, s.height / 2), p);
    canvas.drawCircle(Offset(s.width / 2, s.height / 2), 40, p);
    final bw = s.width * .5, bh = s.height * .12;
    canvas.drawRect(Rect.fromLTWH((s.width - bw) / 2, 0, bw, bh), p);
    canvas.drawRect(Rect.fromLTWH((s.width - bw) / 2, s.height - bh, bw, bh), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
