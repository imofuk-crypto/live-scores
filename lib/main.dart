import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ===== ألوان العلم العراقي =====
const bg = Color(0xFF0D0D0D); // أسود
const panel = Color(0xFF1A1A1A);
const line = Color(0xFF2C2C2C);
const red = Color(0xFFCE1126); // أحمر
const green = Color(0xFF00A651); // أخضر
const white = Color(0xFFFFFFFF);
const mute = Color(0xFF9A9A9A);

const appName = 'هدف';

// ===== البطولات (تكدر تضيف أو تحذف) =====
// الدوري العراقي والمصري غير متوفرين بمصدر البيانات الحالي.
const leagues = <List<String>>[
  ['fifa.world', 'كأس العالم'],
  ['fifa.worldq.afc', 'تصفيات آسيا لكأس العالم'],
  ['uefa.champions', 'دوري أبطال أوروبا'],
  ['eng.1', 'الدوري الإنجليزي'],
  ['esp.1', 'الدوري الإسباني'],
  ['ita.1', 'الدوري الإيطالي'],
  ['ger.1', 'الدوري الألماني'],
  ['fra.1', 'الدوري الفرنسي'],
  ['ksa.1', 'الدوري السعودي'],
  ['afc.champions', 'أبطال آسيا للنخبة'],
  ['afc.asian.cup', 'كأس آسيا'],
  ['uefa.europa', 'الدوري الأوروبي'],
  ['uefa.europa.conf', 'دوري المؤتمر'],
  ['uefa.nations', 'دوري الأمم الأوروبية'],
  ['por.1', 'الدوري البرتغالي'],
  ['ned.1', 'الدوري الهولندي'],
  ['tur.1', 'الدوري التركي'],
  ['usa.1', 'الدوري الأمريكي'],
  ['eng.fa', 'كأس الاتحاد الإنجليزي'],
  ['eng.league_cup', 'كأس الرابطة الإنجليزية'],
  ['esp.copa_del_rey', 'كأس ملك إسبانيا'],
  ['ita.coppa_italia', 'كأس إيطاليا'],
  ['ger.dfb_pokal', 'كأس ألمانيا'],
  ['fra.coupe_de_france', 'كأس فرنسا'],
];

// مصدر البيانات: واجهة ESPN غير الرسمية (للتجربة).
const api = 'https://site.api.espn.com/apis/site/v2/sports/soccer/';
const weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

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
  'accuratePasses': 'تمريرات صحيحة',
  'passPct': 'دقة التمرير',
  'totalTackles': 'الافتكاك',
  'effectiveTackles': 'افتكاك ناجح',
  'totalCrosses': 'العرضيات',
  'interceptions': 'قطع الكرة',
  'totalClearance': 'الإبعادات',
  'blockedShots': 'تسديدات مصدودة',
  'totalLongBalls': 'كرات طويلة',
};
const posNames = {'G': 'حارس', 'D': 'مدافع', 'M': 'وسط', 'F': 'مهاجم'};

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
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: appName,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme: const ColorScheme.dark(primary: green, secondary: red, surface: panel),
          appBarTheme: const AppBarTheme(backgroundColor: red, foregroundColor: white, centerTitle: false),
        ),
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Home(),
      );
}

// شريط العلم تحت العنوان
class FlagBar extends StatelessWidget implements PreferredSizeWidget {
  const FlagBar({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(6);
  @override
  Widget build(BuildContext context) => Column(children: [
        Container(height: 2, color: red),
        Container(height: 2, color: white),
        Container(height: 2, color: Colors.black),
      ]);
}

// ===== النماذج =====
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
  String get statusText {
    if (state == 'in') {
      return statusName == 'STATUS_HALFTIME' ? 'استراحة' : '${e['status']?['displayClock'] ?? 'مباشر'}';
    }
    if (state == 'post') return statusName == 'STATUS_POSTPONED' ? 'مؤجلة' : 'انتهت';
    return hm(date);
  }
}

class League {
  final String id, name;
  final String? logo;
  final List<Game> matches;
  League(this.id, this.name, this.logo, this.matches);
}

String two(int n) => n.toString().padLeft(2, '0');
String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
String ymd(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';
String dm(DateTime d) => '${d.day}/${d.month}/${d.year}';
String teamName(dynamic t) => '${t['team']?['shortDisplayName'] ?? t['team']?['displayName'] ?? ''}';

Widget logo(String? url, double size) => (url == null || url.isEmpty || url == 'null')
    ? SizedBox(width: size, height: size)
    : Image.network(url, width: size, height: size, fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => SizedBox(width: size, height: size));

Widget emptyMsg(String t) =>
    Padding(padding: const EdgeInsets.all(40), child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: mute)));

Widget card({required Widget child, EdgeInsets? margin}) => Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

// ===== المتابَعات (فرق وبطولات) =====
final follows = ValueNotifier<Set<String>>({});

Future<void> loadFollows() async {
  try {
    final p = await SharedPreferences.getInstance();
    follows.value = (p.getStringList('favs') ?? []).toSet();
  } catch (_) {}
}

Future<void> toggleFollow(String key) async {
  final s = {...follows.value};
  s.contains(key) ? s.remove(key) : s.add(key);
  follows.value = s;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favs', s.toList());
  } catch (_) {}
}

// مفتاح الفريق = رقمه، ومفتاح البطولة = L:رمزها
String leagueKey(String id) => 'L:$id';

