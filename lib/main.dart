import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// =====================================================================
// تطبيق "هدف" — حسب تصميم الواجهات (أخضر غامق + شريط العلم)
// =====================================================================

// ----- الألوان من التصميم -----
const bg = Color(0xFF0E1110);
const card = Color(0xFF151917);
const card2 = Color(0xFF171B19);
const chip = Color(0xFF1A1F1C);
const border = Color(0xFF232926);
const divider = Color(0xFF1F2421);
const headerBg = Color(0xFF13261B);
const navBg = Color(0xFF121614);
const green = Color(0xFF157A41);
const greenL = Color(0xFF3DD17A);
const greenBorder = Color(0xFF2E5A40);
const live = Color(0xFFFF4D57);
const liveT = Color(0xFFFF7A82);
const liveBg = Color(0xFF2A1416);
const liveBorder = Color(0xFF5A2228);
const txt = Color(0xFFF2F4F3);
const mute = Color(0xFF9AA39E);
const faint = Color(0xFF5F6863);
const gray = Color(0xFFC9D1CC);
const flagRed = Color(0xFFCE1126);
const flagGreen = Color(0xFF1E9E55);
const yellowCard = Color(0xFFFACC15);
const subBlue = Color(0xFF60A5FA);

const appName = 'هدف';
const api = 'https://site.api.espn.com/apis/site/v2/sports/soccer/';
const iraqId = '4375';
const weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

// البطولات المتوفرة بمصدر البيانات (ESPN). الدوري العراقي غير متوفر بهذا المصدر.
const leagues = <List<String>>[
  ['fifa.world', 'كأس العالم', 'دولي'],
  ['fifa.worldq.afc', 'تصفيات آسيا لكأس العالم', 'آسيا'],
  ['afc.asian.cup', 'كأس آسيا', 'آسيا'],
  ['afc.champions', 'أبطال آسيا للنخبة', 'آسيا'],
  ['fifa.friendly', 'مباريات ودية دولية', 'دولي'],
  ['uefa.champions', 'دوري أبطال أوروبا', 'أوروبا'],
  ['eng.1', 'الدوري الإنجليزي', 'إنجلترا'],
  ['esp.1', 'الدوري الإسباني', 'إسبانيا'],
  ['ita.1', 'الدوري الإيطالي', 'إيطاليا'],
  ['ger.1', 'الدوري الألماني', 'ألمانيا'],
  ['fra.1', 'الدوري الفرنسي', 'فرنسا'],
  ['ksa.1', 'الدوري السعودي', 'السعودية'],
  ['uefa.europa', 'الدوري الأوروبي', 'أوروبا'],
  ['uefa.europa.conf', 'دوري المؤتمر', 'أوروبا'],
  ['por.1', 'الدوري البرتغالي', 'البرتغال'],
  ['ned.1', 'الدوري الهولندي', 'هولندا'],
  ['tur.1', 'الدوري التركي', 'تركيا'],
  ['usa.1', 'الدوري الأمريكي', 'أمريكا'],
  ['eng.fa', 'كأس الاتحاد الإنجليزي', 'إنجلترا'],
  ['esp.copa_del_rey', 'كأس ملك إسبانيا', 'إسبانيا'],
  ['ita.coppa_italia', 'كأس إيطاليا', 'إيطاليا'],
];

const statNames = {
  'possessionPct': 'الاستحواذ',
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
const posNames = {'G': 'حارس', 'D': 'مدافع', 'M': 'وسط', 'F': 'مهاجم'};

// ----- أيقونات بخط رفيع مثل التصميم -----
const icBall = Icons.sports_soccer_outlined;
const icCup = Icons.emoji_events_outlined;
const icTarget = Icons.track_changes;
const icPerson = Icons.person_outline;
const icStar = Icons.star_outline_rounded;
const icStarOn = Icons.star_rounded;

void main() {
  ErrorWidget.builder = (d) => Material(
        color: bg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('خطأ: ${d.exceptionAsString()}', style: const TextStyle(color: mute, fontSize: 12)),
        ),
      );
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
    TextTheme tt;
    try {
      tt = GoogleFonts.notoKufiArabicTextTheme(base.textTheme).apply(bodyColor: txt, displayColor: txt);
    } catch (_) {
      tt = base.textTheme;
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: appName,
      theme: base.copyWith(
        scaffoldBackgroundColor: bg,
        textTheme: tt,
        colorScheme: const ColorScheme.dark(primary: greenL, onPrimary: Colors.black, surface: card),
        dividerColor: divider,
        splashColor: const Color(0x223DD17A),
        appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: txt, elevation: 0, scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Shell(),
    );
  }
}

// =====================================================================
// البيانات
// =====================================================================
class Game {
  final dynamic e;
  final String leagueId, leagueName;
  Game(this.e, this.leagueId, this.leagueName);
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
  String get homeName => teamName(home);
  String get awayName => teamName(away);
  String get homeId => '${home['team']?['id']}';
  String get awayId => '${away['team']?['id']}';
  int? get hs => int.tryParse('${home['score'] ?? ''}');
  int? get as_ => int.tryParse('${away['score'] ?? ''}');
  String get venue => '${c['venue']?['fullName'] ?? ''}';
  String get minute {
    if (statusName == 'STATUS_HALFTIME') return 'استراحة';
    return '${e['status']?['displayClock'] ?? ''}';
  }

  String get statusLabel {
    if (isLive) return minute;
    if (isPost) return statusName == 'STATUS_POSTPONED' ? 'مؤجلة' : 'انتهت';
    return '';
  }

  String get center => isPre ? hm(date) : '${home['score']} - ${away['score']}';
}

class League {
  final String id, name, area;
  final String? logo;
  final List<Game> matches;
  League(this.id, this.name, this.area, this.logo, this.matches);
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

// مخزن واحد للتطبيق كله
class Store extends ChangeNotifier {
  int day = 0;
  List<League> data = [];
  final Map<String, String?> leagueLogos = {};
  bool loading = true;
  String? error;
  DateTime? updated;
  Set<String> follows = {}; // فرق: id ، بطولات: L:id ، مباريات: M:id
  Map<String, dynamic> predictions = {}; // matchId -> {h,a,boost,fh,fa,home,away,league,date}
  Timer? _timer;
  SharedPreferences? _p;

  Future<void> init() async {
    try {
      _p = await SharedPreferences.getInstance();
      follows = (_p!.getStringList('favs') ?? []).toSet();
      predictions = Map<String, dynamic>.from(jsonDecode(_p!.getString('preds') ?? '{}') as Map);
    } catch (_) {}
    notifyListeners();
    await load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => load(silent: true));
  }

