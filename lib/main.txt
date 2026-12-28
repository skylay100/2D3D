import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String _appVersion = '1.2.0+3';

const String _url2DLive = 'https://api.thaistock2d.com/live';
const String _url2DHistory = 'https://api.thaistock2d.com/2d_result';
const String _url3DGlo = 'https://www.glo.or.th/api/lottery/getLatestLottery';
const String _url3DLotteryT = 'https://lotteryt.com/api/results/';

const String _cacheKey2DLive = 'cache_2d_live_v12';
const String _cacheKey2DHistory = 'cache_2d_history_v12';
const String _cacheKey3DData = 'cache_3d_data_v12';

const String _prefKeyDark = 'isDark';
const String _prefKeyMyanmar = 'isMyanmar';
const String _prefKeyRefreshSec = 'refreshSeconds';

// Modern fintech/ticker palette
class AppPalette {
  static const Color darkBg = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF111C31);
  static const Color darkSurfaceHigh = Color(0xFF1A2844);
  static const Color darkBorder = Color(0xFF233452);

  static const Color lightBg = Color(0xFFF4F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFEBF2F9);
  static const Color lightBorder = Color(0xFFDCE5F0);

  static const Color primaryTeal = Color(0xFF0E7490);
  static const Color brightCyan = Color(0xFF06B6D4);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDark = Color(0xFFD97706);
  static const Color rose = Color(0xFFEF4444);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool(_prefKeyDark) ?? true;
  final isMyanmar = prefs.getBool(_prefKeyMyanmar) ?? true;
  final refreshSeconds = prefs.getInt(_prefKeyRefreshSec) ?? 5;
  runApp(
    TwoDLiveApp(
      initialDark: isDark,
      initialMyanmar: isMyanmar,
      initialRefreshSeconds: refreshSeconds,
    ),
  );
}

class TwoDLiveApp extends StatefulWidget {
  const TwoDLiveApp({
    super.key,
    required this.initialDark,
    required this.initialMyanmar,
    required this.initialRefreshSeconds,
  });

  final bool initialDark;
  final bool initialMyanmar;
  final int initialRefreshSeconds;

  @override
  State<TwoDLiveApp> createState() => _TwoDLiveAppState();
}

class _TwoDLiveAppState extends State<TwoDLiveApp> {
  late bool _isDark = widget.initialDark;
  late bool _isMyanmar = widget.initialMyanmar;
  late int _refreshSeconds = widget.initialRefreshSeconds;

  Future<void> _toggleDark(bool value) async {
    setState(() => _isDark = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKeyDark, value);
  }

  Future<void> _toggleLanguage(bool isMyanmar) async {
    setState(() => _isMyanmar = isMyanmar);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKeyMyanmar, isMyanmar);
  }

  Future<void> _setRefreshSeconds(int seconds) async {
    setState(() => _refreshSeconds = seconds);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefKeyRefreshSec, seconds);
  }

  ThemeData _buildLightTheme() {
    final base = ColorScheme.fromSeed(
      seedColor: AppPalette.primaryTeal,
      brightness: Brightness.light,
      surface: AppPalette.lightSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: base,
      scaffoldBackgroundColor: AppPalette.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.lightBg,
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.lightBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.lightSurface,
        indicatorColor: AppPalette.primaryTeal.withValues(alpha: 0.14),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppPalette.primaryTeal : const Color(0xFF64748B),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppPalette.primaryTeal : const Color(0xFF64748B),
            size: 23,
          );
        }),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final base = ColorScheme.fromSeed(
      seedColor: AppPalette.brightCyan,
      brightness: Brightness.dark,
      surface: AppPalette.darkSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: AppPalette.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.darkBg,
        foregroundColor: Color(0xFFF1F5F9),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.darkSurface,
        indicatorColor: AppPalette.brightCyan.withValues(alpha: 0.18),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppPalette.brightCyan : const Color(0xFF94A3B8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppPalette.brightCyan : const Color(0xFF94A3B8),
            size: 23,
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2D/3D Live',
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      home: HomeShell(
        isDark: _isDark,
        isMyanmar: _isMyanmar,
        refreshSeconds: _refreshSeconds,
        onToggleDark: _toggleDark,
        onToggleLanguage: _toggleLanguage,
        onChangeRefreshSeconds: _setRefreshSeconds,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDark,
    required this.isMyanmar,
    required this.refreshSeconds,
    required this.onToggleDark,
    required this.onToggleLanguage,
    required this.onChangeRefreshSeconds,
  });

  final bool isDark;
  final bool isMyanmar;
  final int refreshSeconds;
  final ValueChanged<bool> onToggleDark;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<int> onChangeRefreshSeconds;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages = [
      Live2DPage(
        isMyanmar: widget.isMyanmar,
        refreshSeconds: widget.refreshSeconds,
      ),
      ThreeDPage(isMyanmar: widget.isMyanmar),
      HistoryPage(isMyanmar: widget.isMyanmar),
      SettingsPage(
        isDark: widget.isDark,
        isMyanmar: widget.isMyanmar,
        refreshSeconds: widget.refreshSeconds,
        onToggleDark: widget.onToggleDark,
        onToggleLanguage: widget.onToggleLanguage,
        onChangeRefreshSeconds: widget.onChangeRefreshSeconds,
      ),
    ];

    final title = switch (_index) {
      0 => t('2D တိုက်ရိုက်', '2D Live'),
      1 => t('3D / ထိုင်းထီ', '3D / Thai Lottery'),
      2 => t('၂D မှတ်တမ်း', '2D History'),
      _ => t('ပြင်ဆင်ခန်း', 'Settings'),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppPalette.brightCyan, AppPalette.emerald],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppPalette.darkSurfaceHigh : AppPalette.lightSurfaceHigh,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: isDark ? AppPalette.darkBorder : AppPalette.lightBorder,
                  ),
                ),
                child: Text(
                  'v$_appVersion',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppPalette.darkSurface : AppPalette.lightSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? AppPalette.darkBorder : AppPalette.lightBorder,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: NavigationBar(
                height: 66,
                backgroundColor: Colors.transparent,
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.bolt_outlined),
                    selectedIcon: const Icon(Icons.bolt_rounded),
                    label: t('ပင်မ', 'Live'),
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.looks_3_outlined),
                    selectedIcon: Icon(Icons.looks_3_rounded),
                    label: '3D',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month_rounded),
                    label: t('မှတ်တမ်း', 'History'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings_rounded),
                    label: t('ပြင်ဆင်', 'Settings'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Pulsing live indicator dot
class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key, required this.color, this.size = 9});

  final Color color;
  final double size;

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2.1,
      height: widget.size * 2.1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Container(
                width: widget.size * (1.0 + t * 1.1),
                height: widget.size * (1.0 + t * 1.1),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: (1.0 - t) * 0.55),
                ),
              );
            },
          ),
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 1. LIVE 2D PAGE
// ============================================================================
class Live2DPage extends StatefulWidget {
  const Live2DPage({
    super.key,
    required this.isMyanmar,
    required this.refreshSeconds,
  });