// ===== الشاشة الرئيسية =====
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int day = 0;
  int tab = 1; // 0 = مبارياتي ، 1 = كل المباريات
  bool liveOnly = false;
  String search = '';
  bool searching = false;
  List<League> data = [];
  bool loading = true;
  String? error;
  DateTime? updated;
  Timer? timer;
  final searchCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadFollows();
    follows.addListener(_refresh);
    load();
    timer = Timer.periodic(const Duration(seconds: 30), (_) => load(silent: true));
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    follows.removeListener(_refresh);
    searchCtl.dispose();
    super.dispose();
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
    return '${weekdays[d.weekday - 1]} ${d.day}/${d.month}';
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) setState(() => loading = true);
    final d = ymd(dayDate(day));
    final results = await Future.wait(leagues.map((l) async {
      try {
        final r = await http.get(Uri.parse('$api${l[0]}/scoreboard?dates=$d')).timeout(const Duration(seconds: 15));
        if (r.statusCode != 200) return null;
        final j = jsonDecode(utf8.decode(r.bodyBytes));
        final lgs = j['leagues'] as List?;
        String? lg;
        if (lgs != null && lgs.isNotEmpty) {
          final logos = lgs.first['logos'] as List?;
          if (logos != null && logos.isNotEmpty) lg = '${logos.first['href']}';
        }
        final evs = (j['events'] as List? ?? []).map((e) => Game(e, l[0], l[1])).toList();
        return League(l[0], l[1], lg, evs);
      } catch (_) {
        return null;
      }
    }));
    final ok = results.whereType<League>().toList();
    if (!mounted) return;
    setState(() {
      loading = false;
      if (ok.isEmpty && data.isEmpty) {
        error = 'ما كدرت أوصل للنتائج. تأكد من الإنترنت واسحب للتحديث.';
      } else if (ok.isNotEmpty) {
        error = null;
        data = ok;
        updated = DateTime.now();
      }
    });
  }

  void goDay(int o) {
    setState(() {
      day = o;
      data = [];
    });
    load();
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dayDate(day),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(colorScheme: const ColorScheme.dark(primary: red, onPrimary: white, surface: panel)),
        child: child!,
      ),
    );
    if (picked == null) return;
    final today = DateTime(now.year, now.month, now.day);
    goDay(DateTime(picked.year, picked.month, picked.day).difference(today).inDays);
  }

  int get liveCount => data.fold<int>(0, (a, l) => a + l.matches.where((m) => m.isLive).length);

  bool followed(Game m) {
    final f = follows.value;
    return f.contains(leagueKey(m.leagueId)) || f.contains('${m.home['team']['id']}') || f.contains('${m.away['team']['id']}');
  }

  bool matchesSearch(Game m) {
    if (search.isEmpty) return true;
    final q = search.toLowerCase();
    return '${m.home['team']['displayName']}'.toLowerCase().contains(q) ||
        '${m.away['team']['displayName']}'.toLowerCase().contains(q) ||
        m.leagueName.contains(search);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: searching
            ? TextField(
                controller: searchCtl,
                autofocus: true,
                style: const TextStyle(color: white, fontSize: 16),
                cursorColor: white,
                decoration: const InputDecoration(hintText: 'ابحث عن فريق أو بطولة', hintStyle: TextStyle(color: Colors.white70), border: InputBorder.none),
                onChanged: (v) => setState(() => search = v.trim()),
              )
            : const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.sports_soccer, size: 26),
                SizedBox(width: 8),
                Text(appName, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24)),
              ]),
        bottom: const FlagBar(),
        actions: [
          if (!searching) liveToggle(),
          if (!searching) IconButton(tooltip: 'اختيار يوم', onPressed: pickDate, icon: const Icon(Icons.calendar_month)),
          IconButton(
            onPressed: () => setState(() {
              searching = !searching;
              if (!searching) {
                search = '';
                searchCtl.clear();
              }
            }),
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
        ],
      ),
      body: Column(children: [
        Container(
          color: const Color(0xFF141414),
          child: Row(children: [tabBtn(0, 'مبارياتي'), tabBtn(1, 'كل المباريات')]),
        ),
        dayBar(),
        Expanded(child: body()),
      ]),
    );
  }

  Widget liveToggle() {
    final n = liveCount;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      child: GestureDetector(
        onTap: () => setState(() => liveOnly = !liveOnly),
        child: Stack(clipBehavior: Clip.none, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: liveOnly ? white : Colors.black26,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('مباشر', style: TextStyle(color: liveOnly ? red : white, fontWeight: FontWeight.w800)),
          ),
          if (n > 0)
            Positioned(
              top: -6,
              left: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(minWidth: 20),
                decoration: BoxDecoration(color: green, shape: BoxShape.circle, border: Border.all(color: white, width: 1.5)),
                child: Text('$n', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
              ),
            ),
        ]),
      ),
    );
  }

  Widget tabBtn(int i, String label) => Expanded(
        child: InkWell(
          onTap: () => setState(() => tab = i),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tab == i ? red : Colors.transparent, width: 3))),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(color: tab == i ? white : mute, fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      );

  Widget dayBar() {
    final count = visibleGames().fold<int>(0, (a, g) => a + g.value.length);
    return Container(
      color: const Color(0xFF141414),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(children: [
        IconButton(onPressed: () => goDay(day - 1), icon: const Icon(Icons.chevron_right, color: mute)),
        Expanded(
          child: GestureDetector(
            onTap: pickDate,
            child: Column(children: [
              Text(dayLabel(day), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              Text(loading && data.isEmpty ? '...' : '$count مباراة', style: const TextStyle(color: mute, fontSize: 12)),
            ]),
          ),
        ),
        IconButton(onPressed: () => goDay(day + 1), icon: const Icon(Icons.chevron_left, color: mute)),
      ]),
    );
  }

  // البطولات ومبارياتها بعد الفلاتر
  List<MapEntry<League, List<Game>>> visibleGames() {
    final out = <MapEntry<League, List<Game>>>[];
    for (final lg in data) {
      var ms = lg.matches.where(matchesSearch).toList();
      if (liveOnly) ms = ms.where((m) => m.isLive).toList();
      if (tab == 0) ms = ms.where(followed).toList();
      if (ms.isEmpty) continue;
      ms.sort((a, b) {
        int rank(Game g) => g.isLive ? 0 : g.state == 'pre' ? 1 : 2;
        final r = rank(a) - rank(b);
        return r != 0 ? r : a.date.compareTo(b.date);
      });
      out.add(MapEntry(lg, ms));
    }
    // البطولات اللي بيها مباريات مباشرة أولاً
    out.sort((a, b) => (a.value.any((m) => m.isLive) ? 0 : 1) - (b.value.any((m) => m.isLive) ? 0 : 1));
    return out;
  }

  Widget body() {
    if (loading && data.isEmpty) return const Center(child: CircularProgressIndicator(color: green));
    if (error != null) return msg(error!);
    final groups = visibleGames();
    if (groups.isEmpty) {
      if (tab == 0) {
        return msg('ما تتابع أي فريق أو بطولة بعد.\n\nاضغط ☆ جنب اسم البطولة، أو افتح أي مباراة واضغط ☆ تحت الفريق.');
      }
      return msg(liveOnly
          ? 'ماكو مباريات مباشرة هسه.'
          : search.isNotEmpty
              ? 'ماكو نتائج للبحث "$search".'
              : 'ماكو مباريات بهذا اليوم بالبطولات المتوفرة.');
    }
    final live = groups.where((g) => g.value.any((m) => m.isLive)).toList();
    final rest = groups.where((g) => !g.value.any((m) => m.isLive)).toList();
    return RefreshIndicator(
      color: green,
      onRefresh: () => load(silent: true),
      child: ListView(padding: const EdgeInsets.fromLTRB(10, 6, 10, 20), children: [
        if (live.isNotEmpty) sectionChip('البطولات', live: true),
        for (final g in live) leagueCard(g.key, g.value),
        if (rest.isNotEmpty && live.isNotEmpty) sectionChip('باقي المباريات'),
        for (final g in rest) leagueCard(g.key, g.value),
      ]),
    );
  }

  Widget sectionChip(String t, {bool live = false}) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          margin: const EdgeInsets.fromLTRB(2, 8, 2, 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: t, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (live) const TextSpan(text: ' - مباشر', style: TextStyle(color: red, fontWeight: FontWeight.w800)),
          ])),
        ),
      );

  Widget msg(String t) => RefreshIndicator(onRefresh: () => load(), child: ListView(children: [emptyMsg(t)]));

  Widget leagueCard(League lg, List<Game> ms) {
    final fk = leagueKey(lg.id);
    final isF = follows.value.contains(fk);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StandingsPage(id: lg.id, name: lg.name))),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line, width: 1.5))),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(6)),
                child: logo(lg.logo, 28),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(lg.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
              IconButton(
                onPressed: () => toggleFollow(fk),
                icon: Icon(isF ? Icons.star : Icons.star_border, color: isF ? const Color(0xFFFFC107) : mute),
              ),
              const Icon(Icons.chevron_left, color: mute),
            ]),
          ),
        ),
        for (var i = 0; i < ms.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: line, indent: 16, endIndent: 16),
          matchCard(ms[i]),
        ],
      ]),
    );
  }

  Widget teamBlock(dynamic t) => Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(height: 58, width: 58, child: Center(child: logo('${t['team']['logo'] ?? ''}', 54))),
        const SizedBox(height: 8),
        Text(
          '${t['team']['shortDisplayName'] ?? t['team']['displayName'] ?? ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.2),
        ),
      ]);

  Widget matchCard(Game m) {
    Widget center;
    if (m.state == 'pre') {
      center = Column(mainAxisSize: MainAxisSize.min, children: [
        Text(hm(m.date), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(day == 0 ? 'اليوم' : dayLabel(day), style: const TextStyle(color: mute, fontSize: 12)),
      ]);
    } else {
      final post = m.state == 'post';
      center = Column(mainAxisSize: MainAxisSize.min, children: [
        Text(
          m.statusText,
          style: TextStyle(color: m.isLive ? const Color(0xFFFF5A5A) : mute, fontWeight: FontWeight.w800, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          '${m.home['score']} - ${m.away['score']}',
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: post ? white.withValues(alpha: .85) : white),
        ),
      ]);
    }
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchPage(game: m))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(child: teamBlock(m.home)),
          SizedBox(width: 120, child: Center(child: center)),
          Expanded(child: teamBlock(m.away)),
        ]),
      ),
    );
  }
}