  DateTime dayDate(int o) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).add(Duration(days: o));
  }

  String dayLabel(int o) {
    if (o == 0) return 'اليوم';
    if (o == -1) return 'أمس';
    if (o == 1) return 'غداً';
    final d = dayDate(o);
    return '${weekdays[d.weekday - 1]} ${d.day}';
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      notifyListeners();
    }
    final d = ymd(dayDate(day));
    final res = await Future.wait(leagues.map((l) async {
      try {
        final j = await getJson('$api${l[0]}/scoreboard?dates=$d');
        String? lg;
        final lgs = j['leagues'] as List?;
        if (lgs != null && lgs.isNotEmpty) {
          final logos = lgs.first['logos'] as List?;
          if (logos != null && logos.isNotEmpty) lg = '${logos.first['href']}';
        }
        if (lg != null) leagueLogos[l[0]] = lg;
        final evs = (j['events'] as List? ?? []).map((e) => Game(e, l[0], l[1])).toList();
        return League(l[0], l[1], l[2], lg, evs);
      } catch (_) {
        return null;
      }
    }));
    final ok = res.whereType<League>().toList();
    loading = false;
    if (ok.isEmpty && data.isEmpty) {
      error = 'ما كدرت أوصل للنتائج. تأكد من الإنترنت واسحب للتحديث.';
    } else if (ok.isNotEmpty) {
      error = null;
      data = ok;
      updated = DateTime.now();
      _settlePredictions();
    }
    notifyListeners();
  }

  void setDay(int o) {
    day = o;
    data = [];
    load();
  }

  List<Game> get allGames => [for (final l in data) ...l.matches];
  int get liveCount => allGames.where((g) => g.isLive).length;

  bool isFav(String key) => follows.contains(key);
  Future<void> toggle(String key) async {
    follows.contains(key) ? follows.remove(key) : follows.add(key);
    notifyListeners();
    try {
      await _p?.setStringList('favs', follows.toList());
    } catch (_) {}
  }

  // ----- التوقعات (محفوظة على الموبايل) -----
  Map<String, dynamic>? pred(String id) => predictions[id] == null ? null : Map<String, dynamic>.from(predictions[id] as Map);

  Future<void> setPred(Game g, int h, int a, bool boost) async {
    if (boost) {
      // مضاعف واحد باليوم
      for (final k in predictions.keys) {
        final p = predictions[k];
        if (k != g.id && p is Map && p['boost'] == true && '${p['day']}' == ymd(g.date)) p['boost'] = false;
      }
    }
    predictions[g.id] = <String, dynamic>{
      'h': h,
      'a': a,
      'boost': boost,
      'home': g.homeName,
      'away': g.awayName,
      'league': g.leagueName,
      'date': g.date.toIso8601String(),
      'day': ymd(g.date),
    };
    notifyListeners();
    await _savePreds();
  }

  Future<void> _savePreds() async {
    try {
      await _p?.setString('preds', jsonEncode(predictions));
    } catch (_) {}
  }

  void _settlePredictions() {
    var changed = false;
    for (final g in allGames) {
      final p = predictions[g.id];
      if (p is Map && g.isPost && p['fh'] == null && g.hs != null && g.as_ != null) {
        p['fh'] = g.hs;
        p['fa'] = g.as_;
        changed = true;
      }
    }
    if (changed) _savePreds();
  }

  static int points(Map p) {
    if (p['fh'] == null) return 0;
    final h = p['h'] as int, a = p['a'] as int, fh = p['fh'] as int, fa = p['fa'] as int;
    var pts = 0;
    if (h == fh && a == fa) {
      pts = 3;
    } else if ((h - a).sign == (fh - fa).sign) {
      pts = 1;
    }
    return p['boost'] == true ? pts * 2 : pts;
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
    child: Text(fallback, style: TextStyle(fontSize: size * .42, fontWeight: FontWeight.w800)),
  );
  if (url == null || url.isEmpty || url == 'null') return fb;
  return Image.network(url, width: size, height: size, fit: BoxFit.contain, errorBuilder: (_, __, ___) => fb);
}

Widget teamLogo(dynamic t, double size) {
  final n = teamName(t);
  return logo('${t['team']?['logo'] ?? ''}', size, fallback: n.isEmpty ? '' : n.substring(0, 1));
}

Widget leagueBadge(String? url, double size, {double radius = 7}) => Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)),
      child: logo(url, size * .72),
    );

Widget emptyMsg(String t) =>
    Padding(padding: const EdgeInsets.all(36), child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: mute, height: 1.7)));

Widget boxCard({required Widget child, EdgeInsets? margin, EdgeInsets? padding, Color color = card, bool bordered = false}) => Container(
      margin: margin ?? const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: bordered ? Border.all(color: border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

Widget liveDot({double s = 7}) => Container(width: s, height: s, decoration: const BoxDecoration(color: live, shape: BoxShape.circle));

Widget pillButton(String label, {required bool selected, VoidCallback? onTap, bool isLive = false}) {
  final bgc = isLive ? liveBg : (selected ? green : chip);
  final fg = isLive ? liveT : (selected ? Colors.white : const Color(0xFFAEB7B2));
  return Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: Material(
      color: bgc,
      shape: StadiumBorder(side: BorderSide(color: isLive ? (selected ? live : liveBorder) : Colors.transparent)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (isLive) ...[liveDot(), const SizedBox(width: 6)],
            Text(label, style: TextStyle(fontSize: 13, fontWeight: selected || isLive ? FontWeight.w700 : FontWeight.w600, color: fg)),
          ]),
        ),
      ),
    ),
  );
}

Widget sectionTitle(String t, {String? side, Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const Spacer(),
        if (side != null) Text(side, style: const TextStyle(fontSize: 12, color: mute)),
        if (trailing != null) trailing,
      ]),
    );

Color ratingColor(double r) => r >= 7.5 ? green : r >= 6.5 ? const Color(0xFFA16207) : const Color(0xFFB91C1C);

