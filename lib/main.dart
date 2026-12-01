import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// =====================================================================
// تطبيق "هدف" — حسب تصميم الواجهات (النسخة 2)
// =====================================================================

// ----- الألوان -----
const bg = Color(0xFF0E1110);
const card = Color(0xFF151917);
const card2 = Color(0xFF171B19);
const chip = Color(0xFF1A1F1C);
const chip2 = Color(0xFF1F2421);
const border = Color(0xFF232926);
const divider = Color(0xFF1F2421);
const rowLine = Color(0xFF1B201D);
const headerBg = Color(0xFF13261B);
const navBg = Color(0xFF121614);
const navLine = Color(0xFF222826);
const green = Color(0xFF157A41);
const greenL = Color(0xFF3DD17A);
const greenBorder = Color(0xFF2E5A40);
const live = Color(0xFFFF4D57);
const liveT = Color(0xFFFF7A82);
const txt = Color(0xFFF2F4F3);
const mute = Color(0xFF9AA39E);
const mute2 = Color(0xFF8E9893);
const faint = Color(0xFF5F6863);
const gray = Color(0xFFC9D1CC);
const flagRed = Color(0xFFCE1126);
const flagGreen = Color(0xFF1E9E55);
const yellowCard = Color(0xFFFACC15);
const subBlue = Color(0xFF60A5FA);
const lossRed = Color(0xFFB91C1C);

const api = 'https://site.api.espn.com/apis/site/v2/sports/soccer/';
const appVersion = '2.2.0';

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
};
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
          padding: const EdgeInsets.all(16),
          child: Text('خطأ: ${d.exceptionAsString()}', style: const TextStyle(color: mute, fontSize: 12)),
        ),
      );
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});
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
    final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
    TextTheme tt;
    try {
      final fig = GoogleFonts.figtree().fontFamily;
      final ar = GoogleFonts.notoSansArabic().fontFamily;
      tt = (isEn ? GoogleFonts.figtreeTextTheme(base.textTheme) : GoogleFonts.notoSansArabicTextTheme(base.textTheme))
          .apply(bodyColor: txt, displayColor: txt, fontFamilyFallback: [if (isEn && ar != null) ar, if (!isEn && fig != null) fig]);
    } catch (_) {
      tt = base.textTheme;
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'هدف',
      theme: base.copyWith(
        scaffoldBackgroundColor: bg,
        textTheme: tt,
        colorScheme: const ColorScheme.dark(primary: greenL, onPrimary: Colors.black, surface: card),
        dividerColor: divider,
        splashColor: const Color(0x223DD17A),
        appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: txt, elevation: 0, scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent),
      ),
      builder: (context, child) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(store.fontScale)),
          child: child!,
        ),
      ),
      home: const Shell(),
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
  String get leagueName_ => leagueName(leagueId);
  dynamic get c => (e['competitions'] as List).first;
  List get comps => c['competitors'] as List;
  dynamic get home => comps.firstWhere((x) => x['homeAway'] == 'home', orElse: () => comps.first);
  dynamic get away => comps.firstWhere((x) => x['homeAway'] == 'away', orElse: () => comps.last);
  String get id => '${e['id']}';
  String get state => '${e['status']?['type']?['state'] ?? 'pre'}';
  String get statusName => '${e['status']?['type']?['name'] ?? ''}';
  DateTime get date => (DateTime.tryParse('${e['date']}') ?? DateTime.now()).toLocal();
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
String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
String ymd(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';
String dm(DateTime d) => '${d.day}/${d.month}/${d.year}';
String teamName(dynamic t) => '${t['team']?['shortDisplayName'] ?? t['team']?['displayName'] ?? ''}';
String lastName(String n) {
  final p = n.trim().split(' ');
  return p.length > 1 ? p.sublist(1).join(' ') : n;
}

Future<dynamic> getJson(String url) async {
  final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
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

  static Future<void> init() async {
    try {
      await _p.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      await _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {}
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    try {
      await _p.show(
        _id++,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails('match_events', 'أحداث المباريات',
              channelDescription: 'الأهداف وبداية ونهاية المباريات اللي تتابعها', importance: Importance.high, priority: Priority.high),
        ),
      );
    } catch (_) {}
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
      follows = (_p!.getStringList('favs') ?? []).toSet();
      hidden = (_p!.getStringList('hidden') ?? []).toSet();
      lang = _p!.getString('lang') ?? 'ar';
      fontScale = _p!.getDouble('font') ?? 1.0;
      notify = _p!.getBool('notify') ?? true;
      teams = Map<String, dynamic>.from(jsonDecode(_p!.getString('teams') ?? '{}') as Map);
    } catch (_) {}
    notifyListeners();
    await Notifier.init();
    await load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _tick++;
      load(silent: true, onlyFirst: _tick % 6 != 0);
    });
  }

  DateTime dayDate(int o) {
    final n = DateTime.now();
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
          if (logos != null && logos.isNotEmpty) lg = '${logos.first['href']}';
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
  }

  void setDay(int o) {
    day = o;
    days = [DayData(o), DayData(o + 1)];
    _snap.clear();
    load();
  }

  List<Game> get allGames => [for (final d in days) ...d.games];
  List<Game> get todayGames => days[0].games;
  int get liveCount => allGames.where((g) => g.isLive).length;

  bool isFav(String key) => follows.contains(key);
  bool followedGame(Game g) => isFav('M:${g.id}') || isFav(g.homeId) || isFav(g.awayId) || isFav('L:${g.leagueId}');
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

  Future<void> setNotify(bool v) async {
    notify = v;
    notifyListeners();
    try {
      await _p?.setBool('notify', v);
    } catch (_) {}
  }

  Future<void> toggleHidden(String id) async {
    hidden.contains(id) ? hidden.remove(id) : hidden.add(id);
    notifyListeners();
    try {
      await _p?.setStringList('hidden', hidden.toList());
    } catch (_) {}
  }

  // ----- إشعارات أحداث المباريات اللي تتابعها -----
  void _checkEvents() {
    if (day != 0) return;
    for (final g in todayGames) {
      if (!alertGame(g)) continue;
      final now = '${g.state}|${g.statusName}|${g.hsS}|${g.asS}';
      final old = _snap[g.id];
      _snap[g.id] = now;
      if (old == null || old == now || !notify) continue;
      final p = old.split('|');
      final oState = p[0], oName = p[1];
      final oh = int.tryParse(p[2]) ?? 0, oa = int.tryParse(p[3]) ?? 0;
      final title = '${g.homeName} ${g.hsS} - ${g.asS} ${g.awayName}';
      if (oState == 'pre' && g.state == 'in') {
        Notifier.show(t('بدأت المباراة ⚽', 'Kick-off ⚽'), '${g.homeName} - ${g.awayName}');
      }
      if ((g.hs ?? 0) > oh) Notifier.show(t('هدف لـ ${g.homeName}! ⚽', 'Goal for ${g.homeName}! ⚽'), '$title  (${g.minute})');
      if ((g.as_ ?? 0) > oa) Notifier.show(t('هدف لـ ${g.awayName}! ⚽', 'Goal for ${g.awayName}! ⚽'), '$title  (${g.minute})');
      if ((g.hs ?? 0) < oh || (g.as_ ?? 0) < oa) Notifier.show(t('إلغاء هدف', 'Goal cancelled'), title);
      if (oName != 'STATUS_HALFTIME' && g.isHalf) Notifier.show(t('نهاية الشوط الأول', 'Half-time'), title);
      if (oName == 'STATUS_HALFTIME' && g.state == 'in' && !g.isHalf) Notifier.show(t('بداية الشوط الثاني', 'Second half'), title);
      if (oState == 'in' && g.state == 'post') Notifier.show(t('انتهت المباراة', 'Full-time'), title);
    }
  }
}

final store = Store();