// ===== شاشة المباراة =====
const playerStatNames = {
  'totalGoals': 'أهداف',
  'goalAssists': 'تمريرات حاسمة',
  'totalShots': 'تسديدات',
  'shotsOnTarget': 'على المرمى',
  'saves': 'تصديات',
  'goalsConceded': 'أهداف مستقبلة',
  'shotsFaced': 'تسديدات واجهها',
  'foulsCommitted': 'أخطاء ارتكبها',
  'foulsSuffered': 'أخطاء عليه',
  'offsides': 'تسلل',
  'yellowCards': 'بطاقات صفراء',
  'redCards': 'بطاقات حمراء',
  'ownGoals': 'أهداف ذاتية',
};
const eventNames = {
  'Kickoff': 'بداية المباراة',
  'Halftime': 'نهاية الشوط الأول',
  'Start 2nd Half': 'بداية الشوط الثاني',
  'End Regular Time': 'نهاية الوقت الأصلي',
  'Full Time': 'نهاية المباراة',
  'Start Extra Time': 'بداية الوقت الإضافي',
  'End Extra Time': 'نهاية الوقت الإضافي',
  'Start Shootout': 'ركلات الترجيح',
};

String lastName(String n) {
  final parts = n.trim().split(' ');
  return parts.length > 1 ? parts.sublist(1).join(' ') : n;
}

class MatchPage extends StatefulWidget {
  final Game game;
  const MatchPage({super.key, required this.game});
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  dynamic summary;
  bool loading = true;
  Timer? timer;

  Game get m => widget.game;
  String get homeId => '${m.home['team']['id']}';

  @override
  void initState() {
    super.initState();
    fetch();
    if (m.isLive) timer = Timer.periodic(const Duration(seconds: 30), (_) => fetch());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      final r = await http.get(Uri.parse('$api${m.leagueId}/summary?event=${m.id}')).timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) summary = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  // النتيجة الحية من الملخص إذا متوفرة
  List get headerComps {
    final c = summary?['header']?['competitions'];
    if (c is List && c.isNotEmpty && c.first['competitors'] is List) return c.first['competitors'] as List;
    return m.comps;
  }

  String scoreOf(String side) {
    for (final t in headerComps) {
      if (t['homeAway'] == side) return '${t['score'] ?? ''}';
    }
    return side == 'home' ? '${m.home['score']}' : '${m.away['score']}';
  }

  // ===== حالة المباراة الحية من الملخص =====
  dynamic get liveStatus {
    final c = summary?['header']?['competitions'];
    if (c is List && c.isNotEmpty && c.first['status'] is Map) return c.first['status'];
    return m.e['status'];
  }

  String get liveState => '${liveStatus?['type']?['state'] ?? m.state}';

  String get liveText {
    final st = liveStatus;
    final name = '${st?['type']?['name'] ?? ''}';
    if (liveState == 'in') return name == 'STATUS_HALFTIME' ? 'استراحة' : '${st?['displayClock'] ?? 'مباشر'}';
    if (liveState == 'post') {
      if (name == 'STATUS_POSTPONED') return 'مؤجلة';
      if (name.contains('PEN') || name.contains('SHOOTOUT')) return 'انتهت (ترجيح)';
      if (name.contains('AET') || name.contains('EXTRA')) return 'انتهت (إضافي)';
      return 'انتهت';
    }
    return '';
  }

  Color teamColor(dynamic t, Color fallback) {
    final hex = '${t['team']?['color'] ?? ''}'.replaceAll('#', '');
    final v = int.tryParse(hex, radix: 16);
    if (hex.length != 6 || v == null) return fallback;
    return Color(0xFF000000 | v);
  }

  // الهدافين لكل فريق: "اللاعب 8', 41'"
  Map<String, List<String>> scorerLines() {
    List evs = (summary?['keyEvents'] as List?) ?? [];
    if (evs.isEmpty) evs = (m.c['details'] as List?) ?? [];
    final order = <String, List<String>>{'home': [], 'away': []};
    final mins = <String, Map<String, List<String>>>{'home': {}, 'away': {}};
    for (final e in evs) {
      if (e['scoringPlay'] != true) continue;
      final side = '${e['team']?['id']}' == homeId ? 'home' : 'away';
      final ps = (e['participants'] as List?) ?? (e['athletesInvolved'] as List?) ?? [];
      var name = ps.isEmpty ? 'هدف' : '${ps.first['athlete']?['displayName'] ?? ps.first['displayName'] ?? ''}';
      name = lastName(name);
      final t = '${e['type']?['text'] ?? ''}'.toLowerCase();
      var clock = '${e['clock']?['displayValue'] ?? ''}';
      if (e['penaltyKick'] == true || t.contains('penalty')) clock += ' (ج)';
      if (e['ownGoal'] == true || t.contains('own')) clock += ' (ذ)';
      if (!mins[side]!.containsKey(name)) {
        mins[side]![name] = [];
        order[side]!.add(name);
      }
      mins[side]![name]!.add(clock);
    }
    return {
      for (final s in ['home', 'away']) s: [for (final n in order[s]!) '$n ${mins[s]![n]!.join('، ')}'],
    };
  }