// =====================================================================
// الهيكل + الشريط السفلي
// =====================================================================
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    store.init();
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
    // بدون const حتى تتحدث الصفحات كل ما تتغير البيانات
    // ignore: prefer_const_constructors
    final pages = <Widget>[MatchesScreen(), LeaguesScreen(), PredictScreen(), IraqiScreen(), FavScreen()];
    const items = [
      [icBall, 'المباريات'],
      [icCup, 'البطولات'],
      [icTarget, 'توقعاتي'],
      [icPerson, 'عراقيون'],
      [icStar, 'المفضلة'],
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          const FlagStrip(),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ]),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: navBg, border: Border(top: BorderSide(color: Color(0xFF222826)))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => tab = i),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Stack(clipBehavior: Clip.none, children: [
                        Icon(items[i][0] as IconData, size: 23, color: tab == i ? greenL : mute),
                        if (i == 0 && store.liveCount > 0)
                          Positioned(
                            top: -4,
                            left: -10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(color: live, borderRadius: BorderRadius.circular(8)),
                              child: Text('${store.liveCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                            ),
                          ),
                        if (i == 2)
                          Positioned(
                            top: -6,
                            left: -16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(color: flagRed, borderRadius: BorderRadius.circular(8)),
                              child: const Text('جديد', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white)),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 3),
                      Text(items[i][1] as String,
                          style: TextStyle(fontSize: 11, fontWeight: tab == i ? FontWeight.w700 : FontWeight.w600, color: tab == i ? greenL : mute)),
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

// =====================================================================
// ١) المباريات
// =====================================================================
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  bool liveOnly = false;
  bool searching = false;
  String q = '';

  bool matchQ(Game g) {
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return g.homeName.toLowerCase().contains(s) || g.awayName.toLowerCase().contains(s) || g.leagueName.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final s = store;
    final groups = <League, List<Game>>{};
    for (final l in s.data) {
      var ms = l.matches.where(matchQ).toList();
      if (liveOnly) ms = ms.where((g) => g.isLive).toList();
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
    final lives = s.allGames.where((g) => g.isLive).toList()
      ..sort((a, b) => (s.isFav('M:${a.id}') || s.isFav(a.homeId) || s.isFav(a.awayId) ? 0 : 1) - (s.isFav('M:${b.id}') || s.isFav(b.homeId) || s.isFav(b.awayId) ? 0 : 1));
    final featured = lives.isNotEmpty && !searching ? lives.first : null;

    return Column(children: [
      // الشريط العلوي
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Row(children: [
          if (searching)
            Expanded(
              child: TextField(
                autofocus: true,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration(hintText: 'ابحث عن فريق أو بطولة', hintStyle: TextStyle(color: mute), border: InputBorder.none),
                onChanged: (v) => setState(() => q = v.trim()),
              ),
            )
          else ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(10)),
              child: const Icon(icBall, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(appName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const Spacer(),
          ],
          IconButton(
            tooltip: 'بحث',
            onPressed: () => setState(() {
              searching = !searching;
              if (!searching) q = '';
            }),
            icon: Icon(searching ? Icons.close : Icons.search, color: txt),
          ),
          IconButton(tooltip: 'تحديث', onPressed: () => s.load(), icon: const Icon(Icons.refresh, color: txt)),
        ]),
      ),
      // شرائح الأيام
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          children: [
            pillButton('مباشر ${s.liveCount}', selected: liveOnly, isLive: true, onTap: () => setState(() => liveOnly = !liveOnly)),
            for (var o = -2; o <= 4; o++) pillButton(s.dayLabel(o), selected: s.day == o, onTap: () => s.setDay(o)),
            Material(
              color: chip,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () async {
                  final now = DateTime.now();
                  final p = await showDatePicker(
                    context: context,
                    initialDate: s.dayDate(s.day),
                    firstDate: now.subtract(const Duration(days: 365)),
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (p != null) s.setDay(DateTime(p.year, p.month, p.day).difference(DateTime(now.year, now.month, now.day)).inDays);
                },
                child: const SizedBox(width: 36, height: 36, child: Icon(Icons.calendar_month_outlined, size: 18, color: mute)),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: s.loading && s.data.isEmpty
            ? const Center(child: CircularProgressIndicator(color: greenL))
            : RefreshIndicator(
                color: greenL,
                onRefresh: () => s.load(silent: true),
                child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
                  if (s.error != null) emptyMsg(s.error!),
                  if (featured != null) FeaturedCard(g: featured),
                  if (keys.isEmpty && s.error == null)
                    emptyMsg(liveOnly ? 'ماكو مباريات مباشرة هسه.' : q.isNotEmpty ? 'ماكو نتائج للبحث.' : 'ماكو مباريات بهذا اليوم بالبطولات المتوفرة.'),
                  for (final l in keys) LeagueGroup(league: l, games: groups[l]!),
                  if (s.updated != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('آخر تحديث ${hm(s.updated!)} · يتحدث كل 30 ثانية', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: faint)),
                    ),
                ]),
              ),
      ),
    ]);
  }
}

// بطاقة المباراة المباشرة المميزة
class FeaturedCard extends StatelessWidget {
  final Game g;
  const FeaturedCard({super.key, required this.g});

  Widget team(dynamic t) => SizedBox(
        width: 110,
        child: Column(children: [
          teamLogo(t, 44),
          const SizedBox(height: 6),
          Text(teamName(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
      child: boxCard(
        color: card2,
        bordered: true,
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(children: [
            Expanded(child: Text(g.leagueName, style: const TextStyle(fontSize: 12, color: mute), overflow: TextOverflow.ellipsis)),
            liveDot(),
            const SizedBox(width: 6),
            Text('مباشر ${g.minute}', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 12, color: liveT, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            team(g.home),
            Column(children: [
              Text(g.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1)),
              if (g.venue.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SizedBox(width: 120, child: Text(g.venue, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: mute))),
                ),
            ]),
            team(g.away),
          ]),
        ]),
      ),
    );
  }
}

// مجموعة مباريات بطولة
class LeagueGroup extends StatelessWidget {
  final League league;
  final List<Game> games;
  const LeagueGroup({super.key, required this.league, required this.games});

  @override
  Widget build(BuildContext context) {
    return boxCard(
      child: Column(children: [
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: league.id, name: league.name, area: league.area))),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              leagueBadge(league.logo, 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(league.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.3)),
                  Text(league.area, style: const TextStyle(fontSize: 11, color: mute, height: 1.3)),
                ]),
              ),
              const Icon(Icons.chevron_left, color: mute, size: 20),
            ]),
          ),
        ),
        for (final g in games) MatchRow(g: g),
      ]),
    );
  }
}

class MatchRow extends StatelessWidget {
  final Game g;
  const MatchRow({super.key, required this.g});
  @override
  Widget build(BuildContext context) {
    final fav = store.isFav('M:${g.id}');
    final hLose = g.isPost && (g.hs ?? 0) < (g.as_ ?? 0);
    final aLose = g.isPost && (g.as_ ?? 0) < (g.hs ?? 0);
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: g))),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
        child: Row(children: [
          SizedBox(
            width: 40,
            child: Text(g.statusLabel,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: g.isLive ? liveT : mute)),
          ),
          Expanded(
            child: Row(children: [
              teamLogo(g.home, 22),
              const SizedBox(width: 7),
              Expanded(
                child: Text(g.homeName,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: hLose ? mute : txt)),
              ),
            ]),
          ),
          SizedBox(
            width: 54,
            child: Text(g.center,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: g.isPre ? gray : txt)),
          ),
          Expanded(
            child: Row(children: [
              Expanded(
                child: Text(g.awayName,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: aLose ? mute : txt)),
              ),
              const SizedBox(width: 7),
              teamLogo(g.away, 22),
            ]),
          ),
          GestureDetector(
            onTap: () => store.toggle('M:${g.id}'),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Icon(fav ? icStarOn : icStar, size: 20, color: fav ? greenL : faint),
            ),
          ),
        ]),
      ),
    );
  }
}