  final bool isMyanmar;
  final int refreshSeconds;

  @override
  State<Live2DPage> createState() => _Live2DPageState();
}

class _Live2DPageState extends State<Live2DPage> {
  Timer? _tickTimer;
  int _countdown = 5;
  bool _loading = true;
  bool _fromCache = false;
  String? _error;
  Map<String, dynamic> _live = {};
  List<dynamic> _results = [];
  Map<String, dynamic> _holiday = {};
  String _serverTime = '';

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _countdown = widget.refreshSeconds;
    _loadCache().then((_) => _fetchLive());
    _startTicker();
  }

  @override
  void didUpdateWidget(covariant Live2DPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeconds != widget.refreshSeconds) {
      _countdown = widget.refreshSeconds;
      _startTicker();
    }
  }

  void _startTicker() {
    _tickTimer?.cancel();
    if (widget.refreshSeconds <= 0) return;
    _countdown = widget.refreshSeconds;
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_countdown <= 1) {
        _countdown = widget.refreshSeconds;
        _fetchLive();
      } else {
        setState(() => _countdown -= 1);
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey2DLive);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _live = (data['live'] as Map<String, dynamic>?) ?? {};
        _results = (data['result'] as List<dynamic>?) ?? [];
        _holiday = (data['holiday'] as Map<String, dynamic>?) ?? {};
        _serverTime = data['server_time']?.toString() ?? '';
        _loading = false;
        _fromCache = true;
      });
    } catch (_) {}
  }

  Future<void> _fetchLive() async {
    try {
      final res = await http
          .get(Uri.parse(_url2DLive))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_cacheKey2DLive, res.body);
        if (!mounted) return;
        setState(() {
          _live = (data['live'] as Map<String, dynamic>?) ?? {};
          _results = (data['result'] as List<dynamic>?) ?? [];
          _holiday = (data['holiday'] as Map<String, dynamic>?) ?? {};
          _serverTime = data['server_time']?.toString() ?? '';
          _loading = false;
          _fromCache = false;
          _error = null;
          if (widget.refreshSeconds > 0) {
            _countdown = widget.refreshSeconds;
          }
        });
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t(
          'တိုက်ရိုက်ဒေတာ ရယူမရပါ — ကက်ရှ်ဒေတာဖြင့် ပြသထားသည်',
          'Unable to reach server — showing cached data if available',
        );
      });
    }
  }

  Map<String, dynamic>? _findSlot(String prefix) {
    for (final item in _results) {
      if (item is Map<String, dynamic>) {
        final open = item['open_time']?.toString() ?? '';
        if (open.startsWith(prefix)) return item;
      }
    }
    return null;
  }

  String _extractResultDate() {
    for (final item in _results) {
      if (item is Map<String, dynamic>) {
        final d = item['stock_date']?.toString();
        if (d != null && d.isNotEmpty) return d;
      }
    }
    return _live['date']?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final twod = _live['twod']?.toString() ?? '--';
    final setVal = _live['set']?.toString() ?? '--';
    final valueVal = _live['value']?.toString() ?? '--';
    final updated = _live['time']?.toString() ?? (_serverTime.isNotEmpty ? _serverTime : '--');
    final resultDate = _extractResultDate();

    final holidayStatus = _holiday['status']?.toString() ?? '';
    final holidayName = _holiday['name']?.toString() ?? '';
    final isHoliday = holidayName.isNotEmpty &&
        holidayName.toUpperCase() != 'NULL' &&
        holidayStatus == '1';

    final isClosed = twod == '--' || twod.isEmpty || isHoliday;

    final s1100 = _findSlot('11:00');
    final s1201 = _findSlot('12:01');
    final s1500 = _findSlot('15:00');
    final s1630 = _findSlot('16:30');

    return RefreshIndicator(
      onRefresh: _fetchLive,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (isHoliday) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppPalette.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppPalette.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_busy_rounded, color: AppPalette.amberDark, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${t('စျေးပိတ်ရက်', 'Market Holiday')}: $holidayName',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Hero live ticker card
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? const [Color(0xFF0C4A6E), Color(0xFF065F46)]
                    : const [Color(0xFF0E7490), Color(0xFF059669)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E7490).withValues(alpha: isDark ? 0.35 : 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.26),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isClosed && !_fromCache)
                            const PulsingDot(color: Color(0xFF34D399), size: 7)
                          else
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _fromCache
                                    ? AppPalette.amber
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                          const SizedBox(width: 6),
                          Text(
                            _fromCache
                                ? t('ကက်ရှ်', 'CACHED')
                                : (isClosed
                                    ? t('စျေးပိတ်ထားသည်', 'MARKET CLOSED')
                                    : t('တိုက်ရိုက် 2D', 'LIVE 2D')),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.timer_outlined, color: Colors.white, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            widget.refreshSeconds > 0
                                ? '${_countdown}s'
                                : t('လက်ဖြင့်', 'Manual'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _loading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : Text(
                        twod,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          height: 0.95,
                          letterSpacing: 2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                const SizedBox(height: 10),
                Text(
                  '${t('နောက်ဆုံးအချိန်', 'Updated')}: $updated',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _MiniStat(label: 'SET', value: setVal)),
                    const SizedBox(width: 10),
                    Expanded(child: _MiniStat(label: 'VALUE', value: valueVal)),
                  ],
                ),
              ],
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.rose.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppPalette.rose.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off_rounded, color: AppPalette.rose, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                t('ယနေ့ထွက်ဂဏန်းများ', 'Official Results'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              if (resultDate.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? AppPalette.darkSurfaceHigh : AppPalette.lightSurfaceHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    resultDate,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppPalette.brightCyan : AppPalette.primaryTeal,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Prominent Morning (12:01 PM) & Evening (4:30 PM)
          Row(
            children: [
              Expanded(
                child: _MainSessionCard(
                  sessionLabel: t('မနက်ပိုင်း', 'Morning'),
                  timeLabel: '12:01 PM',
                  twod: s1201?['twod']?.toString() ?? '--',
                  setVal: s1201?['set']?.toString() ?? '--',
                  val: s1201?['value']?.toString() ?? '--',
                  accent: AppPalette.brightCyan,
                  icon: Icons.wb_sunny_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MainSessionCard(
                  sessionLabel: t('ညနေပိုင်း', 'Evening'),
                  timeLabel: '4:30 PM',
                  twod: s1630?['twod']?.toString() ?? '--',
                  setVal: s1630?['set']?.toString() ?? '--',
                  val: s1630?['value']?.toString() ?? '--',
                  accent: AppPalette.emerald,
                  icon: Icons.nights_stay_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Secondary slots: 11:00 AM & 3:00 PM
          Row(
            children: [
              Expanded(
                child: _SecondarySessionCard(
                  label: t('မနက်', 'Modern'),
                  timeLabel: '11:00 AM',
                  twod: s1100?['twod']?.toString() ?? '--',
                  setVal: s1100?['set']?.toString() ?? '--',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SecondarySessionCard(
                  label: t('အင်တာနက်', 'Internet'),
                  timeLabel: '3:00 PM',
                  twod: s1500?['twod']?.toString() ?? '--',
                  setVal: s1500?['set']?.toString() ?? '--',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MainSessionCard extends StatelessWidget {
  const _MainSessionCard({
    required this.sessionLabel,
    required this.timeLabel,
    required this.twod,
    required this.setVal,
    required this.val,
    required this.accent,
    required this.icon,
  });

  final String sessionLabel;
  final String timeLabel;
  final String twod;
  final String setVal;
  final String val;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    sessionLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: subColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              timeLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: subColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              twod,
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: twod == '--' ? subColor : accent,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'SET $setVal',
              style: TextStyle(
                fontSize: 11,
                color: subColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'VAL $val',
              style: TextStyle(
                fontSize: 11,
                color: subColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondarySessionCard extends StatelessWidget {
  const _SecondarySessionCard({
    required this.label,
    required this.timeLabel,
    required this.twod,
    required this.setVal,
  });

  final String label;
  final String timeLabel;
  final String twod;
  final String setVal;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    timeLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: subColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SET $setVal',
                    style: TextStyle(
                      fontSize: 10,
                      color: subColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppPalette.darkSurfaceHigh : AppPalette.lightSurfaceHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                twod,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. 3D / THAI LOTTERY PAGE (GLO Primary + LotteryT Fallback/History + Cache)
// ============================================================================
class _LottoDraw {
  _LottoDraw({
    required this.date,
    required this.first,
    required this.near,
    required this.front3,
    required this.back3,
    required this.back2,
    this.second = const [],
    this.third = const [],
    this.fourth = const [],
    this.fifth = const [],
  });

  final String date;
  final String first;
  final List<String> near;
  final List<String> front3;
  final List<String> back3;
  final String back2;
  final List<String> second;
  final List<String> third;
  final List<String> fourth;
  final List<String> fifth;

  String get threeD =>
      first.length >= 3 ? first.substring(first.length - 3) : '---';

  Map<String, dynamic> toJson() => {
        'date': date,
        'first': first,
        'near': near,
        'front3': front3,
        'back3': back3,
        'back2': back2,
        'second': second,
        'third': third,
        'fourth': fourth,
        'fifth': fifth,
      };

  static _LottoDraw fromJson(Map<String, dynamic> j) {
    List<String> strList(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    return _LottoDraw(
      date: j['date']?.toString() ?? '',
      first: j['first']?.toString() ?? '------',
      near: strList(j['near']),
      front3: strList(j['front3']),
      back3: strList(j['back3']),
      back2: j['back2']?.toString() ?? '--',
      second: strList(j['second']),
      third: strList(j['third']),
      fourth: strList(j['fourth']),
      fifth: strList(j['fifth']),
    );
  }
}

class ThreeDPage extends StatefulWidget {
  const ThreeDPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  State<ThreeDPage> createState() => _ThreeDPageState();
}

class _ThreeDPageState extends State<ThreeDPage> {
  final TextEditingController _checkCtrl = TextEditingController();
  bool _loading = true;
  String? _error;
  String _sourceLabel = '';
  bool _fromCache = false;
  _LottoDraw? _latest;
  List<_LottoDraw> _recent = [];
  String _checkQuery = '';

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _loadCache().then((_) => _fetchLotto());
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey3DData);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final latestMap = data['latest'] as Map<String, dynamic>?;
      final recentList = (data['recent'] as List<dynamic>?) ?? [];
      if (latestMap == null) return;
      if (!mounted) return;
      setState(() {
        _latest = _LottoDraw.fromJson(latestMap);
        _recent = recentList
            .whereType<Map<String, dynamic>>()
            .map(_LottoDraw.fromJson)
            .toList();
        _sourceLabel = data['source']?.toString() ?? 'Cached';
        _fromCache = true;
        _loading = false;
      });
    } catch (_) {}
  }

  Future<void> _saveCache(_LottoDraw latest, List<_LottoDraw> recent, String source) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey3DData,
      jsonEncode({
        'latest': latest.toJson(),
        'recent': recent.map((e) => e.toJson()).toList(),
        'source': source,
      }),
    );
  }

  _LottoDraw? _parseGlo(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final resp = decoded['response'] as Map<String, dynamic>?;
    final data = resp?['data'] as Map<String, dynamic>?;
    if (data == null) return null;

    List<String> numsOf(String key) {
      final section = data[key] as Map<String, dynamic>?;
      final list = section?['number'] as List<dynamic>?;
      if (list == null) return [];
      return list
          .whereType<Map<String, dynamic>>()
          .map((e) => e['value']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final firstList = numsOf('first');
    if (firstList.isEmpty) return null;
    final last2List = numsOf('last2');

    return _LottoDraw(
      date: resp?['date']?.toString() ?? '',
      first: firstList.first,
      near: numsOf('near1'),
      front3: numsOf('last3f'),
      back3: numsOf('last3b'),
      back2: last2List.isNotEmpty ? last2List.first : '--',
      second: numsOf('second'),
      third: numsOf('third'),
      fourth: numsOf('fourth'),
      fifth: numsOf('fifth'),
    );
  }

  ({ _LottoDraw latest, List<_LottoDraw> recent })? _parseLotteryT(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final latestMap = decoded['latest'] as Map<String, dynamic>?;
    if (latestMap == null) return null;
    final latest = _LottoDraw.fromJson(latestMap);
    final recentRaw = (decoded['recent'] as List<dynamic>?) ?? [];
    final recent = recentRaw
        .whereType<Map<String, dynamic>>()
        .map(_LottoDraw.fromJson)
        .toList();
    return (latest: latest, recent: recent);
  }

  Future<void> _fetchLotto() async {
    setState(() {
      if (_latest == null) _loading = true;
      _error = null;
    });

    _LottoDraw? gloDraw;
    ({ _LottoDraw latest, List<_LottoDraw> recent })? ltData;

    // 1. Primary: Official GLO API (POST)
    try {
      final res = await http
          .post(
            Uri.parse(_url3DGlo),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: '{}',
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        gloDraw = _parseGlo(res.body);
      }
    } catch (_) {}

    // 2. Fallback + 24-draw history: LotteryT API (GET)
    try {
      final res = await http
          .get(Uri.parse(_url3DLotteryT), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        ltData = _parseLotteryT(res.body);
      }
    } catch (_) {}

    if (gloDraw != null) {
      final recent = ltData?.recent ?? _recent;
      await _saveCache(gloDraw, recent, 'GLO Official');
      if (!mounted) return;
      setState(() {
        _latest = gloDraw;
        _recent = recent;
        _sourceLabel = 'GLO Official';
        _fromCache = false;
        _loading = false;
        _error = null;
      });
      return;
    }

    if (ltData != null) {
      await _saveCache(ltData.latest, ltData.recent, 'LotteryT');
      if (!mounted) return;
      setState(() {
        _latest = ltData!.latest;
        _recent = ltData.recent;
        _sourceLabel = 'LotteryT';
        _fromCache = false;
        _loading = false;
        _error = null;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (_latest == null) {
        _error = t('ထိုင်းထီဒေတာ ရယူမရသေးပါ', 'Unable to load Thai Lottery data');
      } else {
        _fromCache = true;
        _error = t(
          'ဆာဗာများနှင့် ချိတ်ဆက်မရပါ — ကက်ရှ်ဒေတာ ပြသထားသည်',
          'Servers unreachable — showing cached draw',
        );
      }
    });
  }

  List<String> _checkNumberMatches(String q, _LottoDraw draw) {
    final hits = <String>[];
    if (q.isEmpty) return hits;

    if (q.length == 6) {
      if (draw.first == q) hits.add(t('ပထမဆု (6,000,000 ဘတ်)', '1st Prize (6,000,000 THB)'));
      if (draw.near.contains(q)) hits.add(t('ပထမဆုနီးစပ် (100,000 ဘတ်)', 'Near 1st Prize (100,000 THB)'));
      if (draw.second.contains(q)) hits.add(t('ဒုတိယဆု (200,000 ဘတ်)', '2nd Prize (200,000 THB)'));
      if (draw.third.contains(q)) hits.add(t('တတိယဆု (80,000 ဘတ်)', '3rd Prize (80,000 THB)'));
      if (draw.fourth.contains(q)) hits.add(t('စတုတ္ထဆု (40,000 ဘတ်)', '4th Prize (40,000 THB)'));
      if (draw.fifth.contains(q)) hits.add(t('ပဉ္စမဆု (20,000 ဘတ်)', '5th Prize (20,000 THB)'));
      if (draw.front3.contains(q.substring(0, 3))) {
        hits.add(t('ရှေ့ ၃ လုံး (${q.substring(0, 3)})', 'Front 3 (${q.substring(0, 3)})'));
      }
      if (draw.back3.contains(q.substring(3, 6))) {
        hits.add(t('နောက် ၃ လုံး (${q.substring(3, 6)})', 'Back 3 (${q.substring(3, 6)})'));
      }
      if (draw.back2 == q.substring(4, 6)) {
        hits.add(t('နောက် ၂ လုံး (${q.substring(4, 6)})', 'Last 2 (${q.substring(4, 6)})'));
      }
    } else if (q.length == 3) {
      if (draw.threeD == q) hits.add(t('မြန်မာ 3D ပေါက်သည် ($q)', 'Myanmar 3D Match ($q)'));
      if (draw.front3.contains(q)) hits.add(t('ရှေ့ ၃ လုံး ပေါက်သည် ($q)', 'Front 3 Match ($q)'));
      if (draw.back3.contains(q)) hits.add(t('နောက် ၃ လုံး ပေါက်သည် ($q)', 'Back 3 Match ($q)'));
    } else if (q.length == 2) {
      if (draw.back2 == q) hits.add(t('နောက် ၂ လုံး ပေါက်သည် ($q)', 'Last 2 Match ($q)'));
      if (draw.first.endsWith(q)) hits.add(t('ပထမဆု နောက် ၂ လုံး ($q)', '1st Prize Last 2 ($q)'));
    }
    return hits;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final draw = _latest;
    final matches = draw != null && _checkQuery.length >= 2
        ? _checkNumberMatches(_checkQuery, draw)
        : const <String>[];

    return RefreshIndicator(
      onRefresh: _fetchLotto,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_loading && draw == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (draw == null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 40, color: AppPalette.rose),
                    const SizedBox(height: 12),
                    Text(
                      _error ?? t('ထိုင်းထီဒေတာ ရယူမရသေးပါ', 'Unable to load latest draw'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _fetchLotto,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(t('ပြန်စမ်းမည်', 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Hero 3D Board
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF312E81), Color(0xFF0E7490)]
                      : const [Color(0xFF1D4ED8), Color(0xFF0E7490)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1D4ED8).withValues(alpha: isDark ? 0.3 : 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.26),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          _fromCache
                              ? t('ကက်ရှ် • $_sourceLabel', 'CACHED • $_sourceLabel')
                              : _sourceLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (draw.date.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            draw.date,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t('နောက်ဆုံး 3D ပေါက်ဂဏန်း', 'MYANMAR 3D'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    draw.threeD,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      letterSpacing: 6,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t('ပထမဆု', '1st Prize'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          draw.first,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_error!, style: const TextStyle(fontSize: 12)),
              ),
            ],

            const SizedBox(height: 14),

            // Prize Grid
            Row(
              children: [
                Expanded(
                  child: _PrizeTile(
                    label: t('ရှေ့ ၃ လုံး', 'Front 3'),
                    value: draw.front3.isNotEmpty ? draw.front3.join(' • ') : '--',
                    accent: AppPalette.brightCyan,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PrizeTile(
                    label: t('နောက် ၃ လုံး', 'Back 3'),
                    value: draw.back3.isNotEmpty ? draw.back3.join(' • ') : '--',
                    accent: AppPalette.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PrizeTile(
                    label: t('နောက် ၂ လုံး', 'Last 2'),
                    value: draw.back2,
                    accent: AppPalette.emerald,
                    large: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PrizeTile(
                    label: t('ပထမဆုနီးစပ်', 'Near 1st'),
                    value: draw.near.isNotEmpty ? draw.near.join('\n') : '--',
                    accent: isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4F46E5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Number Checker
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.search_rounded, size: 19, color: AppPalette.brightCyan),
                        const SizedBox(width: 8),
                        Text(
                          t('ထီဂဏန်း စစ်ဆေးရန်', 'Number Checker'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _checkCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: (v) => setState(() => _checkQuery = v.trim()),
                      decoration: InputDecoration(
                        hintText: t(
                          'ဂဏန်း ၂၊ ၃ သို့မဟုတ် ၆ လုံး ရိုက်ထည့်ပါ',
                          'Enter 2, 3, or 6 digits',
                        ),
                        filled: true,
                        fillColor: isDark ? AppPalette.darkSurfaceHigh : AppPalette.lightSurfaceHigh,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        suffixIcon: _checkQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _checkCtrl.clear();
                                  setState(() => _checkQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    if (_checkQuery.length >= 2) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: matches.isNotEmpty
                              ? AppPalette.emerald.withValues(alpha: 0.14)
                              : (isDark
                                  ? AppPalette.darkSurfaceHigh
                                  : AppPalette.lightSurfaceHigh),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: matches.isNotEmpty
                                ? AppPalette.emerald.withValues(alpha: 0.45)
                                : Colors.transparent,
                          ),
                        ),
                        child: matches.isNotEmpty
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.celebration_rounded,
                                          color: AppPalette.emerald, size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        t('ဆုပေါက်ပါသည်!', 'Winner!'),
                                        style: const TextStyle(
                                          color: AppPalette.emerald,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  for (final m in matches)
                                    Text('• $m',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600, fontSize: 13)),
                                ],
                              )
                            : Text(
                                t(
                                  '$_checkQuery အတွက် နောက်ဆုံးထွက်ဂဏန်းတွင် မတွေ့ပါ',
                                  'No match for $_checkQuery in the latest draw.',
                                ),
                                style: TextStyle(color: subColor, fontSize: 13),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Recent Draws (from LotteryT)
            if (_recent.length > 1) ...[
              const SizedBox(height: 20),
              Text(
                t('ယခင်ထွက်ဂဏန်းများ (${_recent.length})', 'Recent Draws (${_recent.length})'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final r in _recent.take(15))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppPalette.brightCyan.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              r.threeD,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppPalette.brightCyan,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.date,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '1st: ${r.first}  •  2D: ${r.back2}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: subColor,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'F3: ${r.front3.join(',')}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: subColor,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                'B3: ${r.back3.join(',')}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: subColor,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PrizeTile extends StatelessWidget {
  const _PrizeTile({
    required this.label,
    required this.value,
    required this.accent,
    this.large = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: large ? 28 : 17,
                fontWeight: FontWeight.w900,
                color: accent,
                height: 1.15,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. HISTORY PAGE (Side-by-side 12:01 & 4:30 + Search + Hot 2D Digits + Cache)
// ============================================================================
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  bool _fromCache = false;
  String? _error;
  List<dynamic> _days = [];
  String _query = '';

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _loadCache().then((_) => _fetchHistory());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey2DHistory);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _days = data;
        _fromCache = true;
        _loading = false;
      });
    } catch (_) {}
  }

  Future<void> _fetchHistory() async {
    if (_days.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final res = await http
          .get(Uri.parse(_url2DHistory))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final data = jsonDecode(res.body) as List<dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey2DHistory, res.body);
      if (!mounted) return;
      setState(() {
        _days = data;
        _fromCache = false;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_days.isEmpty) {
          _error = t('မှတ်တမ်းဒေတာ ရယူမရပါ', 'Unable to load history');
        } else {
          _fromCache = true;
        }
      });
    }
  }

  List<MapEntry<String, int>> _computeHotDigits() {
    final counts = <String, int>{};
    for (final day in _days) {
      if (day is! Map<String, dynamic>) continue;
      final children = (day['child'] as List<dynamic>?) ?? [];
      for (final c in children) {
        if (c is! Map<String, dynamic>) continue;
        final twod = c['twod']?.toString() ?? '';
        if (twod.length == 2 && twod != '--') {
          counts[twod] = (counts[twod] ?? 0) + 1;
        }
      }
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final hot = _computeHotDigits();

    final filteredDays = _days.whereType<Map<String, dynamic>>().where((day) {
      if (_query.isEmpty) return true;
      final date = (day['date']?.toString() ?? '').toLowerCase();
      if (date.contains(_query.toLowerCase())) return true;
      final children = (day['child'] as List<dynamic>?) ?? [];
      for (final c in children) {
        if (c is Map<String, dynamic>) {
          final twod = c['twod']?.toString() ?? '';
          if (twod.contains(_query)) return true;
        }
      }
      return false;
    }).toList();

    return RefreshIndicator(
      onRefresh: _fetchHistory,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_loading && _days.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null && _days.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _fetchHistory,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(t('ပြန်စမ်းမည်', 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Search box
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                hintText: t('ရက်စွဲ သို့မဟုတ် 2D ဂဏန်း ရှာပါ', 'Filter by date or 2D number'),
                filled: true,
                fillColor: isDark ? AppPalette.darkSurface : AppPalette.lightSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? AppPalette.darkBorder : AppPalette.lightBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? AppPalette.darkBorder : AppPalette.lightBorder,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),

            if (hot.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: AppPalette.amber, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            t(
                              'အထွက်များဆုံး 2D (${_days.length} ရက်)',
                              'Hot 2D Digits (${_days.length} days)',
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                          const Spacer(),
                          if (_fromCache)
                            Text(
                              t('ကက်ရှ်', 'Cached'),
                              style: TextStyle(fontSize: 11, color: subColor),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final e in hot)
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                _searchCtrl.text = e.key;
                                setState(() => _query = e.key);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppPalette.amber.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppPalette.amber.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      e.key,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '×${e.value}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? const Color(0xFFFCD34D)
                                            : AppPalette.amberDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),
            if (filteredDays.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    t('ရှာဖွေမှုနှင့် ကိုက်ညီသော မှတ်တမ်းမရှိပါ', 'No matching results found'),
                    style: TextStyle(color: subColor),
                  ),
                ),
              ),

            for (final day in filteredDays)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryDayCard(day: day, isMyanmar: widget.isMyanmar),
              ),
          ],
        ],
      ),
    );
  }
}

class _HistoryDayCard extends StatelessWidget {
  const _HistoryDayCard({required this.day, required this.isMyanmar});

  final Map<String, dynamic> day;
  final bool isMyanmar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final children = (day['child'] as List<dynamic>?) ?? [];

    String? findTwod(String prefix) {
      for (final c in children) {
        if (c is Map<String, dynamic>) {
          final time = c['time']?.toString() ?? '';
          if (time.startsWith(prefix)) return c['twod']?.toString();
        }
      }
      return null;
    }

    final d1100 = findTwod('11:00') ?? '--';
    final d1201 = findTwod('12:01') ?? '--';
    final d1500 = findTwod('15:00') ?? '--';
    final d1630 = findTwod('16:30') ?? '--';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppPalette.brightCyan),
                const SizedBox(width: 7),
                Text(
                  day['date']?.toString() ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppPalette.brightCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '12:01',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: subColor),
                        ),
                        Text(
                          d1201,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.brightCyan,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppPalette.emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '16:30',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: subColor),
                        ),
                        Text(
                          d1630,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.emerald,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '11:00 → $d1100',
                  style: TextStyle(
                    fontSize: 12,
                    color: subColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '15:00 → $d1500',
                  style: TextStyle(
                    fontSize: 12,
                    color: subColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. SETTINGS PAGE (Theme, MM/EN, Refresh Interval, Server Health, Clear Cache)
// ============================================================================
class _ServerCheckResult {
  _ServerCheckResult({
    required this.name,
    required this.ok,
    required this.detail,
  });

  final String name;
  final bool ok;
  final String detail;
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.isDark,
    required this.isMyanmar,
    required this.refreshSeconds,
    required this.onToggleDark,
    required this.onToggleLanguage,
    required this.onChangeRefreshSeconds,
  });

  final bool isDark;
  final bool isMyanmar;
  final int refreshSeconds;
  final ValueChanged<bool> onToggleDark;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<int> onChangeRefreshSeconds;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _checkingServers = false;
  List<_ServerCheckResult> _serverResults = [];

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  Future<void> _checkServers() async {
    setState(() {
      _checkingServers = true;
      _serverResults = [];
    });

    Future<_ServerCheckResult> probe(
      String name,
      String url, {
      bool isPost = false,
    }) async {
      final sw = Stopwatch()..start();
      try {
        final res = isPost
            ? await http
                .post(
                  Uri.parse(url),
                  headers: {'Content-Type': 'application/json'},
                  body: '{}',
                )
                .timeout(const Duration(seconds: 8))
            : await http
                .get(Uri.parse(url))
                .timeout(const Duration(seconds: 8));
        sw.stop();
        return _ServerCheckResult(
          name: name,
          ok: res.statusCode == 200,
          detail: 'HTTP ${res.statusCode} • ${sw.elapsedMilliseconds}ms',
        );
      } catch (e) {
        sw.stop();
        return _ServerCheckResult(
          name: name,
          ok: false,
          detail: 'Error (${sw.elapsedMilliseconds}ms)',
        );
      }
    }

    final results = await Future.wait([
      probe('2D Live (ThaiStock2D)', _url2DLive),
      probe('2D History (ThaiStock2D)', _url2DHistory),
      probe('3D Primary (GLO Official)', _url3DGlo, isPost: true),
      probe('3D Fallback (LotteryT)', _url3DLotteryT),
    ]);

    if (!mounted) return;
    setState(() {
      _serverResults = results;
      _checkingServers = false;
    });
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey2DLive);
    await prefs.remove(_cacheKey2DHistory);
    await prefs.remove(_cacheKey3DData);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('ကက်ရှ်ဒေတာ ရှင်းလင်းပြီးပါပြီ', 'Cache cleared successfully')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_rounded),
            title: Text(
              t('အနက်ရောင် ပုံစံ', 'Night Mode'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              t('မျက်စိအေးစေသော Dark UI', 'Sleek dark slate theme'),
              style: TextStyle(fontSize: 12, color: subColor),
            ),
            value: widget.isDark,
            onChanged: widget.onToggleDark,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(
              t('ဘာသာစကား', 'Language'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('MM')),
                ButtonSegment(value: false, label: Text('EN')),
              ],
              selected: {widget.isMyanmar},
              onSelectionChanged: (s) => widget.onToggleLanguage(s.first),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sync_rounded, size: 22),
                    const SizedBox(width: 12),
                    Text(
                      t('အလိုအလျောက် ပြန်ဆွဲချိန်', 'Auto-Refresh Interval'),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: [
                      const ButtonSegment(value: 5, label: Text('5s')),
                      const ButtonSegment(value: 10, label: Text('10s')),
                      const ButtonSegment(value: 30, label: Text('30s')),
                      ButtonSegment(value: 0, label: Text(t('Manual', 'Manual'))),
                    ],
                    selected: {widget.refreshSeconds},
                    onSelectionChanged: (s) =>
                        widget.onChangeRefreshSeconds(s.first),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.dns_rounded, size: 20, color: AppPalette.brightCyan),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t('API ဆာဗာ အခြေအနေ', 'API Server Status'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _checkingServers ? null : _checkServers,
                      icon: _checkingServers
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.speed_rounded, size: 17),
                      label: Text(t('စစ်ဆေးမည်', 'Test')),
                    ),
                  ],
                ),
                if (_serverResults.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final r in _serverResults)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            r.ok ? Icons.check_circle_rounded : Icons.error_rounded,
                            size: 18,
                            color: r.ok ? AppPalette.emerald : AppPalette.rose,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              r.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            r.detail,
                            style: TextStyle(
                              fontSize: 11,
                              color: r.ok ? AppPalette.emerald : AppPalette.rose,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: AppPalette.amber),
            title: Text(
              t('ကက်ရှ်ဒေတာ ရှင်းလင်းရန်', 'Clear Offline Cache'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              t('သိမ်းထားသော 2D/3D ကက်ရှ်များ ဖျက်မည်', 'Remove saved 2D/3D offline data'),
              style: TextStyle(fontSize: 12, color: subColor),
            ),
            trailing: TextButton(
              onPressed: _clearCache,
              child: Text(t('ရှင်းမည်', 'Clear')),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Column(
            children: [
              Text(
                '2D/3D Live  •  v$_appVersion',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: subColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '2D: api.thaistock2d.com  •  3D: glo.or.th / lotteryt.com',
                style: TextStyle(fontSize: 11, color: subColor),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