// =====================================================================
// عناصر مشتركة
// =====================================================================
class FlagStrip extends StatelessWidget {
  const FlagStrip({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 4,
        child: Row(children: [
          Expanded(child: ColoredBox(color: flagRed)),
          Expanded(child: ColoredBox(color: Colors.white)),
          Expanded(child: ColoredBox(color: flagGreen)),
        ]),
      );
}

Widget logo(String? url, double size, {String fallback = '', Color fbColor = const Color(0xFF26302B)}) {
  final fb = Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: fbColor, shape: BoxShape.circle),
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

Widget leagueBadge(String? url, double size, {double radius = 8}) => Container(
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
  const ScoreText(this.home, this.away, {super.key, required this.style});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(home, style: style), Text(' - ', style: style), Text(away, style: style)],
      );
}

Widget emptyMsg(String t) =>
    Padding(padding: const EdgeInsets.all(36), child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: mute, height: 1.7)));

Widget boxCard({required Widget child, EdgeInsets? margin, EdgeInsets? padding, Color color = card, bool bordered = false}) => Container(
      margin: margin ?? const EdgeInsets.fromLTRB(8, 0, 8, 10),
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16), border: bordered ? Border.all(color: border) : null),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

Widget liveDot({double s = 7}) => Container(width: s, height: s, decoration: const BoxDecoration(color: live, shape: BoxShape.circle));

Widget sectionTitle(String t, {String? side, Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const Spacer(),
        if (side != null) Text(side, style: const TextStyle(fontSize: 12, color: mute)),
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
            if (on) Positioned(bottom: 0, left: inset, right: inset, child: const SizedBox(height: 3, child: ColoredBox(color: greenL))),
          ]),
        ),
      ),
    );

Widget pillButton(String label, {required bool selected, VoidCallback? onTap}) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: selected ? green : chip,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(label, style: TextStyle(fontSize: 13, color: selected ? Colors.white : gray)),
          ),
        ),
      ),
    );

Color ratingColor(double r) => r >= 7.5 ? green : r >= 6.5 ? const Color(0xFFA16207) : lossRed;

Widget formChip(String r) {
  final l = r == 'W' ? t('ف', 'W') : r == 'L' ? t('خ', 'L') : r == 'D' ? t('ت', 'D') : '-';
  final c = r == 'W' ? green : r == 'L' ? lossRed : faint;
  return Container(
    width: 20,
    height: 20,
    margin: const EdgeInsets.symmetric(horizontal: 1.5),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    child: Text(l, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white)),
  );
}

// =====================================================================
// الهيكل + الشريط السفلي + القائمة الجانبية
// =====================================================================
final shellKey = GlobalKey<ScaffoldState>();

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 2; // المباريات بالوسط

  @override
  void initState() {
    super.initState();
    store.addListener(_r);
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
          const FlagStrip(),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ]),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: navBg, border: Border(top: BorderSide(color: navLine))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => tab = i),
                    child: i == 2
                        ? Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Transform.translate(
                              offset: const Offset(0, -8),
                              child: Stack(clipBehavior: Clip.none, children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(color: green, shape: BoxShape.circle, border: Border.all(color: bg, width: 4)),
                                  child: const Icon(Icons.sports_soccer, color: Colors.white, size: 26),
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
                              offset: const Offset(0, -6),
                              child: Text(items[i][1] as String, style: TextStyle(fontSize: 11, fontWeight: tab == i ? FontWeight.w500 : FontWeight.w400, color: tab == i ? greenL : mute)),
                            ),
                          ])
                        : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(items[i][0] as IconData, size: 22, color: tab == i ? greenL : mute),
                            const SizedBox(height: 3),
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
void openSettings(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));