// =====================================================================
// ٢) البطولات
// =====================================================================
class LeaguesScreen extends StatelessWidget {
  const LeaguesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final counts = {for (final l in s.data) l.id: l};
    final mine = leagues.where((l) => s.isFav('L:${l[0]}')).toList();
    final rest = leagues.where((l) => !s.isFav('L:${l[0]}')).toList();
    Widget tile(List<String> l) {
      final lg = counts[l[0]];
      final n = lg?.matches.length ?? 0;
      final ln = lg?.matches.where((g) => g.isLive).length ?? 0;
      final f = s.isFav('L:${l[0]}');
      return InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l[0], name: l[1], area: l[2]))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
          child: Row(children: [
            leagueBadge(s.leagueLogos[l[0]], 32, radius: 9),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l[1], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.35)),
                Text(
                  ln > 0 ? '$ln مباشر الآن · $n مباريات ${s.dayLabel(s.day)}' : n > 0 ? '$n مباريات ${s.dayLabel(s.day)} · ${l[2]}' : l[2],
                  style: TextStyle(fontSize: 11, color: ln > 0 ? liveT : mute, height: 1.35),
                ),
              ]),
            ),
            IconButton(onPressed: () => s.toggle('L:${l[0]}'), icon: Icon(f ? icStarOn : icStar, color: f ? greenL : faint)),
          ]),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 2),
        child: Text('البطولات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: Text('اضغط على أي بطولة حتى تشوف الترتيب والمباريات', style: TextStyle(fontSize: 12, color: mute)),
      ),
      if (mine.isNotEmpty) ...[sectionTitle('بطولاتي'), boxCard(child: Column(children: [for (final l in mine) tile(l)]))],
      sectionTitle('كل البطولات'),
      boxCard(child: Column(children: [for (final l in rest) tile(l)])),
    ]);
  }
}

// صفحة بطولة: الترتيب + المباريات
class LeaguePage extends StatefulWidget {
  final String id, name, area;
  const LeaguePage({super.key, required this.id, required this.name, required this.area});
  @override
  State<LeaguePage> createState() => _LeaguePageState();
}