  List<String> redCards(String side) {
    final out = <String>[];
    for (final e in (summary?['keyEvents'] as List?) ?? []) {
      final t = '${e['type']?['text'] ?? ''}'.toLowerCase();
      if (!(t.contains('red') || e['redCard'] == true)) continue;
      if (('${e['team']?['id']}' == homeId ? 'home' : 'away') != side) continue;
      final ps = (e['participants'] as List?) ?? [];
      out.add('${ps.isEmpty ? '' : lastName('${ps.first['athlete']?['displayName'] ?? ''}')} ${e['clock']?['displayValue'] ?? ''}');
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final sc = loading ? {'home': <String>[], 'away': <String>[]} : scorerLines();
    final rh = loading ? <String>[] : redCards('home');
    final ra = loading ? <String>[] : redCards('away');
    final rows = [sc['home']!.length, sc['away']!.length].reduce((a, b) => a > b ? a : b) + [rh.length, ra.length].reduce((a, b) => a > b ? a : b);
    final top = MediaQuery.of(context).padding.top + kToolbarHeight;
    final expanded = top + 250 + 24.0 * rows - MediaQuery.of(context).padding.top;
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: bg,
        body: NestedScrollView(
          headerSliverBuilder: (c, inner) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: expanded,
              backgroundColor: const Color(0xFF111111),
              foregroundColor: white,
              centerTitle: true,
              title: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(m.leagueName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text(dm(m.date), style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ]),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: safe(() => header(sc, rh, ra, top)),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(58),
                child: Container(
                  color: const Color(0xFF161616),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: green, width: 2),
                      color: green.withValues(alpha: .12),
                    ),
                    labelColor: white,
                    unselectedLabelColor: mute,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tabs: [
                      const Tab(height: 40, text: 'التفاصيل'),
                      const Tab(height: 40, text: 'التشكيلة'),
                      const Tab(height: 40, text: 'الإحصائيات'),
                      Tab(
                        height: 40,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          if (liveState == 'in') const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.circle, size: 8, color: red)),
                          const Text('الترتيب'),
                        ]),
                      ),
                      const Tab(height: 40, text: 'التعليق'),
                      const Tab(height: 40, text: 'المواجهات'),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: loading
              ? const Center(child: CircularProgressIndicator(color: green))
              : TabBarView(children: [safe(overview), safe(lineups), safe(stats), safe(table), safe(commentary), safe(form)]),
        ),
      ),
    );
  }

  Widget safe(Widget Function() b) {
    try {
      return b();
    } catch (e) {
      return ListView(children: [emptyMsg('صار خطأ بعرض هذا القسم:\n$e')]);
    }
  }

  Widget header(Map<String, List<String>> sc, List<String> rh, List<String> ra, double top) {
    final hc = teamColor(m.home, red);
    final ac = teamColor(m.away, green);
    final state = liveState;
    Widget center;
    if (state == 'pre') {
      center = Column(mainAxisSize: MainAxisSize.min, children: [
        Text(hm(m.date), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
        Text('${weekdays[m.date.weekday - 1]} ${dm(m.date)}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ]);
    } else {
      center = Column(mainAxisSize: MainAxisSize.min, children: [
        if (state == 'in')
          Text(liveText, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFFF5A5A), fontWeight: FontWeight.w900, fontSize: 16)),
        Text('${scoreOf('home')} - ${scoreOf('away')}',
            textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, height: 1.1)),
        if (state != 'in') Text(liveText, style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
      ]);
    }

    Widget lines(List<String> ls, TextAlign a, {String prefix = ''}) => Column(
          crossAxisAlignment: a == TextAlign.end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            for (final l in ls)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('$prefix$l', textAlign: a, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ),
          ],
        );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color.lerp(hc, Colors.black, .55)!, const Color(0xFF111111), Color.lerp(ac, Colors.black, .55)!],
          stops: const [0, .5, 1],
        ),
      ),
      padding: EdgeInsets.fromLTRB(10, top + 8, 10, 66),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: bigTeam(m.home)),
          SizedBox(width: 140, child: Padding(padding: const EdgeInsets.only(top: 14), child: center)),
          Expanded(child: bigTeam(m.away)),
        ]),
        if (sc['home']!.isNotEmpty || sc['away']!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: lines(sc['home']!, TextAlign.end)),
              const SizedBox(width: 44, child: Center(child: Icon(Icons.sports_soccer, size: 20, color: Colors.white70))),
              Expanded(child: lines(sc['away']!, TextAlign.start)),
            ]),
          ),
        if (rh.isNotEmpty || ra.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: lines(rh, TextAlign.end)),
              const SizedBox(width: 44, child: Center(child: Text('🟥', style: TextStyle(fontSize: 14)))),
              Expanded(child: lines(ra, TextAlign.start)),
            ]),
          ),
      ]),
    );
  }

  Widget bigTeam(dynamic t) {
    final id = '${t['team']['id']}';
    return ValueListenableBuilder<Set<String>>(
      valueListenable: follows,
      builder: (_, f, __) => Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(height: 84, child: Center(child: logo('${t['team']['logo'] ?? ''}', 80))),
        const SizedBox(height: 8),
        Text('${t['team']['shortDisplayName'] ?? t['team']['displayName'] ?? ''}',
            textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => toggleFollow(id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: f.contains(id) ? white : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: white.withValues(alpha: .7)),
            ),
            child: Text(f.contains(id) ? 'متابَع ✓' : 'متابعة',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: f.contains(id) ? Colors.black : white)),
          ),
        ),
      ]),
    );
  }

  // ===== متتبع المباراة: موقع آخر حدث على الملعب =====
  Widget? trackerCard() {
    final cs = (summary?['commentary'] as List?) ?? [];
    dynamic last;
    for (final c in cs.reversed) {
      final p = c['play'];
      if (p is Map && p['fieldPositionX'] is num && p['fieldPositionY'] is num) {
        last = c;
        break;
      }
    }
    if (last == null) return null;
    double norm(num v) {
      var d = v.toDouble();
      if (d > 1) d = d / 100;
      return d.clamp(0.03, 0.97).toDouble();
    }

    final p = last['play'];
    final x = norm(p['fieldPositionX'] as num), y = norm(p['fieldPositionY'] as num);
    final team = '${p['team']?['displayName'] ?? ''}';
    final type = '${p['type']?['text'] ?? ''}';
    final isHome = '${p['team']?['id'] ?? ''}' == homeId || team == '${m.home['team']['displayName']}';
    return card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(children: [
            const Text('متتبع المباراة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const Spacer(),
            Text('آخر حدث ${last['time']?['displayValue'] ?? ''}', style: const TextStyle(color: mute, fontSize: 12)),
          ]),
        ),
        AspectRatio(
          aspectRatio: 1.7,
          child: LayoutBuilder(builder: (c, box) {
            final w = box.maxWidth, h = box.maxHeight;
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF256B2A), Color(0xFF2E7D32)]),
              ),
              child: CustomPaint(
                painter: PitchPainterH(),
                child: Stack(children: [
                  Positioned(
                    left: x * w - 13,
                    top: y * h - 13,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6)],
                      ),
                      child: const Icon(Icons.sports_soccer, size: 20, color: Colors.black),
                    ),
                  ),
                ]),
              ),
            );
          }),
        ),
        Container(
          color: const Color(0xFF1B3D1E),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Container(width: 4, height: 30, color: isHome ? red : green),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(team, style: const TextStyle(fontWeight: FontWeight.w900, fontStyle: FontStyle.italic)),
                Text(type, style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget sectionTitle(String t) =>
      Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 6), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)));

  // ----- المباراة: الأحداث + معلومات -----
  Widget overview() {
    final kes = (summary?['keyEvents'] as List?) ?? [];
    final children = <Widget>[];
    final tr = liveState == 'pre' ? null : trackerCard();
    if (tr != null) children.add(tr);
    if (kes.isNotEmpty) {
      children.add(card(child: Column(children: [sectionTitle('مجريات المباراة'), for (final e in kes) keyEventRow(e), const SizedBox(height: 8)])));
    } else {
      final det = (m.c['details'] as List?) ?? [];
      if (det.isNotEmpty) {
        children.add(card(child: Column(children: [sectionTitle('مجريات المباراة'), for (final e in det) keyEventRow(e), const SizedBox(height: 8)])));
      }
    }
    children.add(infoCard());
    final leaders = (summary?['leaders'] as List?) ?? [];
    if (leaders.isNotEmpty) children.add(leadersCard(leaders));
    return ListView(padding: const EdgeInsets.all(10), children: children);
  }

  Widget keyEventRow(dynamic e) {
    final typeText = '${e['type']?['text'] ?? ''}';
    final team = e['team'];
    final parts = ((e['participants'] as List?) ?? (e['athletesInvolved'] as List?) ?? [])
        .map((x) => '${x['athlete']?['displayName'] ?? x['displayName'] ?? ''}')
        .where((s) => s.isNotEmpty)
        .toList();
    final clock = '${e['clock']?['displayValue'] ?? ''}';
    if (team == null || team is! Map) {
      // حدث عام مثل بداية/نهاية الشوط
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(children: [
          const Expanded(child: Divider(color: line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(eventNames[typeText] ?? typeText, style: const TextStyle(color: mute, fontSize: 12)),
          ),
          const Expanded(child: Divider(color: line)),
        ]),
      );
    }
    final lower = typeText.toLowerCase();
    String icon;
    String text;
    if (e['scoringPlay'] == true) {
      icon = e['ownGoal'] == true || lower.contains('own') ? '⚽ ذاتي' : (e['penaltyKick'] == true || lower.contains('penalty')) ? '⚽ جزاء' : '⚽';
      text = parts.isEmpty ? 'هدف' : parts.first;
      if (parts.length > 1) text += '\nصناعة: ${parts[1]}';
    } else if (lower.contains('substitution') || e['substitution'] == true) {
      icon = '🔄';
      text = parts.length >= 2 ? '⬆ ${parts[0]}\n⬇ ${parts[1]}' : (parts.isEmpty ? 'تبديل' : parts.first);
    } else if (lower.contains('red') || e['redCard'] == true) {
      icon = '🟥';
      text = parts.isEmpty ? 'بطاقة حمراء' : parts.first;
    } else if (lower.contains('yellow') || e['yellowCard'] == true) {
      icon = '🟨';
      text = parts.isEmpty ? 'بطاقة صفراء' : parts.first;
    } else {
      icon = '•';
      text = parts.isEmpty ? typeText : parts.join('، ');
    }
    final isHome = '${team['id']}' == homeId;
    final content = Text('$icon $text', textAlign: isHome ? TextAlign.start : TextAlign.end, style: const TextStyle(fontSize: 13));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: isHome ? content : const SizedBox()),
        Container(
          width: 46,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(8)),
          child: Text(clock, textAlign: TextAlign.center, style: const TextStyle(color: green, fontWeight: FontWeight.w800)),
        ),
        Expanded(child: isHome ? const SizedBox() : content),
      ]),
    );
  }

  Widget infoCard() {
    final gi = summary?['gameInfo'];
    final venue = gi?['venue']?['fullName'] ?? m.c['venue']?['fullName'];
    final city = gi?['venue']?['address']?['city'];
    final att = gi?['attendance'];
    final refs = (gi?['officials'] as List?) ?? [];
    final ref = refs.isNotEmpty ? (refs.first['displayName'] ?? refs.first['fullName']) : null;
    Widget row(IconData i, String label, String v) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Icon(i, size: 18, color: green),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: mute)),
            const Spacer(),
            Flexible(child: Text(v, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis)),
          ]),
        );
    return card(
      child: Column(children: [
        sectionTitle('معلومات المباراة'),
        row(Icons.event, 'الموعد', '${weekdays[m.date.weekday - 1]} ${dm(m.date)} · ${hm(m.date)}'),
        if (venue != null) row(Icons.stadium, 'الملعب', '$venue${city != null ? '، $city' : ''}'),
        if (ref != null) row(Icons.sports, 'الحكم', '$ref'),
        if (att != null && '$att' != '0') row(Icons.groups, 'الحضور', '$att'),
        row(Icons.emoji_events, 'البطولة', m.leagueName),
        const SizedBox(height: 6),
      ]),
    );
  }

  Widget leadersCard(List leaders) {
    final rows = <Widget>[];
    for (final t in leaders) {
      for (final cat in ((t['leaders'] as List?) ?? []).take(2)) {
        final ls = (cat['leaders'] as List?) ?? [];
        if (ls.isEmpty) continue;
        final l = ls.first;
        rows.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(children: [
            logo('${t['team']?['logo'] ?? ''}', 20),
            const SizedBox(width: 8),
            Expanded(child: Text('${l['athlete']?['displayName'] ?? ''}', overflow: TextOverflow.ellipsis)),
            Text('${cat['displayName'] ?? ''}: ${l['displayValue'] ?? ''}', style: const TextStyle(color: mute, fontSize: 12)),
          ]),
        ));
      }
    }
    if (rows.isEmpty) return const SizedBox();
    return card(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [sectionTitle('أبرز اللاعبين'), ...rows, const SizedBox(height: 6)]));
  }

  // ----- التشكيلة على الملعب -----
  List get rosters {
    final r = ((summary?['rosters'] as List?) ?? []).where((x) => ((x['roster'] as List?) ?? []).isNotEmpty).toList();
    r.sort((x, y) => (x['homeAway'] == 'home' ? 0 : 1) - (y['homeAway'] == 'home' ? 0 : 1));
    return r;
  }

  List<List<dynamic>>? lines(dynamic r) {
    final list = (r['roster'] as List?) ?? [];
    final starters = list.where((p) => p['starter'] == true).toList()
      ..sort((x, y) => (int.tryParse('${x['formationPlace']}') ?? 99).compareTo(int.tryParse('${y['formationPlace']}') ?? 99));
    final f = '${r['formation'] ?? ''}'.split('-').map((s) => int.tryParse(s.trim()) ?? 0).where((n) => n > 0).toList();
    if (starters.length != 11 || f.isEmpty || f.fold<int>(0, (a, b) => a + b) != 10) return null;
    final out = <List<dynamic>>[
      [starters.first]
    ];
    var i = 1;
    for (final n in f) {
      out.add(starters.sublist(i, i + n));
      i += n;
    }
    return out;
  }

  int lineupSide = 0;

  Widget lineups() {
    final rs = rosters;
    if (rs.isEmpty) return ListView(children: [emptyMsg('التشكيلة تنزل عادةً قبل المباراة بساعة.')]);
    final idx = lineupSide >= rs.length ? 0 : lineupSide;
    final r = rs[idx];
    final ls = lines(r);
    return ListView(padding: const EdgeInsets.all(10), children: [
      if (rs.length > 1) teamSwitch(rs, idx),
      if (ls != null) teamPitch(r, ls),
      if (liveState != 'pre')
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 2, 8, 10),
          child: Text('التقييمات تقديرية، محسوبة من إحصائيات اللاعب بهذي المباراة.', style: TextStyle(color: mute, fontSize: 12)),
        ),
      benchCard(r, showStarters: ls == null),
    ]);
  }

  Widget teamSwitch(List rs, int idx) => Container(
        margin: const EdgeInsets.fromLTRB(30, 4, 30, 14),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(30)),
        child: Row(children: [
          for (var i = 0; i < rs.length && i < 2; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => lineupSide = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: i == idx ? green : Colors.transparent, borderRadius: BorderRadius.circular(26)),
                  child: Text(
                    '${rs[i]['team']?['shortDisplayName'] ?? rs[i]['team']?['displayName'] ?? ''}',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: i == idx ? white : green),
                  ),
                ),
              ),
            ),
        ]),
      );

  Widget teamPitch(dynamic r, List<List<dynamic>> ls) {
    final isHome = r['homeAway'] == 'home';
    final tc = isHome ? teamColor(m.home, red) : teamColor(m.away, green);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 0.72,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2E7D32), Color(0xFF2A7430), Color(0xFF2E7D32), Color(0xFF2A7430)],
              stops: [0, .25, .5, .75],
              tileMode: TileMode.repeated,
            ),
          ),
          child: CustomPaint(
            painter: PitchPainter(),
            child: Stack(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 18, 4, 40),
                child: Column(children: [
                  // الحارس تحت
                  for (final ln in ls.reversed)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [for (final p in ln) Expanded(child: Center(child: pitchPlayer(p, tc)))],
                      ),
                    ),
                ]),
              ),
              Positioned(
                left: 12,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(16)),
                  child: Text('${r['formation'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  // تقييم تقديري من 10 حسب إحصائيات اللاعب بالمباراة
  double? estRating(dynamic p) {
    if (liveState == 'pre') return null;
    final st = (p['stats'] as List?) ?? [];
    if (st.isEmpty) return null;
    if (p['starter'] != true && p['subbedIn'] != true) return null;
    double v(String n) {
      for (final s in st) {
        if (s['name'] == n) return (s['value'] is num) ? (s['value'] as num).toDouble() : double.tryParse('${s['displayValue']}') ?? 0;
      }
      return 0;
    }

    final isGk = '${p['position']?['abbreviation'] ?? ''}'.startsWith('G');
    var r = 6.3;
    r += v('totalGoals') * 1.0;
    r += v('goalAssists') * 0.6;
    r += v('shotsOnTarget') * 0.2;
    r += (v('totalShots') - v('shotsOnTarget')) * 0.03;
    r += v('foulsSuffered') * 0.06;
    r -= v('foulsCommitted') * 0.08;
    r -= v('offsides') * 0.05;
    r -= v('yellowCards') * 0.3;
    r -= v('redCards') * 1.5;
    r -= v('ownGoals') * 0.8;
    if (isGk) {
      r += v('saves') * 0.25;
      r -= v('goalsConceded') * 0.3;
    }
    return r.clamp(3.0, 10.0).toDouble();
  }

  Color ratingColor(double r) {
    if (r >= 8) return const Color(0xFF1E88E5);
    if (r >= 7) return const Color(0xFF43A047);
    if (r >= 6) return const Color(0xFFF59E0B);
    return const Color(0xFFE53935);
  }

  Widget badge(String t, Color c, {Color fg = white}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(10)),
        child: Text(t, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
      );

  Widget pitchPlayer(dynamic p, Color tc) {
    final mk = marks(p);
    final rating = estRating(p);
    final name = lastName('${p['athlete']?['displayName'] ?? ''}');
    final head = '${p['athlete']?['headshot']?['href'] ?? ''}';
    final jersey = '${p['jersey'] ?? ''}';
    final avatar = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(tc, Colors.black, .15),
        border: Border.all(color: white, width: 2.5),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
      ),
      clipBehavior: Clip.antiAlias,
      child: head.isNotEmpty && head != 'null'
          ? Image.network(head, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(jersey, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17))))
          : Center(child: Text(jersey, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17))),
    );
    return GestureDetector(
      onTap: () => showPlayer(p),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 64,
          height: 54,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            avatar,
            // رقم القميص
            if (head.isNotEmpty && head != 'null')
              Positioned(
                top: -6,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: white, shape: BoxShape.circle, border: Border.all(color: Colors.black26)),
                  child: Text(jersey, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ),
            if (p['captain'] == true)
              Positioned(top: -6, right: 2, child: badge('C', const Color(0xFFFFC107), fg: Colors.black)),
            if (rating != null) Positioned(bottom: -4, left: -2, child: badge(rating.toStringAsFixed(1), ratingColor(rating))),
            if (p['subbedOut'] == true)
              Positioned(
                top: 14,
                left: -4,
                child: Container(
                  decoration: const BoxDecoration(color: white, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_downward, size: 15, color: Color(0xFFE53935)),
                ),
              ),
            if (mk['g']! > 0)
              Positioned(
                top: -6,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: const BoxDecoration(color: white, shape: BoxShape.circle),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.sports_soccer, size: 15, color: Colors.black),
                    if (mk['g']! > 1) Text('${mk['g']}', style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900)),
                  ]),
                ),
              ),
            if (mk['r']! > 0 || mk['y']! > 0)
              Positioned(
                bottom: -2,
                right: 0,
                child: Container(
                  width: 11,
                  height: 15,
                  decoration: BoxDecoration(
                    color: mk['r']! > 0 ? const Color(0xFFE53935) : const Color(0xFFFFC107),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: white, width: 1.5),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 5),
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, shadows: [Shadow(color: Colors.black54, blurRadius: 3)])),
      ]),
    );
  }

  Map<String, int> marks(dynamic p) {
    final plays = (p['plays'] as List?) ?? [];
    var g = 0, y = 0, r = 0;
    for (final pl in plays) {
      if (pl['scoringPlay'] == true && pl['didAssist'] != true && pl['ownGoal'] != true) g++;
      if (pl['yellowCard'] == true) y++;
      if (pl['redCard'] == true) r++;
    }
    return {'g': g, 'y': y, 'r': r};
  }

  Widget benchCard(dynamic r, {required bool showStarters}) {
    final list = (r['roster'] as List?) ?? [];
    final starters = list.where((p) => p['starter'] == true).toList()
      ..sort((x, y) => (int.tryParse('${x['formationPlace']}') ?? 99).compareTo(int.tryParse('${y['formationPlace']}') ?? 99));
    final subs = list.where((p) => p['starter'] != true).toList()..sort((x, y) => (x['subbedIn'] == true ? 0 : 1) - (y['subbedIn'] == true ? 0 : 1));
    final logos = r['team']?['logos'] as List?;
    final isHome = r['homeAway'] == 'home';
    return card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: isHome ? green : red,
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            logo(logos != null && logos.isNotEmpty ? '${logos.first['href']}' : null, 22),
            const SizedBox(width: 8),
            Expanded(child: Text('${r['team']?['displayName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800))),
            if (r['formation'] != null) Text('${r['formation']}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        ),
        if (showStarters) ...[
          const Padding(padding: EdgeInsets.fromLTRB(12, 10, 12, 4), child: Text('الأساسيين', style: TextStyle(color: mute))),
          for (final p in starters) playerRow(p),
        ],
        if (subs.isNotEmpty) const Padding(padding: EdgeInsets.fromLTRB(12, 10, 12, 4), child: Text('الاحتياط', style: TextStyle(color: mute))),
        for (final p in subs) playerRow(p),
        const SizedBox(height: 8),
      ]),
    );
  }

  Widget playerRow(dynamic p) {
    final pos = '${p['position']?['abbreviation'] ?? ''}';
    final mk = marks(p);
    return InkWell(
      onTap: () => showPlayer(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: line, shape: BoxShape.circle),
            child: Text('${p['jersey'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('${p['athlete']?['displayName'] ?? ''}', overflow: TextOverflow.ellipsis)),
          if (mk['g']! > 0) Text(' ⚽' * mk['g']!),
          if (mk['y']! > 0) const Text(' 🟨'),
          if (mk['r']! > 0) const Text(' 🟥'),
          if (p['subbedIn'] == true) const Icon(Icons.arrow_upward, size: 16, color: green),
          if (p['subbedOut'] == true) const Icon(Icons.arrow_downward, size: 16, color: red),
          const SizedBox(width: 6),
          Text(posNames[pos.isEmpty ? '' : pos[0]] ?? pos, style: const TextStyle(color: mute, fontSize: 12)),
          if (estRating(p) != null) ...[
            const SizedBox(width: 8),
            badge(estRating(p)!.toStringAsFixed(1), ratingColor(estRating(p)!)),
          ],
        ]),
      ),
    );
  }

  void showPlayer(dynamic p) {
    final st = (p['stats'] as List?) ?? [];
    final rows = <Widget>[];
    for (final s in st) {
      final name = '${s['name']}';
      final label = playerStatNames[name];
      if (label == null) continue;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Text(label, style: const TextStyle(color: mute)),
          const Spacer(),
          Text('${s['displayValue'] ?? s['value'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800)),
        ]),
      ));
    }
    final pos = '${p['position']?['displayName'] ?? p['position']?['abbreviation'] ?? ''}';
    final posAr = posNames['${p['position']?['abbreviation'] ?? ''}'.isEmpty ? '' : '${p['position']?['abbreviation']}'[0]] ?? pos;
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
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
                decoration: const BoxDecoration(color: red, shape: BoxShape.circle),
                child: Text('${p['jersey'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${p['athlete']?['displayName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  Text(posAr, style: const TextStyle(color: mute)),
                ]),
              ),
              if (estRating(p) != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: ratingColor(estRating(p)!), borderRadius: BorderRadius.circular(10)),
                  child: Text(estRating(p)!.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                ),
            ]),
            const SizedBox(height: 10),
            const Divider(color: line),
            if (rows.isEmpty) emptyMsg('ماكو إحصائيات لهذا اللاعب بهذي المباراة.') else ...rows,
          ]),
        ),
      ),
    );
  }

  // ----- الإحصائيات -----
  Widget stats() {
    final teams = (summary?['boxscore']?['teams'] as List?) ?? [];
    if (teams.length < 2) return ListView(children: [emptyMsg('الإحصائيات غير متوفرة لهذي المباراة.')]);
    final h = teams.firstWhere((t) => t['homeAway'] == 'home' || '${t['team']?['id']}' == homeId, orElse: () => teams.first);
    final a = teams.firstWhere((t) => !identical(t, h), orElse: () => teams.last);
    final aMap = <String, String>{};
    for (final s in (a['statistics'] as List? ?? [])) {
      aMap['${s['name']}'] = '${s['displayValue'] ?? ''}';
    }
    final rows = <Widget>[];
    for (final s in (h['statistics'] as List? ?? [])) {
      final name = '${s['name']}';
      if (!aMap.containsKey(name)) continue;
      final label = statNames[name] ?? '${s['label'] ?? name}';
      rows.add(statRow(label, '${s['displayValue'] ?? ''}', aMap[name]!));
    }
    if (rows.isEmpty) return ListView(children: [emptyMsg('الإحصائيات غير متوفرة لهذي المباراة.')]);
    return ListView(padding: const EdgeInsets.all(14), children: [
      Row(children: [logo('${m.home['team']['logo'] ?? ''}', 24), const Spacer(), logo('${m.away['team']['logo'] ?? ''}', 24)]),
      const SizedBox(height: 8),
      ...rows,
    ]);
  }

  Widget statRow(String label, String hv, String av) {
    final h = double.tryParse(hv.replaceAll('%', '')) ?? 0;
    final a = double.tryParse(av.replaceAll('%', '')) ?? 0;
    final total = h + a;
    final hf = total == 0 ? .5 : h / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Row(children: [
          Text(hv, style: TextStyle(fontWeight: FontWeight.w800, color: h > a ? green : white)),
          Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: mute, fontSize: 13))),
          Text(av, style: TextStyle(fontWeight: FontWeight.w800, color: a > h ? red : white)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Row(children: [
              Expanded(flex: (hf * 1000).round().clamp(1, 999).toInt(), child: Container(color: green)),
              const SizedBox(width: 3),
              Expanded(flex: ((1 - hf) * 1000).round().clamp(1, 999).toInt(), child: Container(color: red)),
            ]),
          ),
        ),
      ]),
    );
  }

  // ----- التعليق -----
  Widget commentary() {
    final cs = ((summary?['commentary'] as List?) ?? []).toList();
    if (cs.isEmpty) return ListView(children: [emptyMsg('التعليق غير متوفر لهذي المباراة.')]);
    final items = cs.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: items.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('التعليق من المصدر باللغة الإنجليزية · الأحدث فوق', style: TextStyle(color: mute, fontSize: 12)),
          );
        }
        final c = items[i - 1];
        final type = '${c['play']?['type']?['type'] ?? ''}';
        final isGoal = type.contains('goal') || c['play']?['scoringPlay'] == true;
        final icon = isGoal
            ? '⚽'
            : type.contains('yellow')
                ? '🟨'
                : type.contains('red')
                    ? '🟥'
                    : type.contains('substitution')
                        ? '🔄'
                        : '';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isGoal ? green.withValues(alpha: .18) : panel,
            borderRadius: BorderRadius.circular(10),
            border: Border(right: BorderSide(color: isGoal ? green : line, width: 3)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 44,
              child: Text('${c['time']?['displayValue'] ?? ''}', style: const TextStyle(color: green, fontWeight: FontWeight.w800)),
            ),
            if (icon.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 6), child: Text(icon)),
            Expanded(
              child: Text('${c['text'] ?? ''}', textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: const TextStyle(fontSize: 13, height: 1.4)),
            ),
          ]),
        );
      },
    );
  }

  // ----- الترتيب داخل المباراة -----
  Widget table() {
    final groups = (summary?['standings']?['groups'] as List?) ?? [];
    final ids = {homeId, '${m.away['team']['id']}'};
    final out = <Widget>[];
    for (final g in groups) {
      final ents = ((g['standings']?['entries'] as List?) ?? []).toList();
      if (ents.isEmpty) continue;
      String st(dynamic en, String k) {
        for (final s in (en['stats'] as List? ?? [])) {
          if (s['name'] == k) return '${s['displayValue'] ?? ''}';
        }
        return '';
      }

      ents.sort((a, b) => (int.tryParse(st(a, 'rank')) ?? 0).compareTo(int.tryParse(st(b, 'rank')) ?? 0));
      const h = TextStyle(color: mute, fontSize: 12);
      Widget cell(String t, {TextStyle? s, double w = 30}) => SizedBox(width: w, child: Text(t, textAlign: TextAlign.center, style: s ?? const TextStyle(fontSize: 13)));
      out.add(card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            if ('${g['header'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.all(6), child: Text('${g['header']}', style: const TextStyle(fontWeight: FontWeight.w800))),
            Row(children: [
              cell('#', s: h, w: 26),
              const Expanded(child: Text('الفريق', style: h)),
              cell('لعب', s: h),
              cell('+/-', s: h, w: 36),
              cell('نقاط', s: h, w: 36),
            ]),
            const Divider(color: line),
            for (var i = 0; i < ents.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                decoration: BoxDecoration(
                  color: ids.contains('${ents[i]['team'] is Map ? ents[i]['team']['id'] : ents[i]['id']}') ? green.withValues(alpha: .2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(children: [
                  cell(st(ents[i], 'rank').isEmpty ? '${i + 1}' : st(ents[i], 'rank'), w: 26),
                  Expanded(
                    child: Row(children: [
                      logo(((ents[i]['logo'] as List?)?.isNotEmpty ?? false) ? '${ents[i]['logo'][0]['href']}' : null, 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text('${ents[i]['team'] is Map ? (ents[i]['team']['shortDisplayName'] ?? ents[i]['team']['displayName'] ?? '') : ents[i]['team'] ?? ''}',
                            overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                      ),
                    ]),
                  ),
                  cell(st(ents[i], 'gamesPlayed')),
                  SizedBox(width: 36, child: Text(st(ents[i], 'pointDifferential'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13))),
                  cell(st(ents[i], 'points'), w: 36, s: const TextStyle(color: green, fontWeight: FontWeight.w800)),
                ]),
              ),
          ]),
        ),
      ));
    }
    if (out.isEmpty) {
      return ListView(children: [
        emptyMsg('الترتيب غير متوفر هنا.'),
        Center(
          child: OutlinedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StandingsPage(id: m.leagueId, name: m.leagueName))),
            child: const Text('افتح ترتيب البطولة'),
          ),
        ),
      ]);
    }
    return ListView(padding: const EdgeInsets.all(10), children: out);
  }

  // ----- الفورمة والمواجهات -----
  Widget form() {
    final last = (summary?['lastFiveGames'] as List?) ?? [];
    final h2h = (summary?['headToHeadGames'] as List?) ?? [];
    final widgets = <Widget>[];
    final sorted = last.toList()..sort((x, y) => ('${x['team']?['id']}' == homeId ? 0 : 1) - ('${y['team']?['id']}' == homeId ? 0 : 1));
    for (final t in sorted) {
      final evs = (t['events'] as List?) ?? [];
      if (evs.isEmpty) continue;
      widgets.add(card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              logo('${t['team']?['logo'] ?? ''}', 22),
              const SizedBox(width: 8),
              Expanded(child: Text('آخر مباريات ${t['team']?['displayName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800))),
            ]),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: [for (final e in evs) resultChip('${e['gameResult'] ?? ''}')])),
          const SizedBox(height: 6),
          for (final e in evs) formRow(e),
          const SizedBox(height: 6),
        ]),
      ));
    }
    final h2hEvents = <dynamic>[];
    for (final g in h2h) {
      final evs = g is Map ? (g['events'] as List?) : null;
      if (evs != null) h2hEvents.addAll(evs);
    }
    if (h2hEvents.isNotEmpty) {
      widgets.add(card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Padding(padding: EdgeInsets.all(10), child: Text('المواجهات المباشرة', style: TextStyle(fontWeight: FontWeight.w800))),
          for (final e in h2hEvents.take(6)) formRow(e, h2h: true),
          const SizedBox(height: 6),
        ]),
      ));
    }
    if (widgets.isEmpty) return ListView(children: [emptyMsg('ماكو بيانات فورمة لهذي المباراة.')]);
    return ListView(padding: const EdgeInsets.all(10), children: widgets);
  }

  Widget resultChip(String r) {
    final c = r == 'W' ? green : r == 'L' ? red : mute;
    final t = r == 'W' ? 'ف' : r == 'L' ? 'خ' : r == 'D' ? 'ت' : '-';
    return Container(
      margin: const EdgeInsets.only(left: 6),
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }

  Widget formRow(dynamic e, {bool h2h = false}) {
    final d = DateTime.tryParse('${e['gameDate']}')?.toLocal();
    final opp = '${e['opponent']?['displayName'] ?? ''}';
    final at = '${e['atVs'] ?? ''}' == '@' || '${e['atVs'] ?? ''}' == 'at' ? 'ضد (خارج)' : 'ضد';
    final r = '${e['gameResult'] ?? ''}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: line))),
      child: Row(children: [
        SizedBox(width: 74, child: Text(d == null ? '' : dm(d), style: const TextStyle(color: mute, fontSize: 12))),
        logo('${e['opponentLogo'] ?? ''}', 18),
        const SizedBox(width: 6),
        Expanded(child: Text(h2h ? '${e['competitionName'] ?? e['leagueName'] ?? ''}' : '$at $opp', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
        Text('${e['score'] ?? ''}', textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w800, color: r == 'W' ? green : r == 'L' ? red : white)),
      ]),
    );
  }
}