Widget avatarCircle(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: chip2, border: Border.all(color: greenL, width: 2)),
      child: Icon(Icons.person_outline, size: size * .62, color: gray),
    );

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    store.addListener(_r);
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_r);
    super.dispose();
  }

  Widget item(IconData i, String label, String value, VoidCallback onTap, {bool last = false}) => InkWell(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: divider))),
          child: Row(children: [
            Icon(i, size: 22, color: greenL),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            Text(value, style: const TextStyle(fontSize: 13, color: mute)),
            const SizedBox(width: 6),
            Icon(isEn ? Icons.chevron_right : Icons.chevron_left, size: 18, color: faint),
          ]),
        ),
      );

  void pick<T>(String title, List<List<dynamic>> opts, T current, void Function(T) onPick) {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      builder: (ctx) => Directionality(
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
            for (final o in opts)
              ListTile(
                title: Text(o[1] as String),
                trailing: o[0] == current ? const Icon(Icons.check, color: greenL) : null,
                onTap: () {
                  onPick(o[0] as T);
                  Navigator.pop(ctx);
                },
              ),
          ]),
        ),
      ),
    );
  }

  void soon() => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('قريباً', 'Coming soon'))));

  @override
  Widget build(BuildContext context) {
    final s = store;
    final fontLabel = s.fontScale < 1 ? t('صغير', 'Small') : s.fontScale > 1 ? t('كبير', 'Large') : t('متوسط', 'Medium');
    Widget group(List<Widget> kids) => Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: kids),
        );
    Widget label(String x) => Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(x, style: const TextStyle(fontSize: 13, color: mute)));
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const FlagStrip(),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
              Text(t('الإعدادات', 'Settings'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
              Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  avatarCircle(64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('زائر', 'Guest'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(t('متابعاتك محفوظة على هذا الجهاز', 'Your follows are saved on this device'), style: const TextStyle(fontSize: 12, color: mute)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 34,
                        child: FilledButton(
                          onPressed: soon,
                          style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 14)),
                          child: Text(t('تسجيل الدخول', 'Sign in'), style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
              label(t('الإعدادات', 'Settings')),
              group([
                item(Icons.notifications_none, t('الإشعارات', 'Notifications'), s.notify ? t('مفعّلة', 'On') : t('متوقفة', 'Off'),
                    () => pick<bool>(t('الإشعارات', 'Notifications'), [[true, t('مفعّلة', 'On')], [false, t('متوقفة', 'Off')]], s.notify, s.setNotify)),
                item(Icons.language, t('اللغة', 'Language'), s.lang == 'en' ? 'English' : 'العربية',
                    () => pick<String>(t('اللغة', 'Language'), [['ar', 'العربية'], ['en', 'English']], s.lang, s.setLang)),
                item(Icons.text_fields, t('حجم الخط', 'Font size'), fontLabel,
                    () => pick<double>(t('حجم الخط', 'Font size'), [[0.9, t('صغير', 'Small')], [1.0, t('متوسط', 'Medium')], [1.15, t('كبير', 'Large')]], s.fontScale, s.setFont)),
                item(Icons.emoji_events_outlined, t('الدوريات المعروضة', 'Shown leagues'), s.hidden.isEmpty ? t('الكل', 'All') : '${leagues.length - s.hidden.length}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaguesFilterPage()))),
                item(Icons.schedule, t('المنطقة الزمنية', 'Time zone'), t('توقيت الموبايل', 'Device time'), () {}, last: true),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                child: Text(
                  t('الإشعارات تشتغل للمباريات اللي عليها نجمة وللفرق اللي تتابعها: بداية المباراة، الأهداف، الاستراحة، والنهاية.',
                      'Alerts cover starred matches and followed teams: kick-off, goals, half-time and full-time.'),
                  style: const TextStyle(fontSize: 12, color: mute, height: 1.6),
                ),
              ),
              label(t('حول التطبيق', 'About')),
              group([
                item(Icons.mail_outline, t('أرسل ملاحظاتك إلينا', 'Send feedback'), '', soon),
                item(Icons.privacy_tip_outlined, t('سياسة الخصوصية', 'Privacy policy'), '', soon, last: true),
              ]),
              Padding(padding: const EdgeInsets.all(8), child: Text('${t('هدف · الإصدار', 'Hadaf · Version')} $appVersion', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: faint))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class LeaguesFilterPage extends StatefulWidget {
  const LeaguesFilterPage({super.key});
  @override
  State<LeaguesFilterPage> createState() => _LeaguesFilterPageState();
}

class _LeaguesFilterPageState extends State<LeaguesFilterPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('الدوريات المعروضة', 'Shown leagues'), style: const TextStyle(fontSize: 17))),
        body: ListView(children: [
          for (final l in leagues)
            SwitchListTile(
              value: !store.hidden.contains(l[0]),
              activeColor: greenL,
              title: Text(isEn ? l[2] : l[1]),
              subtitle: Text(isEn ? l[4] : l[3], style: const TextStyle(color: mute, fontSize: 12)),
              onChanged: (_) async {
                await store.toggleHidden(l[0]);
                setState(() {});
              },
            ),
        ]),
      );

  @override
  void dispose() {
    store.load();
    super.dispose();
  }
}

// =====================================================================
// المباريات (الرئيسية)
// =====================================================================
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  bool liveOnly = false;
  bool searching = false;
  int tab = 1; // 0 نتائجي ، 1 جميع النتائج
  String q = '';
  final Set<String> collapsed = {};

  bool keep(Game g) {
    if (liveOnly && !g.isLive) return false;
    if (tab == 0 && !store.followedGame(g)) return false;
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return g.homeName.toLowerCase().contains(s) || g.awayName.toLowerCase().contains(s) || g.leagueName_.toLowerCase().contains(s);
  }

  Future<void> pickDate() async {
    final s = store;
    final now = DateTime.now();
    final p = await showDatePicker(
      context: context,
      initialDate: s.dayDate(s.day),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (p != null) s.setDay(DateTime(p.year, p.month, p.day).difference(DateTime(now.year, now.month, now.day)).inDays);
  }

  @override
  Widget build(BuildContext context) {
    final s = store;
    final dayWidgets = <Widget>[];
    for (final d in s.days) {
      final groups = <League, List<Game>>{};
      for (final l in d.leagues) {
        final ms = l.matches.where(keep).toList();
        if (ms.isEmpty) continue;
        int rank(Game g) => g.isLive ? 0 : g.isPre ? 1 : 2;
        ms.sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.date.compareTo(b.date));
        groups[l] = ms;
      }
      if (groups.isEmpty) continue;
      final keys = groups.keys.toList()
        ..sort((a, b) {
          int r(League l) => (s.isFav('L:${l.id}') ? 0 : 2) + (groups[l]!.any((g) => g.isLive) ? 0 : 1);
          return r(a) - r(b);
        });
      final count = groups.values.fold<int>(0, (a, m) => a + m.length);
      dayWidgets.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Column(children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: s.dayLabel(d.offset), style: const TextStyle(fontWeight: FontWeight.w500)),
              TextSpan(text: '  (${t('$count مباريات', '$count matches')})', style: const TextStyle(color: mute)),
            ]),
            style: const TextStyle(fontSize: 15),
          ),
          if (d.offset >= -1 && d.offset <= 1)
            Padding(padding: const EdgeInsets.only(top: 2), child: Text(longDate(s.dayDate(d.offset)), style: const TextStyle(fontSize: 11, color: mute2))),
        ]),
      ));
      for (final l in keys) {
        dayWidgets.add(groupCard(l, groups[l]!, '${d.offset}:${l.id}', d.offset));
      }
    }

    return Column(children: [
      // الشريط العلوي
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
        child: Row(children: [
          if (searching)
            Expanded(
              child: TextField(
                autofocus: true,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(hintText: t('ابحث عن فريق أو بطولة', 'Search team or league'), hintStyle: const TextStyle(color: mute), border: InputBorder.none),
                onChanged: (v) => setState(() => q = v.trim()),
              ),
            )
          else ...[
            InkWell(
              onTap: () => openSettings(context),
              customBorder: const CircleBorder(),
              child: avatarCircle(34),
            ),
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset('icon.png', width: 34, height: 34, errorBuilder: (_, __, ___) => Container(width: 34, height: 34, color: green, child: const Icon(Icons.sports_soccer, size: 20))),
            ),
            const Spacer(),
            // زر مباشر (مفتاح)
            GestureDetector(
              onTap: () => setState(() => liveOnly = !liveOnly),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 32,
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 0),
                decoration: BoxDecoration(color: liveOnly ? const Color(0xFF3A1519) : chip2, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  Text('${t('مباشر', 'Live')}${s.liveCount > 0 ? ' ${s.liveCount}' : ''}', style: TextStyle(fontSize: 13, color: liveOnly ? liveT : gray)),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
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
                const Icon(Icons.calendar_today_outlined, size: 24, color: txt),
                Padding(padding: const EdgeInsets.only(top: 6), child: Text('${s.dayDate(s.day).day}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500))),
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
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
        child: Row(children: [
          underlineTab(t('نتائجي', 'My scores'), tab == 0, () => setState(() => tab = 0)),
          underlineTab(t('جميع النتائج', 'All scores'), tab == 1, () => setState(() => tab = 1)),
        ]),
      ),
      if (s.day != 0)
        InkWell(
          onTap: () => s.setDay(0),
          child: Container(
            width: double.infinity,
            color: headerBg,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t('ارجع لمباريات اليوم', 'Back to today'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: greenL)),
          ),
        ),
      Expanded(
        child: s.loading && s.days[0].leagues.isEmpty
            ? const Center(child: CircularProgressIndicator(color: greenL))
            : RefreshIndicator(
                color: greenL,
                onRefresh: () => s.load(silent: true),
                child: ListView(padding: const EdgeInsets.only(bottom: 12), children: [
                  if (s.error != null) emptyMsg(s.error!),
                  if (dayWidgets.isEmpty && s.error == null)
                    emptyMsg(tab == 0
                        ? t('ما عندك مباريات هنا.\nتابع فرق من صفحة "متابعاتي"، أو افتح مباراة واضغط على النجمة.', 'Nothing here yet.\nFollow teams from "Following", or star a match.')
                        : liveOnly
                            ? t('ماكو مباريات مباشرة هسه.', 'No live matches right now.')
                            : t('ماكو مباريات بهذا اليوم.', 'No matches on this day.')),
                  ...dayWidgets,
                ]),
              ),
      ),
    ]);
  }

  Widget groupCard(League l, List<Game> ms, String key, int dayOffset) {
    final closed = collapsed.contains(key);
    final lc = ms.where((g) => g.isLive).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 10),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => closed ? collapsed.remove(key) : collapsed.add(key)),
          onLongPress: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l.id))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(border: closed ? null : const Border(bottom: BorderSide(color: divider))),
            child: Row(children: [
              GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l.id))), child: leagueBadge(l.logo, 22, radius: 6)),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l.id))),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: l.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      TextSpan(text: ' (${l.area})', style: const TextStyle(color: mute2)),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '$lc', style: TextStyle(color: lc > 0 ? liveT : mute)),
                  TextSpan(text: '/${ms.length}', style: const TextStyle(color: mute)),
                ]), style: const TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 6),
              Icon(closed ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up, size: 20, color: mute),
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
  const BigMatchRow({super.key, required this.g, this.dayOffset = 0, this.last = false});

  Widget side(dynamic team) => Expanded(
        child: Column(children: [
          teamLogo(team, 44),
          const SizedBox(height: 10),
          Text(teamName(team), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final fav = store.isFav('M:${g.id}');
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
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: rowLine))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          side(g.home),
          SizedBox(
            width: 100,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (fav) const Padding(padding: EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.star_rounded, size: 13, color: greenL)),
                Text(top, textDirection: g.isLive ? TextDirection.ltr : null, style: TextStyle(fontSize: 12, color: topC)),
              ]),
              const SizedBox(height: 2),
              if (g.isPre)
                Text(hm(g.date), style: const TextStyle(fontSize: 26, height: 1.15))
              else
                ScoreText(g.hsS, g.asS, style: TextStyle(fontSize: 26, height: 1.15, color: g.isPost ? mute : txt)),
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
  const MatchRow({super.key, required this.g});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
        child: Row(children: [
          SizedBox(
            width: 44,
            child: Text(
              g.isLive ? g.minute : g.isPost ? t('انتهت', 'FT') : '${g.date.day}/${g.date.month}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: g.isLive ? liveT : mute),
            ),
          ),
          Expanded(child: Row(children: [teamLogo(g.home, 22), const SizedBox(width: 7), Expanded(child: Text(g.homeName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)))])),
          SizedBox(
            width: 58,
            child: Center(child: g.isPre ? Text(hm(g.date), style: const TextStyle(fontSize: 14, color: gray)) : ScoreText(g.hsS, g.asS, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
          ),
          Expanded(
            child: Row(children: [
              Expanded(child: Text(g.awayName, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              const SizedBox(width: 7),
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
  const LeaguesScreen({super.key});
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(border: lastOne ? null : const Border(bottom: BorderSide(color: divider))),
          child: Row(children: [
            leagueBadge(s.leagueLogos[l[0]], 34, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isEn ? l[2] : l[1], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.35)),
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

    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 2), child: Text(t('البطولات', 'Leagues'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500))),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: Text(t('اضغط على أي بطولة حتى تشوف الترتيب والمباريات والهدافين', 'Tap a league for table, matches and top scorers'), style: const TextStyle(fontSize: 12, color: mute)),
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
  const LeaguePage({super.key, required this.id, this.initialTab = 0});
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
          const FlagStrip(),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 16, 10),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
              leagueBadge(store.leagueLogos[widget.id], 48, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(leagueName(widget.id), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, height: 1.3)),
                  Text(season.isEmpty || season == 'null' ? leagueArea(widget.id) : '$season · ${leagueArea(widget.id)}', style: const TextStyle(fontSize: 12, color: mute, height: 1.3)),
                ]),
              ),
              OutlinedButton(
                onPressed: () => store.toggle('L:${widget.id}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: greenL,
                  backgroundColor: f ? const Color(0xFF0E1D14) : Colors.transparent,
                  side: const BorderSide(color: greenBorder),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 36),
                ),
                child: Text(f ? t('متابَعة ✓', 'Following ✓') : t('متابعة', 'Follow'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
            ]),
          ),
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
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
    return ListView(padding: const EdgeInsets.only(top: 12), children: [boxCard(child: Column(children: [for (final g in ms) MatchRow(g: g)]))]);
  }

  Widget topScorers() {
    if (loadingSc) return const Center(child: CircularProgressIndicator(color: greenL));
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

    return ListView(padding: const EdgeInsets.only(top: 12, bottom: 16), children: [
      boxCard(
        child: Column(children: [
          for (var i = 0; i < ls.length && i < 25; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
              child: Row(children: [
                SizedBox(width: 24, child: Text('${i + 1}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: mute))),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${ls[i]['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    Text(
                      '${ls[i]['athlete']?['team']?['displayName'] ?? ''} · ${t('مباريات', 'Apps')} ${statOf(ls[i]['athlete'], 'appearances')} · ${t('صناعة', 'Ast')} ${statOf(ls[i]['athlete'], 'goalAssists')}',
                      style: const TextStyle(fontSize: 11, color: mute),
                    ),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: headerBg, borderRadius: BorderRadius.circular(10)),
                  child: Text('${(ls[i]['value'] is num) ? (ls[i]['value'] as num).toInt() : ls[i]['value']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: greenL)),
                ),
              ]),
            ),
        ]),
      ),
    ]);
  }

  Widget table() {
    if (loading) return const Center(child: CircularProgressIndicator(color: greenL));
    final ch = standings?['children'] as List?;
    final groups = (ch != null && ch.isNotEmpty) ? ch : (standings == null ? [] : [standings]);
    final notes = <String, Color>{};
    final out = <Widget>[];
    const h = TextStyle(fontSize: 11, color: mute);
    for (final g in groups) {
      final ents = ((g?['standings']?['entries'] as List?) ?? []).toList()
        ..sort((a, b) => (int.tryParse(stat(a, 'rank')) ?? 0).compareTo(int.tryParse(stat(b, 'rank')) ?? 0));
      if (ents.isEmpty) continue;
      out.add(boxCard(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Column(children: [
          if (groups.length > 1) Padding(padding: const EdgeInsets.all(10), child: Text('${g['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w500))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
            child: Row(children: [
              const SizedBox(width: 24, child: Text('#', textAlign: TextAlign.center, style: h)),
              const SizedBox(width: 6),
              Expanded(child: Text(t('الفريق', 'Team'), style: h)),
              SizedBox(width: 30, child: Text(t('لعب', 'P'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('ف', 'W'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('ت', 'D'), textAlign: TextAlign.center, style: h)),
              SizedBox(width: 28, child: Text(t('خ', 'L'), textAlign: TextAlign.center, style: h)),
              const SizedBox(width: 36, child: Text('+/-', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text(t('ن', 'Pts'), textAlign: TextAlign.center, style: h)),
            ]),
          ),
          for (var i = 0; i < ents.length; i++) row(ents[i], i, notes),
        ]),
      ));
    }
    if (out.isEmpty) return ListView(children: [emptyMsg(t('الترتيب غير متوفر لهذي البطولة.', 'Table not available.'))]);
    out.add(Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Wrap(spacing: 14, runSpacing: 8, children: [
        for (final e in notes.entries)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: e.value, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 5),
            Text(e.key, style: const TextStyle(fontSize: 11, color: mute)),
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
    const c = TextStyle(fontSize: 12, color: gray);
    return InkWell(
      onTap: tm is Map ? () => store.toggle(tid, team: tm) : null,
      child: Container(
        height: 40,
        decoration: BoxDecoration(color: fav ? green.withValues(alpha: .15) : null, border: const Border(bottom: BorderSide(color: rowLine))),
        child: Row(children: [
          Container(width: 3, margin: const EdgeInsets.symmetric(vertical: 8), color: nc ?? Colors.transparent),
          const SizedBox(width: 7),
          SizedBox(width: 24, child: Text(stat(en, 'rank').isEmpty ? '${i + 1}' : stat(en, 'rank'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          const SizedBox(width: 6),
          Expanded(
            child: Row(children: [
              logo(lg, 20, fallback: name.isEmpty ? '' : name.substring(0, 1)),
              const SizedBox(width: 6),
              Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              if (fav) const Icon(Icons.favorite, size: 12, color: greenL),
            ]),
          ),
          SizedBox(width: 30, child: Text(stat(en, 'gamesPlayed'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'wins'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'ties'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 28, child: Text(stat(en, 'losses'), textAlign: TextAlign.center, style: c)),
          SizedBox(width: 36, child: Text(stat(en, 'pointDifferential'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: c)),
          SizedBox(width: 30, child: Text(stat(en, 'points'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(width: 10),
        ]),
      ),
    );
  }
}

// =====================================================================
// متابعاتي
// =====================================================================
class FollowingScreen extends StatefulWidget {
  const FollowingScreen({super.key});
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
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('متابعاتي', 'Following'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
              Text(t('الفرق اللي تتابعها', 'Teams you follow'), style: const TextStyle(fontSize: 12, color: mute)),
            ]),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTeamPage())),
            icon: const Icon(Icons.add, size: 18),
            label: Text(t('إضافة فريق', 'Add team'), style: const TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(foregroundColor: greenL, side: const BorderSide(color: greenBorder), shape: const StadiumBorder(), minimumSize: const Size(0, 36)),
          ),
        ]),
      ),
      if (ids.isEmpty)
        emptyMsg(t('ما تتابع أي فريق بعد.\nاضغط "إضافة فريق"، أو افتح أي مباراة واضغط "متابعة" تحت الفريق.', 'You are not following any team yet.\nTap "Add team", or open a match and tap "Follow".'))
      else ...[
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Text(t('فرقي', 'My teams'), style: const TextStyle(fontSize: 13, color: mute))),
        SizedBox(
          height: 92,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            for (final id in ids)
              SizedBox(
                width: 76,
                child: Column(children: [
                  Container(
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: card, shape: BoxShape.circle, border: Border.all(color: greenBorder, width: 2)),
                    child: logo('${store.teams[id]?['logo'] ?? ''}', 36),
                  ),
                  const SizedBox(height: 6),
                  Text('${store.teams[id]?['n'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                ]),
              ),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(t('مبارياتهم', 'Their matches'), style: const TextStyle(fontSize: 13, color: mute))),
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
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 6),
          child: Row(children: [
            logo('${meta?['logo'] ?? ''}', 28),
            const SizedBox(width: 10),
            Expanded(child: Text('${meta?['n'] ?? ''}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            IconButton(
              tooltip: t('إلغاء المتابعة', 'Unfollow'),
              onPressed: () => store.toggle(id),
              icon: const Icon(Icons.notifications_active_outlined, color: greenL, size: 20),
            ),
          ]),
        ),
        if (today != null)
          MatchRow(g: today)
        else if (nextEv != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              Text(t('القادمة', 'Next'), style: const TextStyle(fontSize: 11, color: mute)),
              const SizedBox(width: 10),
              Expanded(child: Text('${nextEv['name'] ?? nextEv['shortName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              Text(() {
                final d = (DateTime.tryParse('${nextEv['date']}') ?? DateTime.now()).toLocal();
                return '${d.day}/${d.month} ${hm(d)}';
              }(), style: const TextStyle(fontSize: 12, color: gray)),
            ]),
          ),
        if (form.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              Text(t('آخر 5', 'Last 5'), style: const TextStyle(fontSize: 11, color: mute)),
              const Spacer(),
              ...form.map(formChip),
            ]),
          ),
      ]),
    );
  }
}

class AddTeamPage extends StatefulWidget {
  const AddTeamPage({super.key});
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
      appBar: AppBar(title: Text(t('إضافة فريق', 'Add team'), style: const TextStyle(fontSize: 17))),
      body: Column(children: [
        SizedBox(
          height: 48,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), children: [
            for (final l in leagues)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(isEn ? l[2] : l[1], style: TextStyle(fontSize: 12, color: league == l[0] ? Colors.white : gray)),
                  selected: league == l[0],
                  showCheckmark: false,
                  selectedColor: green,
                  backgroundColor: chip,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  onSelected: (_) {
                    league = l[0];
                    fetch();
                  },
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: t('ابحث عن فريق', 'Search team'),
              prefixIcon: const Icon(Icons.search, color: mute),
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
              ? const Center(child: CircularProgressIndicator(color: greenL))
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
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String tab = 'all';
  List news = [], transfers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    final ls = ['eng.1', 'esp.1', 'ita.1', 'uefa.champions'];
    final res = await Future.wait(ls.map((l) async {
      try {
        final j = await getJson('$api$l/news?limit=12');
        return ((j['articles'] as List?) ?? []).map((a) => {'a': a, 'l': l}).toList();
      } catch (_) {
        return <Map<String, dynamic>>[];
      }
    }));
    news = [for (final r in res) ...r]..sort((a, b) => '${(b as Map)['a']['published']}'.compareTo('${(a as Map)['a']['published']}'));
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

  String ago(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    final m = DateTime.now().difference(d.toLocal()).inMinutes;
    if (m < 60) return t('منذ $m دقيقة', '${m}m ago');
    if (m < 1440) return t('منذ ${m ~/ 60} ساعة', '${m ~/ 60}h ago');
    return t('منذ ${m ~/ 1440} يوم', '${m ~/ 1440}d ago');
  }

  @override
  Widget build(BuildContext context) {
    final showNews = tab != 'tr', showTr = tab != 'news';
    final top = news.isNotEmpty ? news.first : null;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('آخر الأخبار والانتقالات', 'News & Transfers'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
              Text(t('من ESPN · الأخبار بالإنجليزي', 'From ESPN'), style: const TextStyle(fontSize: 12, color: mute)),
            ]),
          ),
        ]),
      ),
      Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: navLine))),
        child: Row(children: [
          underlineTab(t('الكل', 'All'), tab == 'all', () => setState(() => tab = 'all'), inset: 30),
          underlineTab(t('الأخبار', 'News'), tab == 'news', () => setState(() => tab = 'news'), inset: 30),
          underlineTab(t('الانتقالات', 'Transfers'), tab == 'tr', () => setState(() => tab = 'tr'), inset: 30),
        ]),
      ),
      Expanded(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: greenL))
            : RefreshIndicator(
                color: greenL,
                onRefresh: fetch,
                child: ListView(padding: const EdgeInsets.only(bottom: 16, top: 10), children: [
                  if (showNews && top != null) topStory(top),
                  if (showTr) ...[
                    sectionTitle(t('آخر الانتقالات', 'Latest transfers')),
                    if (transfers.isEmpty)
                      boxCard(
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          const Icon(Icons.swap_horiz, color: greenL),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t('ماكو انتقالات مسجلة هسه. تفتح سوق الانتقالات الشتوية بشهر يناير.', 'No transfers recorded right now. The winter window opens in January.'), style: const TextStyle(fontSize: 12, color: mute, height: 1.6))),
                        ]),
                      )
                    else
                      boxCard(margin: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: Column(children: [for (final x in transfers.take(15)) transferRow(x)])),
                  ],
                  if (showNews) ...[
                    sectionTitle(t('آخر الأخبار', 'Latest news')),
                    if (news.length <= 1) emptyMsg(t('ماكو أخبار هسه.', 'No news right now.')),
                    boxCard(margin: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: Column(children: [for (final n in news.skip(1).take(30)) newsRow(n)])),
                  ],
                ]),
              ),
      ),
    ]);
  }

  void openArticle(dynamic a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        maxChildSize: .95,
        builder: (_, sc) => ListView(controller: sc, padding: const EdgeInsets.all(18), children: [
          if ((a['images'] as List?)?.isNotEmpty == true)
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network('${a['images'][0]['url']}', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox())),
          const SizedBox(height: 14),
          Text('${a['headline'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4)),
          const SizedBox(height: 8),
          Text(ago('${a['published']}'), style: const TextStyle(fontSize: 12, color: mute)),
          const SizedBox(height: 12),
          Text('${a['description'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 14),
          SelectableText('${a['links']?['web']?['href'] ?? ''}', style: const TextStyle(fontSize: 11, color: mute)),
        ]),
      ),
    );
  }

  Widget topStory(dynamic n) {
    final a = n['a'];
    final img = (a['images'] as List?)?.isNotEmpty == true ? '${a['images'][0]['url']}' : null;
    return GestureDetector(
      onTap: () => openArticle(a),
      child: boxCard(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: img == null ? Container(color: headerBg) : Image.network(img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: headerBg)),
            ),
            PositionedDirectional(
              top: 10,
              start: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: flagRed, borderRadius: BorderRadius.circular(10)),
                child: Text(t('الخبر الأبرز', 'Top story'), style: const TextStyle(fontSize: 11, color: Colors.white)),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(leagueName('${n['l']}'), style: const TextStyle(fontSize: 11, color: greenL)),
              const SizedBox(height: 4),
              Text('${a['headline'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.4)),
              const SizedBox(height: 6),
              Text(ago('${a['published']}'), style: const TextStyle(fontSize: 11, color: mute)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget newsRow(dynamic n) {
    final a = n['a'];
    final img = (a['images'] as List?)?.isNotEmpty == true ? '${a['images'][0]['url']}' : null;
    return InkWell(
      onTap: () => openArticle(a),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 84,
              height: 64,
              child: img == null ? Container(color: headerBg, child: const Icon(Icons.article_outlined, color: mute)) : Image.network(img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: headerBg)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(leagueName('${n['l']}'), style: const TextStyle(fontSize: 11, color: greenL)),
              const SizedBox(height: 2),
              Text('${a['headline'] ?? ''}', maxLines: 3, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 4),
              Text(ago('${a['published']}'), style: const TextStyle(fontSize: 11, color: mute)),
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
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(who.isEmpty ? '${x['description'] ?? ''}' : who, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          if (fee.isNotEmpty && fee != 'null') Text(fee, style: const TextStyle(fontSize: 12, color: greenL)),
        ]),
        if (from.isNotEmpty || to.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(children: [
              Flexible(child: Text(from, style: const TextStyle(fontSize: 12, color: mute))),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Icon(isEn ? Icons.arrow_forward : Icons.arrow_back, size: 14, color: greenL)),
              Flexible(child: Text(to, style: const TextStyle(fontSize: 12))),
            ]),
          ),
      ]),
    );
  }
}
// =====================================================================
// الإحصائيات
// =====================================================================
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  static const ids = ['eng.1', 'esp.1', 'ita.1', 'ger.1', 'fra.1', 'uefa.champions', 'ksa.1'];
  String league = 'eng.1';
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
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
          TextButton(onPressed: onMore, style: TextButton.styleFrom(foregroundColor: greenL, visualDensity: VisualDensity.compact), child: Text(more, style: const TextStyle(fontSize: 12))),
        ]),
      );

  Widget rankBox(int r) => SizedBox(width: 22, child: Text('$r', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: r == 1 ? greenL : mute, fontWeight: r == 1 ? FontWeight.w600 : FontWeight.w400)));

  Widget valueChip(String v, String unit, {bool first = false}) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: first ? greenL : txt, height: 1.1)),
        Text(unit, style: const TextStyle(fontSize: 10, color: mute)),
      ]);

  Widget playersCard(String title, String unit, List ls) {
    if (ls.isEmpty) return const SizedBox();
    return boxCard(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(children: [
        header(title, t('عرض الكل', 'See all'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league, initialTab: 2)))),
        for (var i = 0; i < ls.length && i < 5; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Row(children: [
              rankBox(i + 1),
              const SizedBox(width: 8),
              logo((ls[i]['athlete']?['team']?['logos'] as List?)?.isNotEmpty == true ? '${ls[i]['athlete']['team']['logos'][0]['href']}' : null, 30,
                  fallback: '${ls[i]['athlete']?['displayName'] ?? ' '}'.substring(0, 1)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${ls[i]['athlete']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                  Text('${ls[i]['athlete']?['team']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: mute)),
                ]),
              ),
              valueChip('${(ls[i]['value'] is num) ? (ls[i]['value'] as num).toInt() : ls[i]['value']}', unit, first: i == 0),
            ]),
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(t('الإحصائيات', 'Stats'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
          const SizedBox(width: 10),
          if (season.isNotEmpty && season != 'null') Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(season, style: const TextStyle(fontSize: 12, color: mute))),
        ]),
      ),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), children: [
          for (final id in ids)
            pillButton(leagueName(id), selected: league == id, onTap: () {
              league = id;
              fetch();
            }),
        ]),
      ),
      Expanded(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: greenL))
            : ListView(padding: const EdgeInsets.only(top: 8, bottom: 16), children: [
                if (scorers.isEmpty && assists.isEmpty && ents.isEmpty) emptyMsg(t('الإحصائيات غير متوفرة لهذي البطولة.', 'Stats not available for this league.')),
                playersCard(t('الهدافون', 'Top scorers'), t('هدف', 'goals'), scorers),
                playersCard(t('صناع الأهداف', 'Top assists'), t('صناعة', 'assists'), assists),
                if (byGoals.isNotEmpty)
                  boxCard(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(children: [
                      header(t('أكثر الفرق تسجيلاً', 'Most goals scored'), t('عرض الكل', 'See all'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league)))),
                      for (var i = 0; i < byGoals.length && i < 5; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
                          child: Row(children: [
                            rankBox(i + 1),
                            const SizedBox(width: 8),
                            logo(teamLogoOf(byGoals[i]), 26),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(teamOf(byGoals[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                                const SizedBox(height: 5),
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
                            const SizedBox(width: 12),
                            Text('${statNum(byGoals[i], 'pointsFor').toInt()}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: i == 0 ? greenL : txt)),
                          ]),
                        ),
                    ]),
                  ),
                if (byRank.isNotEmpty)
                  boxCard(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(children: [
                      header(t('الترتيب', 'Table'), t('الترتيب الكامل', 'Full table'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league)))),
                      for (var i = 0; i < byRank.length && i < 4; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
                          child: Row(children: [
                            rankBox(i + 1),
                            const SizedBox(width: 8),
                            logo(teamLogoOf(byRank[i]), 26),
                            const SizedBox(width: 10),
                            Expanded(child: Text(teamOf(byRank[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14))),
                            Text('${t('لعب', 'P')} ${statNum(byRank[i], 'gamesPlayed').toInt()}', style: const TextStyle(fontSize: 12, color: mute)),
                            const SizedBox(width: 14),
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
  const MatchPage({super.key, required this.game});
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

  @override
  void initState() {
    super.initState();
    fetch();
    if (m.isLive) timer = Timer.periodic(const Duration(seconds: 30), (_) => fetch());
    store.addListener(_r);
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    store.removeListener(_r);
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      sm = await getJson('$api${m.leagueId}/summary?event=${m.id}');
    } catch (_) {}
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
    final venue = '${sm?['gameInfo']?['venue']?['fullName'] ?? m.venue}';
    final sub = [if (round.isNotEmpty && round != 'null') t('الجولة $round', 'Round $round'), if (venue.isNotEmpty) venue].join(' · ');
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const FlagStrip(),
          Container(
            color: headerBg,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
            child: Column(children: [
              SizedBox(
                height: 52,
                child: Row(children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(isEn ? Icons.chevron_left : Icons.chevron_right, color: txt)),
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(m.leagueName_, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.25)),
                      if (sub.isNotEmpty)
                        Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFFA9B8AF), height: 1.25)),
                    ]),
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
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(children: [
                      if (state == 'pre')
                        Text(hm(m.date), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600, height: 1))
                      else
                        ScoreText(scoreOf('home'), scoreOf('away'), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w500, height: 1)),
                      const SizedBox(height: 8),
                      if (state == 'in')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFF3A1519), borderRadius: BorderRadius.circular(10)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            liveDot(s: 6),
                            const SizedBox(width: 6),
                            Text(clock, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFFF8A91))),
                          ]),
                        )
                      else
                        Text(state == 'pre' ? '${wd(m.date)} ${dm(m.date)}' : t('انتهت', 'Full-time'), style: const TextStyle(fontSize: 12, color: Color(0xFFA9B8AF))),
                    ]),
                  ),
                ),
                Expanded(child: teamHead(m.away)),
              ]),
            ]),
          ),
          // التبويبات
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF222826)))),
            padding: const EdgeInsets.symmetric(horizontal: 8),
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
                          const Positioned(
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
                ? const Center(child: CircularProgressIndicator(color: greenL))
                : RefreshIndicator(
                    color: greenL,
                    onRefresh: fetch,
                    child: ListView(padding: const EdgeInsets.fromLTRB(0, 8, 0, 20), children: [
                      safe(() => switch (tab) {
                            'stats' => stats(),
                            'lineup' => lineup(),
                            'h2h' => h2h(),
                            'comm' => commentary(),
                            _ => events(),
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
      GestureDetector(onLongPress: () => store.toggle(id, team: tm['team']), child: teamLogo(tm, 56)),
      const SizedBox(height: 6),
      Text(teamName(tm), textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.3)),
      if (sc.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(sc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFFA9B8AF), height: 1.5)),
        ),
      const SizedBox(height: 6),
      GestureDetector(
        onTap: () => store.toggle(id, team: tm['team']),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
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

  // ----- الأحداث -----
  Widget events() {
    final evs = keyEvents.reversed.toList(); // الأحدث فوق
    final rows = <Widget>[];
    for (final e in evs) {
      final team = e['team'];
      final type = '${e['type']?['text'] ?? ''}';
      final lt = type.toLowerCase();
      final clk = '${e['clock']?['displayValue'] ?? ''}';
      if (team == null || team is! Map) {
        rows.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(children: [
            const Expanded(child: Divider(color: divider)),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(isEn ? type : (eventNames[type] ?? type), style: const TextStyle(fontSize: 11, color: mute))),
            const Expanded(child: Divider(color: divider)),
          ]),
        ));
        continue;
      }
      final n = names(e);
      IconData icon;
      Color col;
      String title, sub = '';
      if (e['scoringPlay'] == true) {
        icon = icBall;
        col = greenL;
        title = '${t('هدف', 'Goal')} · ${n.isEmpty ? '' : n.first}';
        if (e['penaltyKick'] == true || lt.contains('penalty')) {
          sub = t('ركلة جزاء', 'Penalty');
        } else if (e['ownGoal'] == true || lt.contains('own')) {
          sub = t('هدف ذاتي', 'Own goal');
        } else if (n.length > 1) {
          sub = '${t('صناعة', 'Assist')} ${n[1]}';
        }
      } else if (lt.contains('substitution') || e['substitution'] == true) {
        icon = Icons.swap_vert;
        col = subBlue;
        title = t('تبديل', 'Substitution');
        sub = n.length >= 2 ? '${t('دخول', 'In')} ${n[0]} · ${t('خروج', 'Out')} ${n[1]}' : n.join('، ');
      } else if (lt.contains('red') || e['redCard'] == true) {
        icon = Icons.crop_portrait;
        col = live;
        title = t('بطاقة حمراء', 'Red card');
        sub = n.join('، ');
      } else if (lt.contains('yellow') || e['yellowCard'] == true) {
        icon = Icons.crop_portrait;
        col = yellowCard;
        title = t('بطاقة صفراء', 'Yellow card');
        sub = n.join('، ');
      } else {
        icon = Icons.circle_outlined;
        col = mute;
        title = type;
        sub = n.join('، ');
      }
      final isHome = '${team['id']}' == homeId;
      final content = Row(
        mainAxisAlignment: isHome ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isHome) ...[Icon(icon, size: 18, color: col), const SizedBox(width: 8)],
          Flexible(
            child: Column(crossAxisAlignment: isHome ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.3)),
              if (sub.isNotEmpty) Text(sub, textAlign: isHome ? TextAlign.start : TextAlign.end, style: const TextStyle(fontSize: 11, color: mute, height: 1.3)),
            ]),
          ),
          if (!isHome) ...[const SizedBox(width: 8), Icon(icon, size: 18, color: col)],
        ],
      );
      rows.add(Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Expanded(child: isHome ? content : const SizedBox()),
          SizedBox(
            width: 52,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(minWidth: 36),
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: chip, borderRadius: BorderRadius.circular(12)),
                child: Text(clk, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
          Expanded(child: isHome ? const SizedBox() : content),
        ]),
      ));
    }
    return Column(children: [
      if (rows.isEmpty) emptyMsg(state == 'pre' ? t('المباراة بعدها ما بدت.', 'Match has not started.') : t('ماكو أحداث مسجلة لحد الآن.', 'No events yet.')) else ...rows,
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

  Widget infoCard() {
    final gi = sm?['gameInfo'];
    final venue = '${gi?['venue']?['fullName'] ?? m.venue}';
    final city = gi?['venue']?['address']?['city'];
    final att = gi?['attendance'];
    final refs = (gi?['officials'] as List?) ?? [];
    final ref = refs.isNotEmpty ? (refs.first['displayName'] ?? refs.first['fullName']) : null;
    Widget row(IconData i, String l, String v) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(children: [
            Icon(i, size: 18, color: greenL),
            const SizedBox(width: 10),
            Text(l, style: const TextStyle(fontSize: 12, color: mute)),
            const SizedBox(width: 12),
            Expanded(child: Text(v, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          ]),
        );
    return boxCard(
      bordered: true,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(children: [
        row(Icons.event_outlined, t('الموعد', 'Date'), '${wd(m.date)} ${dm(m.date)} · ${hm(m.date)}'),
        if (venue.isNotEmpty) row(Icons.stadium_outlined, t('الملعب', 'Venue'), city != null ? '$venue، $city' : venue),
        if (ref != null) row(Icons.sports_outlined, t('الحكم', 'Referee'), '$ref'),
        if (att != null && '$att' != '0') row(Icons.groups_outlined, t('الحضور', 'Attendance'), '$att'),
      ]),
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
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            logo('${tm['team']?['logo'] ?? ''}', 26),
            const SizedBox(width: 10),
            Expanded(child: Text('${x.first['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            Text('${cat['displayName'] ?? ''}: ${x.first['displayValue'] ?? ''}', style: const TextStyle(fontSize: 11, color: mute)),
          ]),
        ));
      }
    }
    if (rows.isEmpty) return const SizedBox();
    return boxCard(
      bordered: true,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('أبرز اللاعبين', 'Top players'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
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
    final am = <String, String>{};
    for (final s in (a['statistics'] as List? ?? [])) {
      am['${s['name']}'] = '${s['displayValue'] ?? ''}';
    }
    final rows = <Widget>[];
    for (final s in (h['statistics'] as List? ?? [])) {
      final n = '${s['name']}';
      if (!am.containsKey(n) || !statNames.containsKey(n)) continue;
      final hv = '${s['displayValue'] ?? ''}', av = am[n]!;
      final hn = double.tryParse(hv.replaceAll('%', '')) ?? 0, an = double.tryParse(av.replaceAll('%', '')) ?? 0;
      final tot = hn + an;
      final hw = tot == 0 ? 0.0 : hn / tot, aw = tot == 0 ? 0.0 : an / tot;
      final label = isEn ? (statNamesEn[n] ?? n) : statNames[n]!;
      final hvs = n == 'possessionPct' ? '${hv.replaceAll('%', '')}%' : hv;
      final avs = n == 'possessionPct' ? '${av.replaceAll('%', '')}%' : av;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(children: [
          Row(children: [
            Text(hvs, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: mute))),
            Text(avs, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: bar(hw, greenL, AlignmentDirectional.centerStart)),
            const SizedBox(width: 4),
            Expanded(child: bar(aw, gray, AlignmentDirectional.centerEnd)),
          ]),
        ]),
      ));
    }
    if (rows.isEmpty) return emptyMsg(t('الإحصائيات غير متوفرة لهذي المباراة.', 'Stats not available.'));
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: rows));
  }

  Widget bar(double f, Color c, AlignmentGeometry al) => Container(
        height: 7,
        decoration: BoxDecoration(color: const Color(0xFF1C211E), borderRadius: BorderRadius.circular(4)),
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

  List<List<dynamic>>? lines(dynamic r) {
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

  Widget lineup() {
    final rs = rosters;
    if (rs.isEmpty) return emptyMsg(t('التشكيلة تنزل عادةً قبل المباراة بساعة.', 'Lineups usually come an hour before kick-off.'));
    final i = side >= rs.length ? 0 : side;
    final r = rs[i];
    final ls = lines(r);
    final list = (r['roster'] as List?) ?? [];
    final subs = list.where((p) => p['starter'] != true).toList()..sort((x, y) => (x['subbedIn'] == true ? 0 : 1) - (y['subbedIn'] == true ? 0 : 1));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (rs.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              for (var k = 0; k < rs.length && k < 2; k++) pillButton('${rs[k]['team']?['shortDisplayName'] ?? rs[k]['team']?['displayName'] ?? ''}', selected: k == i, onTap: () => setState(() => side = k)),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Text('${r['team']?['displayName'] ?? ''}${r['formation'] != null ? ' · ${r['formation']}' : ''}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const Spacer(),
            if (state != 'pre') Text(t('التقييم تقديري', 'Estimated ratings'), style: const TextStyle(fontSize: 12, color: mute)),
          ]),
        ),
        if (ls != null) pitch(ls),
        const SizedBox(height: 12),
        if (ls == null) ...[
          Text(t('الأساسيين', 'Starters'), style: const TextStyle(fontSize: 12, color: mute)),
          for (final p in list.where((p) => p['starter'] == true)) playerRow(p),
          const SizedBox(height: 10),
        ],
        if (subs.isNotEmpty) ...[
          Text(t('الاحتياط', 'Substitutes'), style: const TextStyle(fontSize: 12, color: mute)),
          for (final p in subs) playerRow(p),
        ],
      ]),
    );
  }

  Widget pitch(List<List<dynamic>> ls) => Container(
        decoration: BoxDecoration(color: const Color(0xFF14532D), borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: PitchLines(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
            child: Column(children: [
              for (final row in ls.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [for (final p in row) pitchPlayer(p)]),
                ),
            ]),
          ),
        ),
      );

  Widget pitchPlayer(dynamic p) {
    final r = rating(p);
    final mk = marks(p);
    return GestureDetector(
      onTap: () => showPlayer(p),
      child: SizedBox(
        width: 72,
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: txt, shape: BoxShape.circle),
              child: Text('${p['jersey'] ?? ''}', style: const TextStyle(color: bg, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
            if (r != null)
              Positioned(
                top: -6,
                left: -14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
                  child: Text(r.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                ),
              ),
            if (mk['g']! > 0) const Positioned(top: -6, right: -8, child: Icon(icBall, size: 15, color: Colors.white)),
            if (mk['r']! > 0 || mk['y']! > 0)
              Positioned(
                bottom: -2,
                right: -4,
                child: Container(width: 8, height: 11, decoration: BoxDecoration(color: mk['r']! > 0 ? live : yellowCard, borderRadius: BorderRadius.circular(1.5))),
              ),
            if (p['subbedOut'] == true) const Positioned(bottom: -4, left: -6, child: Icon(Icons.south, size: 13, color: liveT)),
          ]),
          const SizedBox(height: 3),
          Text(lastName('${p['athlete']?['displayName'] ?? ''}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget playerRow(dynamic p) {
    final r = rating(p);
    final pos = '${p['position']?['abbreviation'] ?? ''}';
    return InkWell(
      onTap: () => showPlayer(p),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
        child: Row(children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Color(0xFF26302B), shape: BoxShape.circle),
            child: Text('${p['jersey'] ?? ''}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          if (p['subbedIn'] == true) const Icon(Icons.north, size: 15, color: greenL),
          const SizedBox(width: 6),
          Text((isEn ? posNamesEn : posNames)[pos.isEmpty ? '' : pos[0]] ?? pos, style: const TextStyle(fontSize: 11, color: mute)),
          if (r != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
              child: Text(r.toStringAsFixed(1), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ]),
      ),
    );
  }

  void showPlayer(dynamic p) {
    final r = rating(p);
    final rows = <Widget>[];
    for (final s in (p['stats'] as List?) ?? []) {
      final l = (isEn ? playerStatNamesEn : playerStatNames)['${s['name']}'];
      if (l == null) continue;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [Text(l, style: const TextStyle(color: mute)), const Spacer(), Text('${s['displayValue'] ?? s['value'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))]),
      ));
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .75),
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(18), children: [
            Row(children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: txt, shape: BoxShape.circle),
                child: Text('${p['jersey'] ?? ''}', style: const TextStyle(color: bg, fontSize: 18, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
              if (r != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(10)),
                  child: Text(r.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ),
            ]),
            const SizedBox(height: 8),
            const Divider(color: divider),
            if (rows.isEmpty) emptyMsg(t('ماكو إحصائيات لهذا اللاعب بهذي المباراة.', 'No stats for this player.')) else ...rows,
          ]),
        ),
      ),
    );
  }

  // ----- المواجهات + الفورمة -----
  Widget h2h() {
    final groups = (sm?['headToHeadGames'] as List?) ?? [];
    final evs = <dynamic>[];
    String? refTeam;
    for (final g in groups) {
      if (g is Map && g['events'] is List) {
        evs.addAll(g['events'] as List);
        refTeam ??= '${g['team']?['id'] ?? ''}';
      }
    }
    var w = 0, d = 0, l = 0;
    for (final e in evs) {
      final r = '${e['gameResult'] ?? ''}';
      if (r == 'W') w++;
      if (r == 'D') d++;
      if (r == 'L') l++;
    }
    final refIsHome = refTeam == homeId;
    final hw = refIsHome ? w : l, aw = refIsHome ? l : w;
    final out = <Widget>[];
    if (evs.isNotEmpty) {
      out.add(boxCard(
        padding: const EdgeInsets.all(14),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          Column(children: [Text('$hw', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: greenL)), Text('${t('فوز', 'Wins')} ${m.homeName}', style: const TextStyle(fontSize: 12, color: mute))]),
          Column(children: [Text('$d', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)), Text(t('تعادل', 'Draws'), style: const TextStyle(fontSize: 12, color: mute))]),
          Column(children: [Text('$aw', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: gray)), Text('${t('فوز', 'Wins')} ${m.awayName}', style: const TextStyle(fontSize: 12, color: mute))]),
        ]),
      ));
      for (final e in evs.take(8)) {
        final dt = DateTime.tryParse('${e['gameDate']}')?.toLocal();
        out.add(Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
          child: Row(children: [
            SizedBox(width: 74, child: Text(dt == null ? '' : '${two(dt.month)}/${dt.year}', style: const TextStyle(fontSize: 12, color: mute))),
            Expanded(child: Text('${e['atVs'] == '@' ? t('خارج', 'Away') : t('أرض', 'Home')} · ${e['competitionName'] ?? e['leagueName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
            Text('${e['score'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ));
      }
    }
    // الفورمة: آخر 5 مباريات
    final last = (sm?['lastFiveGames'] as List?) ?? [];
    for (final tm in last) {
      final es = (tm['events'] as List?) ?? [];
      if (es.isEmpty) continue;
      out.add(sectionTitle('${t('آخر مباريات', 'Last matches:')} ${tm['team']?['displayName'] ?? ''}'));
      out.add(boxCard(
        child: Column(children: [
          for (final e in es)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
              child: Row(children: [
                formChip('${e['gameResult'] ?? ''}'),
                const SizedBox(width: 10),
                logo('${e['opponentLogo'] ?? ''}', 20),
                const SizedBox(width: 8),
                Expanded(child: Text('${e['atVs'] == '@' ? t('خارج ضد', 'at') : t('ضد', 'vs')} ${e['opponent']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                Text('${e['score'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ),
        ]),
      ));
    }
    if (out.isEmpty) return emptyMsg(t('ماكو بيانات مواجهات لهذي المباراة.', 'No head-to-head data.'));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  // ----- التعليق -----
  Widget commentary() {
    final cs = ((sm?['commentary'] as List?) ?? []).reversed.toList();
    if (cs.isEmpty) return emptyMsg(t('التعليق غير متوفر لهذي المباراة.', 'No commentary.'));
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 6), child: Text(t('التعليق من المصدر بالإنجليزي · الأحدث فوق', 'Latest first'), style: const TextStyle(fontSize: 11, color: mute))),
      for (final c in cs.take(80))
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c['play']?['scoringPlay'] == true ? const Color(0xFF13261B) : card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 42, child: Text('${c['time']?['displayValue'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: greenL))),
            Expanded(child: Text('${c['text'] ?? ''}', textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: const TextStyle(fontSize: 12.5, height: 1.5))),
          ]),
        ),
    ]);
  }
}

// خطوط الملعب
class PitchLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF2F7A4E)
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