class _LeaguePageState extends State<LeaguePage> {
  int tab = 0;
  dynamic standings;
  bool loading = true;
  String? err;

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
    } catch (e) {
      err = 'ما كدرت أجيب الترتيب.';
    }
    if (mounted) setState(() => loading = false);
  }

  String stat(dynamic en, String k) {
    for (final s in (en['stats'] as List? ?? [])) {
      if (s['name'] == k) return '${s['displayValue'] ?? ''}';
    }
    return '';
  }

  Color? hex(String? h) {
    final v = int.tryParse('${h ?? ''}'.replaceAll('#', ''), radix: 16);
    return v == null ? null : Color(0xFF000000 | v);
  }

  @override
  Widget build(BuildContext context) {
    final f = store.isFav('L:${widget.id}');
    final season = '${standings?['seasons']?[0]?['displayName'] ?? standings?['children']?[0]?['standings']?['seasonDisplayName'] ?? ''}';
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const FlagStrip(),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 16, 10),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.chevron_right, color: txt)),
              leagueBadge(store.leagueLogos[widget.id], 48, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.3)),
                  Text(season.isEmpty ? widget.area : '$season · ${widget.area}', style: const TextStyle(fontSize: 12, color: mute, height: 1.3)),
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
                child: Text(f ? 'متابَعة ✓' : 'متابعة', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF222826)))),
            child: Row(children: [tabBtn(0, 'الترتيب'), tabBtn(1, 'المباريات')]),
          ),
          Expanded(child: tab == 0 ? table() : matches()),
        ]),
      ),
    );
  }

  Widget tabBtn(int i, String label) => Expanded(
        child: InkWell(
          onTap: () => setState(() => tab = i),
          child: SizedBox(
            height: 46,
            child: Stack(alignment: Alignment.center, children: [
              Text(label, style: TextStyle(fontSize: 14, fontWeight: tab == i ? FontWeight.w700 : FontWeight.w600, color: tab == i ? greenL : mute)),
              if (tab == i)
                const Positioned(
                  bottom: 0,
                  left: 40,
                  right: 40,
                  child: SizedBox(height: 3, child: DecoratedBox(decoration: BoxDecoration(color: greenL, borderRadius: BorderRadius.vertical(top: Radius.circular(3))))),
                ),
            ]),
          ),
        ),
      );

  Widget matches() {
    final lg = store.data.where((l) => l.id == widget.id).toList();
    final ms = lg.isEmpty ? <Game>[] : lg.first.matches;
    if (ms.isEmpty) return ListView(children: [emptyMsg('ماكو مباريات لهذي البطولة ${store.dayLabel(store.day)}.\nغيّر اليوم من صفحة المباريات.')]);
    return ListView(padding: const EdgeInsets.only(top: 12), children: [boxCard(child: Column(children: [for (final g in ms) MatchRow(g: g)]))]);
  }

  Widget table() {
    if (loading) return const Center(child: CircularProgressIndicator(color: greenL));
    if (err != null) return ListView(children: [emptyMsg(err!)]);
    final ch = standings?['children'] as List?;
    final groups = (ch != null && ch.isNotEmpty) ? ch : [standings];
    final notes = <String, Color>{};
    final out = <Widget>[];
    const h = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: mute);
    for (final g in groups) {
      final ents = ((g?['standings']?['entries'] as List?) ?? []).toList()
        ..sort((a, b) => (int.tryParse(stat(a, 'rank')) ?? 0).compareTo(int.tryParse(stat(b, 'rank')) ?? 0));
      if (ents.isEmpty) continue;
      out.add(boxCard(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Column(children: [
          if (groups.length > 1)
            Padding(padding: const EdgeInsets.all(10), child: Text('${g['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
            child: const Row(children: [
              SizedBox(width: 24, child: Text('#', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 6),
              Expanded(child: Text('الفريق', style: h)),
              SizedBox(width: 30, child: Text('لعب', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text('ف', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text('ت', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text('خ', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 36, child: Text('+/-', textAlign: TextAlign.center, style: h)),
              SizedBox(width: 30, child: Text('ن', textAlign: TextAlign.center, style: h)),
            ]),
          ),
          for (var i = 0; i < ents.length; i++) row(ents[i], i, notes),
        ]),
      ));
    }
    if (out.isEmpty) return ListView(children: [emptyMsg('الترتيب غير متوفر لهذي البطولة.')]);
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
    final t = en['team'];
    final name = t is Map ? '${t['shortDisplayName'] ?? t['displayName'] ?? ''}' : '$t';
    final lg = t is Map && (t['logos'] as List?)?.isNotEmpty == true ? '${t['logos'][0]['href']}' : null;
    final nc = hex(en['note']?['color'] as String?);
    final nd = '${en['note']?['description'] ?? ''}';
    if (nc != null && nd.isNotEmpty) notes[nd] = nc;
    final tid = t is Map ? '${t['id']}' : '';
    final fav = store.isFav(tid);
    const c = TextStyle(fontSize: 12, color: gray);
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: fav ? green.withValues(alpha: .15) : null,
        border: const Border(bottom: BorderSide(color: Color(0xFF1B201D))),
      ),
      child: Row(children: [
        Container(width: 3, margin: const EdgeInsets.symmetric(vertical: 8), color: nc ?? Colors.transparent),
        const SizedBox(width: 7),
        SizedBox(width: 24, child: Text(stat(en, 'rank').isEmpty ? '${i + 1}' : stat(en, 'rank'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
        const SizedBox(width: 6),
        Expanded(
          child: Row(children: [
            logo(lg, 20, fallback: name.isEmpty ? '' : name.substring(0, 1)),
            const SizedBox(width: 6),
            Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          ]),
        ),
        SizedBox(width: 30, child: Text(stat(en, 'gamesPlayed'), textAlign: TextAlign.center, style: c)),
        SizedBox(width: 30, child: Text(stat(en, 'wins'), textAlign: TextAlign.center, style: c)),
        SizedBox(width: 30, child: Text(stat(en, 'ties'), textAlign: TextAlign.center, style: c)),
        SizedBox(width: 30, child: Text(stat(en, 'losses'), textAlign: TextAlign.center, style: c)),
        SizedBox(width: 36, child: Text(stat(en, 'pointDifferential'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: c)),
        SizedBox(width: 30, child: Text(stat(en, 'points'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
        const SizedBox(width: 10),
      ]),
    );
  }
}

// =====================================================================
// ٣) توقعاتي
// =====================================================================
class PredictScreen extends StatefulWidget {
  const PredictScreen({super.key});
  @override
  State<PredictScreen> createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  final Map<String, List<int>> draft = {};

  void showRules() => showModalBottomSheet(
        context: context,
        backgroundColor: card,
        builder: (_) => const Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('قوانين النقاط', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              SizedBox(height: 12),
              Text('• النتيجة بالضبط: 3 نقاط', style: TextStyle(height: 2)),
              Text('• الفائز أو التعادل صحيح بس النتيجة غلط: نقطة وحدة', style: TextStyle(height: 2)),
              Text('• المضاعف ×2: يضاعف نقاط مباراة وحدة باليوم', style: TextStyle(height: 2)),
              Text('• التوقع يُقفل مع صافرة البداية', style: TextStyle(height: 2)),
              SizedBox(height: 8),
              Text('توقعاتك محفوظة على موبايلك بس.', style: TextStyle(color: mute, fontSize: 12)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = store;
    final preds = s.predictions.values.whereType<Map>().toList();
    final done = preds.where((p) => p['fh'] != null).toList();
    final total = done.fold<int>(0, (a, p) => a + Store.points(p));
    final exact = done.where((p) => p['h'] == p['fh'] && p['a'] == p['fa']).length;
    final right = done.where((p) => Store.points(p) > 0).length;
    final acc = done.isEmpty ? 0 : (right * 100 / done.length).round();
    final upcoming = s.allGames.where((g) => g.isPre).toList()..sort((a, b) => a.date.compareTo(b.date));
    final history = done.toList()..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));

    Widget statBox(String n, String l) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            decoration: BoxDecoration(color: const Color(0xFF0E1D14), borderRadius: BorderRadius.circular(10)),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$n ', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                TextSpan(text: l, style: const TextStyle(fontSize: 12)),
              ]),
              textAlign: TextAlign.center,
            ),
          ),
        );

    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          const Text('توقعاتي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const Spacer(),
          OutlinedButton(
            onPressed: showRules,
            style: OutlinedButton.styleFrom(foregroundColor: greenL, side: const BorderSide(color: greenBorder), shape: const StadiumBorder(), minimumSize: const Size(0, 36)),
            child: const Text('قوانين النقاط', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: headerBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF1F4A31))),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('نقاطك', style: TextStyle(fontSize: 12, color: Color(0xFFA9B8AF))),
                Text('$total', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, height: 1.2)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('مباريات توقعتها', style: TextStyle(fontSize: 12, color: Color(0xFFA9B8AF))),
              Text('${preds.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: greenL)),
            ]),
          ]),
          const SizedBox(height: 12),
          Row(children: [statBox('$exact', 'نتائج صحيحة'), const SizedBox(width: 8), statBox('$right', 'توقع صائب'), const SizedBox(width: 8), statBox('$acc%', 'دقة')]),
        ]),
      ),
      sectionTitle('توقّع مباريات ${s.dayLabel(s.day)}', side: 'يُقفل مع صافرة البداية'),
      if (upcoming.isEmpty) emptyMsg('ماكو مباريات جاية بهذا اليوم.\nغيّر اليوم من صفحة المباريات.'),
      for (final g in upcoming.take(12)) predictCard(g),
      if (history.isNotEmpty) ...[
        sectionTitle('نتائج توقعاتك'),
        boxCard(
          child: Column(children: [
            for (final p in history.take(15))
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${p['home']} - ${p['away']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Text('توقعك ${p['h']}-${p['a']} · النتيجة ${p['fh']}-${p['fa']}', style: const TextStyle(fontSize: 11, color: mute)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: Store.points(p) > 0 ? green : chip, borderRadius: BorderRadius.circular(10)),
                    child: Text('+${Store.points(p)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
          ]),
        ),
      ],
      sectionTitle('دوري الأصدقاء'),
      boxCard(
        padding: const EdgeInsets.all(14),
        child: const Row(children: [
          Icon(Icons.group_outlined, color: mute),
          SizedBox(width: 10),
          Expanded(child: Text('قريباً: تنافس ويا أصدقائك. هذي الميزة تحتاج سيرفر وحسابات، وراح نضيفها بمرحلة لاحقة.', style: TextStyle(fontSize: 12, color: mute, height: 1.6))),
        ]),
      ),
    ]);
  }

  Widget predictCard(Game g) {
    final p = store.pred(g.id);
    final d = draft[g.id] ?? [p?['h'] as int? ?? 0, p?['a'] as int? ?? 0];
    final boosted = p?['boost'] == true;
    final saved = p != null && p['h'] == d[0] && p['a'] == d[1];
    Widget stepper(int idx, String who) => Column(children: [
          stepBtn('+', 'زيادة أهداف $who', () => setState(() => draft[g.id] = [...d]..[idx] = (d[idx] + 1).clamp(0, 15).toInt())),
          SizedBox(width: 44, child: Text('${d[idx]}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
          stepBtn('−', 'إنقاص أهداف $who', () => setState(() => draft[g.id] = [...d]..[idx] = (d[idx] - 1).clamp(0, 15).toInt())),
        ]);
    Widget team(dynamic t) => SizedBox(
          width: 92,
          child: Column(children: [
            teamLogo(t, 36),
            const SizedBox(height: 4),
            Text(teamName(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        );
    return boxCard(
      bordered: true,
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(g.leagueName, style: const TextStyle(fontSize: 11, color: mute))),
          Text(hm(g.date), style: const TextStyle(fontSize: 11, color: mute)),
        ]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          team(g.home),
          Row(children: [stepper(0, 'صاحب الأرض'), const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: TextStyle(fontSize: 20, color: faint))), stepper(1, 'الضيف')]),
          team(g.away),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF222826)))),
          child: Row(children: [
            Material(
              color: boosted ? flagRed : Colors.transparent,
              shape: StadiumBorder(side: BorderSide(color: boosted ? flagRed : liveBorder)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => store.setPred(g, d[0], d[1], !boosted),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Text(boosted ? 'مضاعف ×2 مفعّل' : 'استخدم مضاعف ×2', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: boosted ? Colors.white : liveT)),
                ),
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: saved ? null : () => store.setPred(g, d[0], d[1], boosted),
              style: FilledButton.styleFrom(backgroundColor: green, disabledBackgroundColor: chip, minimumSize: const Size(0, 36), shape: const StadiumBorder()),
              child: Text(saved ? 'محفوظ ✓' : 'احفظ التوقع', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: saved ? mute : Colors.white)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget stepBtn(String t, String label, VoidCallback onTap) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: const Color(0xFF1F2421),
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: SizedBox(width: 44, height: 28, child: Center(child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)))),
          ),
        ),
      );
}