// رسم خطوط الملعب
class PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final w = s.width, h = s.height;
    canvas.drawRect(Rect.fromLTWH(6, 6, w - 12, h - 12), p);
    canvas.drawLine(Offset(6, h / 2), Offset(w - 6, h / 2), p);
    canvas.drawCircle(Offset(w / 2, h / 2), w * .13, p);
    final bw = w * .56, bh = h * .13;
    canvas.drawRect(Rect.fromLTWH((w - bw) / 2, 6, bw, bh), p);
    canvas.drawRect(Rect.fromLTWH((w - bw) / 2, h - 6 - bh, bw, bh), p);
    final sw = w * .26, sh = h * .05;
    canvas.drawRect(Rect.fromLTWH((w - sw) / 2, 6, sw, sh), p);
    canvas.drawRect(Rect.fromLTWH((w - sw) / 2, h - 6 - sh, sw, sh), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PitchPainterH extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final w = s.width, h = s.height;
    canvas.drawRect(Rect.fromLTWH(6, 6, w - 12, h - 12), p);
    canvas.drawLine(Offset(w / 2, 6), Offset(w / 2, h - 6), p);
    canvas.drawCircle(Offset(w / 2, h / 2), h * .16, p);
    final bw = w * .14, bh = h * .56;
    canvas.drawRect(Rect.fromLTWH(6, (h - bh) / 2, bw, bh), p);
    canvas.drawRect(Rect.fromLTWH(w - 6 - bw, (h - bh) / 2, bw, bh), p);
    final sw = w * .06, sh = h * .26;
    canvas.drawRect(Rect.fromLTWH(6, (h - sh) / 2, sw, sh), p);
    canvas.drawRect(Rect.fromLTWH(w - 6 - sw, (h - sh) / 2, sw, sh), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===== شاشة الترتيب =====
class StandingsPage extends StatelessWidget {
  final String id, name;
  const StandingsPage({super.key, required this.id, required this.name});

  Future<List<dynamic>> fetch() async {
    final r = await http
        .get(Uri.parse('https://site.api.espn.com/apis/v2/sports/soccer/$id/standings'))
        .timeout(const Duration(seconds: 15));
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    final ch = j['children'] as List?;
    return (ch != null && ch.isNotEmpty) ? ch : [j];
  }

  String stat(dynamic en, String k) {
    for (final s in (en['stats'] as List? ?? [])) {
      if (s['name'] == k) return '${s['displayValue'] ?? ''}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('ترتيب $name'), bottom: const FlagBar()),
        body: FutureBuilder<List<dynamic>>(
          future: fetch(),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: green));
            }
            if (snap.hasError || snap.data == null) {
              return const Center(child: Text('ما كدرت أجيب الترتيب.', style: TextStyle(color: mute)));
            }
            final groups = snap.data!;
            return ListView(padding: const EdgeInsets.all(10), children: [
              for (final g in groups) ...table(g, groups.length > 1),
            ]);
          },
        ),
      );

  List<Widget> table(dynamic g, bool showName) {
    final ents = ((g['standings']?['entries'] as List?) ?? []).toList();
    ents.sort((a, b) => (int.tryParse(stat(a, 'rank')) ?? 0).compareTo(int.tryParse(stat(b, 'rank')) ?? 0));
    if (ents.isEmpty) return [emptyMsg('الترتيب غير متوفر لهذي البطولة.')];
    const h = TextStyle(color: mute, fontSize: 12);
    Widget cell(String t, {TextStyle? s, double w = 30}) =>
        SizedBox(width: w, child: Text(t, textAlign: TextAlign.center, style: s ?? const TextStyle(fontSize: 13)));
    return [
      if (showName)
        Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text('${g['name']}', style: const TextStyle(fontWeight: FontWeight.w800))),
      Row(children: [
        cell('#', s: h, w: 26),
        const Expanded(child: Text('الفريق', style: h)),
        cell('لعب', s: h), cell('ف', s: h), cell('ت', s: h), cell('خ', s: h), cell('+/-', s: h, w: 36), cell('نقاط', s: h, w: 36),
      ]),
      const Divider(color: line),
      for (var i = 0; i < ents.length; i++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
          child: Row(children: [
            cell(stat(ents[i], 'rank').isEmpty ? '${i + 1}' : stat(ents[i], 'rank'), w: 26),
            Expanded(
              child: Row(children: [
                logo(((ents[i]['team']['logos'] as List?)?.isNotEmpty ?? false) ? '${ents[i]['team']['logos'][0]['href']}' : null, 18),
                const SizedBox(width: 6),
                Flexible(child: Text(teamName(ents[i]), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              ]),
            ),
            cell(stat(ents[i], 'gamesPlayed')),
            cell(stat(ents[i], 'wins')),
            cell(stat(ents[i], 'ties')),
            cell(stat(ents[i], 'losses')),
            SizedBox(
                width: 36,
                child: Text(stat(ents[i], 'pointDifferential'),
                    textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13))),
            cell(stat(ents[i], 'points'), w: 36, s: const TextStyle(color: green, fontWeight: FontWeight.w800)),
          ]),
        ),
    ];
  }
}