// =====================================================================
// ٤) عراقيون حول العالم (المنتخب العراقي)
// =====================================================================
class IraqiScreen extends StatefulWidget {
  const IraqiScreen({super.key});
  @override
  State<IraqiScreen> createState() => _IraqiScreenState();
}

class _IraqiScreenState extends State<IraqiScreen> {
  List results = [];
  List fixtures = [];
  bool loading = true;
  Timer? tick;

  @override
  void initState() {
    super.initState();
    fetch();
    tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    tick?.cancel();
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      final r = await getJson('${api}all/teams/$iraqId/schedule');
      results = ((r['events'] as List?) ?? []).toList();
    } catch (_) {}
    try {
      final f = await getJson('${api}all/teams/$iraqId/schedule?fixture=true');
      fixtures = ((f['events'] as List?) ?? []).where((e) => '${e['competitions']?[0]?['status']?['type']?['state'] ?? 'pre'}' != 'post').toList();
    } catch (_) {}
    results.sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
    fixtures.sort((a, b) => '${a['date']}'.compareTo('${b['date']}'));
    if (mounted) setState(() => loading = false);
  }

  dynamic side(dynamic e, bool iraq) {
    final cs = (e['competitions']?[0]?['competitors'] as List?) ?? [];
    for (final c in cs) {
      if (('${c['team']?['id']}' == iraqId) == iraq) return c;
    }
    return cs.isEmpty ? null : cs.first;
  }

  String score(dynamic c) {
    final s = c?['score'];
    if (s is Map) return '${s['displayValue'] ?? s['value'] ?? ''}';
    return '${s ?? ''}';
  }

  @override
  Widget build(BuildContext context) {
    final next = fixtures.isNotEmpty ? fixtures.first : null;
    return RefreshIndicator(
      color: greenL,
      onRefresh: fetch,
      child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 2),
          child: Text('عراقيون حول العالم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text('كل ما يخص أسود الرافدين بمكان واحد', style: TextStyle(fontSize: 12, color: mute)),
        ),
        if (loading) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: greenL))),
        if (!loading) nextCard(next),
        if (!loading && results.isNotEmpty) ...[
          sectionTitle('آخر نتائج المنتخب'),
          boxCard(child: Column(children: [for (final e in results.take(8)) resultRow(e)])),
        ],
        if (!loading && results.isEmpty && next == null) emptyMsg('ما كدرت أجيب مباريات المنتخب هسه. اسحب للتحديث.'),
        sectionTitle('اللاعبين العراقيين بالخارج'),
        boxCard(
          padding: const EdgeInsets.all(14),
          child: const Text(
            'مصدر البيانات الحالي ما يوفر قائمة اللاعبين العراقيين وأداءهم بالأندية. هذا القسم يحتاج مزوّد بيانات ثاني، ونضيفه بمرحلة لاحقة.',
            style: TextStyle(fontSize: 12, color: mute, height: 1.7),
          ),
        ),
      ]),
    );
  }

  Widget nextCard(dynamic e) {
    if (e == null) {
      return boxCard(padding: const EdgeInsets.all(16), child: const Text('ماكو مباراة قادمة معلنة للمنتخب حالياً.', style: TextStyle(color: mute)));
    }
    final d = (DateTime.tryParse('${e['date']}') ?? DateTime.now()).toLocal();
    final left = d.difference(DateTime.now());
    final days = left.inDays < 0 ? 0 : left.inDays;
    final hours = left.isNegative ? 0 : left.inHours % 24;
    final mins = left.isNegative ? 0 : left.inMinutes % 60;
    final opp = side(e, false);
    final league = '${e['league']?['name'] ?? e['competitions']?[0]?['league']?['name'] ?? ''}';
    Widget box(int v, String l) => Column(children: [
          Container(
            width: 46,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            child: Text(two(v), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 2),
          Text(l, style: const TextStyle(fontSize: 10, color: mute)),
        ]);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        const SizedBox(
          height: 6,
          child: Row(children: [
            Expanded(child: ColoredBox(color: flagRed)),
            Expanded(child: ColoredBox(color: Colors.white)),
            Expanded(child: ColoredBox(color: Colors.black)),
          ]),
        ),
        Container(
          color: card2,
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Row(children: [
              const Text('أسود الرافدين · المباراة القادمة', style: TextStyle(fontSize: 12, color: mute)),
              const Spacer(),
              Flexible(child: Text(league, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: mute))),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              SizedBox(
                width: 90,
                child: Column(children: [
                  logo('https://a.espncdn.com/i/teamlogos/countries/500/irq.png', 44, fallback: 'ع', fbColor: flagRed),
                  const SizedBox(height: 4),
                  const Text('العراق', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ]),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(children: [box(days, 'يوم'), const SizedBox(width: 6), box(hours, 'ساعة'), const SizedBox(width: 6), box(mins, 'دقيقة')]),
              ),
              SizedBox(
                width: 90,
                child: Column(children: [
                  opp == null ? logo(null, 44, fallback: '؟') : teamLogo(opp, 44),
                  const SizedBox(height: 4),
                  Text(opp == null ? '' : teamName(opp), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
            const SizedBox(height: 10),
            Text('${weekdays[d.weekday - 1]} ${dm(d)} · ${hm(d)} بتوقيت بغداد', style: const TextStyle(fontSize: 12, color: mute)),
          ]),
        ),
      ]),
    );
  }

  Widget resultRow(dynamic e) {
    final iq = side(e, true), op = side(e, false);
    final d = (DateTime.tryParse('${e['date']}') ?? DateTime.now()).toLocal();
    final a = int.tryParse(score(iq)) ?? 0, b = int.tryParse(score(op)) ?? 0;
    final res = a > b ? 'ف' : a == b ? 'ت' : 'خ';
    final rc = a > b ? green : a == b ? faint : const Color(0xFFB91C1C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
      child: Row(children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: rc, shape: BoxShape.circle),
          child: Text(res, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('العراق ضد ${op == null ? '' : teamName(op)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text('${dm(d)} · ${e['league']?['name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: mute)),
          ]),
        ),
        Text('$a - $b', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

// =====================================================================
// ٥) المفضلة
// =====================================================================
class FavScreen extends StatelessWidget {
  const FavScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final games = s.allGames.where((g) => s.isFav('M:${g.id}') || s.isFav(g.homeId) || s.isFav(g.awayId) || s.isFav('L:${g.leagueId}')).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final ls = leagues.where((l) => s.isFav('L:${l[0]}')).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 4), child: Text('المفضلة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
      sectionTitle('مبارياتك ${s.dayLabel(s.day)}'),
      if (games.isEmpty)
        emptyMsg('ما عندك مباريات مفضلة بهذا اليوم.\nاضغط ☆ جنب أي مباراة، أو تابع فريق من صفحة المباراة، أو تابع بطولة.')
      else
        boxCard(child: Column(children: [for (final g in games) MatchRow(g: g)])),
      if (ls.isNotEmpty) ...[
        sectionTitle('بطولات تتابعها'),
        boxCard(
          child: Column(children: [
            for (final l in ls)
              ListTile(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaguePage(id: l[0], name: l[1], area: l[2]))),
                leading: leagueBadge(s.leagueLogos[l[0]], 30, radius: 8),
                title: Text(l[1], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.chevron_left, color: mute),
              ),
          ]),
        ),
      ],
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
      return emptyMsg('صار خطأ بعرض هذا القسم:\n$e');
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
      for (final t in cs) {
        if (t['homeAway'] == s) return '${t['score'] ?? ''}';
      }
    }
    return s == 'home' ? '${m.home['score']}' : '${m.away['score']}';
  }

  String get state => '${comp?['status']?['type']?['state'] ?? m.state}';
  String get clock {
    final st = comp?['status'] ?? m.e['status'];
    if ('${st?['type']?['name']}' == 'STATUS_HALFTIME') return 'استراحة';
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
      final who = n.isEmpty ? 'هدف' : lastName(n.first);
      var c = '${e['clock']?['displayValue'] ?? ''}';
      final t = '${e['type']?['text'] ?? ''}'.toLowerCase();
      if (e['penaltyKick'] == true || t.contains('penalty')) c += ' ج';
      if (e['ownGoal'] == true || t.contains('own')) c += ' ذ';
      out.putIfAbsent(who, () => []).add(c);
    }
    return out.entries.map((e) => '${e.key} ${e.value.join(' ، ')}').join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final fav = store.isFav('M:${m.id}');
    final round = '${comp?['series']?['summary'] ?? sm?['header']?['week'] ?? ''}';
    final venue = '${sm?['gameInfo']?['venue']?['fullName'] ?? m.venue}';
    final sub = [if (round.isNotEmpty && round != 'null') 'الجولة $round', if (venue.isNotEmpty) venue].join(' · ');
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
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.chevron_right, color: txt)),
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(m.leagueName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.25)),
                      if (sub.isNotEmpty)
                        Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFFA9B8AF), height: 1.25)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'المفضلة',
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
                        Text(hm(m.date), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1))
                      else
                        Text('${scoreOf('home')} - ${scoreOf('away')}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1)),
                      const SizedBox(height: 8),
                      if (state == 'in')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFF3A1519), borderRadius: BorderRadius.circular(10)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            liveDot(s: 6),
                            const SizedBox(width: 6),
                            Text(clock, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFFF8A91))),
                          ]),
                        )
                      else
                        Text(state == 'pre' ? '${weekdays[m.date.weekday - 1]} ${dm(m.date)}' : 'انتهت', style: const TextStyle(fontSize: 12, color: Color(0xFFA9B8AF))),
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
              for (final t in const [
                ['events', 'الأحداث'],
                ['stats', 'الإحصائيات'],
                ['lineup', 'التشكيلة'],
                ['h2h', 'المواجهات'],
                ['comm', 'التعليق'],
              ])
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => tab = t[0]),
                    child: SizedBox(
                      height: 46,
                      child: Stack(alignment: Alignment.center, children: [
                        FittedBox(
                          child: Text(t[1], style: TextStyle(fontSize: 14, fontWeight: tab == t[0] ? FontWeight.w700 : FontWeight.w600, color: tab == t[0] ? greenL : mute)),
                        ),
                        if (tab == t[0])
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

  Widget teamHead(dynamic t) {
    final id = '${t['team']?['id']}';
    final f = store.isFav(id);
    final sc = loading ? '' : scorersFor(id);
    return Column(children: [
      GestureDetector(onLongPress: () => store.toggle(id), child: teamLogo(t, 56)),
      const SizedBox(height: 6),
      Text(teamName(t), textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.3)),
      if (sc.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(sc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFFA9B8AF), height: 1.5)),
        ),
      const SizedBox(height: 6),
      GestureDetector(
        onTap: () => store.toggle(id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: f ? green : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: f ? green : greenBorder),
          ),
          child: Text(f ? 'متابَع' : 'متابعة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: f ? Colors.white : greenL)),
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
            Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(eventNames[type] ?? type, style: const TextStyle(fontSize: 11, color: mute))),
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
        title = 'هدف · ${n.isEmpty ? '' : n.first}';
        if (e['penaltyKick'] == true || lt.contains('penalty')) {
          sub = 'ركلة جزاء';
        } else if (e['ownGoal'] == true || lt.contains('own')) {
          sub = 'هدف ذاتي';
        } else if (n.length > 1) {
          sub = 'صناعة ${n[1]}';
        }
      } else if (lt.contains('substitution') || e['substitution'] == true) {
        icon = Icons.swap_vert;
        col = subBlue;
        title = 'تبديل';
        sub = n.length >= 2 ? 'دخول ${n[0]} · خروج ${n[1]}' : n.join('، ');
      } else if (lt.contains('red') || e['redCard'] == true) {
        icon = Icons.crop_portrait;
        col = live;
        title = 'بطاقة حمراء';
        sub = n.join('، ');
      } else if (lt.contains('yellow') || e['yellowCard'] == true) {
        icon = Icons.crop_portrait;
        col = yellowCard;
        title = 'بطاقة صفراء';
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
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.3)),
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
                child: Text(clk, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          Expanded(child: isHome ? const SizedBox() : content),
        ]),
      ));
    }
    return Column(children: [
      if (rows.isEmpty) emptyMsg(state == 'pre' ? 'المباراة بعدها ما بدت.' : 'ماكو أحداث مسجلة لحد الآن.') else ...rows,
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
        row(Icons.event_outlined, 'الموعد', '${weekdays[m.date.weekday - 1]} ${dm(m.date)} · ${hm(m.date)}'),
        if (venue.isNotEmpty) row(Icons.stadium_outlined, 'الملعب', city != null ? '$venue، $city' : venue),
        if (ref != null) row(Icons.sports_outlined, 'الحكم', '$ref'),
        if (att != null && '$att' != '0') row(Icons.groups_outlined, 'الحضور', '$att'),
      ]),
    );
  }

  Widget leadersCard() {
    final ls = (sm?['leaders'] as List?) ?? [];
    final rows = <Widget>[];
    for (final t in ls) {
      for (final cat in ((t['leaders'] as List?) ?? []).take(2)) {
        final x = (cat['leaders'] as List?) ?? [];
        if (x.isEmpty) continue;
        rows.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            logo('${t['team']?['logo'] ?? ''}', 26),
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
        const Text('أبرز اللاعبين', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ...rows,
      ]),
    );
  }

  // ----- الإحصائيات -----
  Widget stats() {
    final teams = (sm?['boxscore']?['teams'] as List?) ?? [];
    if (teams.length < 2) return emptyMsg('الإحصائيات تطلع من تبدي المباراة.');
    final h = teams.firstWhere((t) => t['homeAway'] == 'home' || '${t['team']?['id']}' == homeId, orElse: () => teams.first);
    final a = teams.firstWhere((t) => !identical(t, h), orElse: () => teams.last);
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
      final label = n == 'possessionPct' ? 'الاستحواذ' : statNames[n]!;
      final hvs = n == 'possessionPct' ? '${hv.replaceAll('%', '')}%' : hv;
      final avs = n == 'possessionPct' ? '${av.replaceAll('%', '')}%' : av;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(children: [
          Row(children: [
            Text(hvs, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: mute))),
            Text(avs, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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
    if (rows.isEmpty) return emptyMsg('الإحصائيات غير متوفرة لهذي المباراة.');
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
    if (rs.isEmpty) return emptyMsg('التشكيلة تنزل عادةً قبل المباراة بساعة.');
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
            Text('${r['team']?['displayName'] ?? ''}${r['formation'] != null ? ' · ${r['formation']}' : ''}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const Spacer(),
            if (state != 'pre') const Text('التقييم تقديري', style: TextStyle(fontSize: 12, color: mute)),
          ]),
        ),
        if (ls != null) pitch(ls),
        const SizedBox(height: 12),
        if (ls == null) ...[
          const Text('الأساسيين', style: TextStyle(fontSize: 12, color: mute)),
          for (final p in list.where((p) => p['starter'] == true)) playerRow(p),
          const SizedBox(height: 10),
        ],
        if (subs.isNotEmpty) ...[
          const Text('الاحتياط', style: TextStyle(fontSize: 12, color: mute)),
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
              child: Text('${p['jersey'] ?? ''}', style: const TextStyle(color: bg, fontSize: 14, fontWeight: FontWeight.w800)),
            ),
            if (r != null)
              Positioned(
                top: -6,
                left: -14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
                  child: Text(r.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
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
            child: Text('${p['jersey'] ?? ''}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          if (p['subbedIn'] == true) const Icon(Icons.north, size: 15, color: greenL),
          const SizedBox(width: 6),
          Text(posNames[pos.isEmpty ? '' : pos[0]] ?? pos, style: const TextStyle(fontSize: 11, color: mute)),
          if (r != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(7)),
              child: Text(r.toStringAsFixed(1), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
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
      final l = playerStatNames['${s['name']}'];
      if (l == null) continue;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [Text(l, style: const TextStyle(color: mute)), const Spacer(), Text('${s['displayValue'] ?? s['value'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800))]),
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
                child: Text('${p['jersey'] ?? ''}', style: const TextStyle(color: bg, fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
              if (r != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: ratingColor(r), borderRadius: BorderRadius.circular(10)),
                  child: Text(r.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ),
            ]),
            const SizedBox(height: 8),
            const Divider(color: divider),
            if (rows.isEmpty) emptyMsg('ماكو إحصائيات لهذا اللاعب بهذي المباراة.') else ...rows,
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
          Column(children: [Text('$hw', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: greenL)), Text('فوز ${m.homeName}', style: const TextStyle(fontSize: 12, color: mute))]),
          Column(children: [Text('$d', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)), const Text('تعادل', style: TextStyle(fontSize: 12, color: mute))]),
          Column(children: [Text('$aw', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: gray)), Text('فوز ${m.awayName}', style: const TextStyle(fontSize: 12, color: mute))]),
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
            Expanded(child: Text('${e['atVs'] == '@' ? 'خارج' : 'أرض'} · ${e['competitionName'] ?? e['leagueName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
            Text('${e['score'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          ]),
        ));
      }
    }
    // الفورمة: آخر 5 مباريات
    final last = (sm?['lastFiveGames'] as List?) ?? [];
    for (final t in last) {
      final es = (t['events'] as List?) ?? [];
      if (es.isEmpty) continue;
      out.add(sectionTitle('آخر مباريات ${t['team']?['displayName'] ?? ''}'));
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
                Expanded(child: Text('${e['atVs'] == '@' ? 'ضد' : 'ضد'} ${e['opponent']?['displayName'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                Text('${e['score'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              ]),
            ),
        ]),
      ));
    }
    if (out.isEmpty) return emptyMsg('ماكو بيانات مواجهات لهذي المباراة.');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  Widget formChip(String r) {
    final l = r == 'W' ? 'ف' : r == 'L' ? 'خ' : r == 'D' ? 'ت' : '-';
    final c = r == 'W' ? green : r == 'L' ? const Color(0xFFB91C1C) : faint;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      child: Text(l, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }

  // ----- التعليق -----
  Widget commentary() {
    final cs = ((sm?['commentary'] as List?) ?? []).reversed.toList();
    if (cs.isEmpty) return emptyMsg('التعليق غير متوفر لهذي المباراة.');
    return Column(children: [
      const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 6), child: Text('التعليق من المصدر بالإنجليزي · الأحدث فوق', style: TextStyle(fontSize: 11, color: mute))),
      for (final c in cs.take(80))
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c['play']?['scoringPlay'] == true ? const Color(0xFF13261B) : card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 42, child: Text('${c['time']?['displayValue'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: greenL))),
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
