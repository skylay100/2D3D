import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;
  final isMyanmar = prefs.getBool('isMyanmar') ?? true;
  runApp(TwoDLiveApp(initialDark: isDark, initialMyanmar: isMyanmar));
}

class TwoDLiveApp extends StatefulWidget {
  const TwoDLiveApp({
    super.key,
    required this.initialDark,
    required this.initialMyanmar,
  });

  final bool initialDark;
  final bool initialMyanmar;

  @override
  State<TwoDLiveApp> createState() => _TwoDLiveAppState();
}

class _TwoDLiveAppState extends State<TwoDLiveApp> {
  late bool _isDark = widget.initialDark;
  late bool _isMyanmar = widget.initialMyanmar;

  Future<void> _toggleDark(bool value) async {
    setState(() => _isDark = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', value);
  }

  Future<void> _toggleLanguage(bool isMyanmar) async {
    setState(() => _isMyanmar = isMyanmar);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMyanmar', isMyanmar);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2D Live',
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0E7490),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF06B6D4),
        brightness: Brightness.dark,
      ),
      home: HomeShell(
        isDark: _isDark,
        isMyanmar: _isMyanmar,
        onToggleDark: _toggleDark,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDark,
    required this.isMyanmar,
    required this.onToggleDark,
    required this.onToggleLanguage,
  });

  final bool isDark;
  final bool isMyanmar;
  final ValueChanged<bool> onToggleDark;
  final ValueChanged<bool> onToggleLanguage;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  Widget build(BuildContext context) {
    final pages = [
      Live2DPage(isMyanmar: widget.isMyanmar),
      ThreeDPage(isMyanmar: widget.isMyanmar),
      HistoryPage(isMyanmar: widget.isMyanmar),
      SettingsPage(
        isDark: widget.isDark,
        isMyanmar: widget.isMyanmar,
        onToggleDark: widget.onToggleDark,
        onToggleLanguage: widget.onToggleLanguage,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          switch (_index) {
            0 => t('2D တိုက်ရိုက်', '2D Live'),
            1 => t('3D / ထိုင်းထီ', '3D / Thai Lottery'),
            2 => t('၂D မှတ်တမ်း', '2D History'),
            _ => t('ပြင်ဆင်ခန်း', 'Settings'),
          },
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.bolt_outlined),
            selectedIcon: const Icon(Icons.bolt),
            label: t('ပင်မ', 'Home'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.looks_3_outlined),
            selectedIcon: Icon(Icons.looks_3),
            label: '3D',
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: t('မှတ်တမ်း', 'History'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: t('ပြင်ဆင်', 'Settings'),
          ),
        ],
      ),
    );
  }
}

class Live2DPage extends StatefulWidget {
  const Live2DPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  State<Live2DPage> createState() => _Live2DPageState();
}

class _Live2DPageState extends State<Live2DPage> {
  Timer? _timer;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _live = {};
  List<dynamic> _results = [];

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _fetchLive();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchLive());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchLive() async {
    try {
      final res = await http
          .get(Uri.parse('https://api.thaistock2d.com/live'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (!mounted) return;
        setState(() {
          _live = (data['live'] as Map<String, dynamic>?) ?? {};
          _results = (data['result'] as List<dynamic>?) ?? [];
          _loading = false;
          _error = null;
        });
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t('ဒေတာရယူမရပါ — အင်တာနက်စစ်ဆေးပါ', 'Unable to load live data');
      });
    }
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
    final scheme = Theme.of(context).colorScheme;
    final twod = _live['twod']?.toString() ?? '--';
    final setVal = _live['set']?.toString() ?? '--';
    final valueVal = _live['value']?.toString() ?? '--';
    final updated = _live['time']?.toString() ?? '--';
    final isClosed = twod == '--' || twod.isEmpty;
    final resultDate = _extractResultDate();

    return RefreshIndicator(
      onRefresh: _fetchLive,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isClosed
                        ? Colors.black.withValues(alpha: 0.25)
                        : const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    isClosed
                        ? t('စျေးပိတ်ထားသည်', 'MARKET CLOSED')
                        : t('တိုက်ရိုက် 2D', 'LIVE 2D'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _loading
                    ? CircularProgressIndicator(color: scheme.onPrimary)
                    : Text(
                        twod,
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 72,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                const SizedBox(height: 10),
                Text(
                  '${t('နောက်ဆုံးအချိန်', 'Updated')}: $updated',
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(label: 'SET', value: setVal, color: scheme.onPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(label: 'VALUE', value: valueVal, color: scheme.onPrimary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, style: TextStyle(color: scheme.onErrorContainer)),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                resultDate.isNotEmpty
                    ? t('ထွက်ဂဏန်းများ', 'Results')
                    : t('နောက်ဆုံးထွက်ဂဏန်းများ', 'Latest Results'),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (resultDate.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    resultDate,
                    style: TextStyle(
                      color: scheme.onSecondaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_results.isEmpty && !_loading)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t('မှတ်တမ်းမရှိသေးပါ', 'No results available')),
              ),
            ),
          for (final item in _results)
            if (item is Map<String, dynamic>)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      item['twod']?.toString() ?? '--',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  title: Text(
                    item['open_time']?.toString() ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('SET: ${item['set'] ?? '--'}  |  VAL: ${item['value'] ?? '--'}'),
                ),
              ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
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
  bool _loading = true;
  String? _error;
  String _date = '';
  String _firstPrize = '------';
  List<String> _frontThree = [];
  List<String> _backThree = [];
  String _lastTwo = '--';

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _fetchLotto();
  }

  Future<void> _fetchLotto() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .get(Uri.parse('https://lotto.api.rayriffy.com/latest'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final resp = (body['response'] as Map<String, dynamic>?) ?? {};
      final prizes = (resp['prizes'] as List<dynamic>?) ?? [];
      final running = (resp['runningNumbers'] as List<dynamic>?) ?? [];

      String first = '------';
      List<String> front3 = [];
      List<String> back3 = [];
      String last2 = '--';

      for (final p in prizes) {
        if (p is Map<String, dynamic> && p['id'] == 'prizeFirst') {
          final nums = (p['number'] as List<dynamic>?) ?? [];
          if (nums.isNotEmpty) first = nums.first.toString();
        }
      }
      for (final r in running) {
        if (r is Map<String, dynamic>) {
          final nums = ((r['number'] as List<dynamic>?) ?? []).map((e) => e.toString()).toList();
          if (r['id'] == 'runningNumberFrontThree') front3 = nums;
          if (r['id'] == 'runningNumberBackThree') back3 = nums;
          if (r['id'] == 'runningNumberBackTwo' && nums.isNotEmpty) last2 = nums.first;
        }
      }

      if (!mounted) return;
      setState(() {
        _date = resp['date']?.toString() ?? '';
        _firstPrize = first;
        _frontThree = front3;
        _backThree = back3;
        _lastTwo = last2;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t('ထိုင်းထီဒေတာ ရယူမရသေးပါ', 'Unable to load latest draw');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final threeD = _firstPrize.length >= 3
        ? _firstPrize.substring(_firstPrize.length - 3)
        : '---';

    return RefreshIndicator(
      onRefresh: _fetchLotto,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _fetchLotto,
                      icon: const Icon(Icons.refresh),
                      label: Text(t('ပြန်စမ်းမည်', 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    t('နောက်ဆုံး 3D ပေါက်ဂဏန်း', 'LATEST 3D'),
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    threeD,
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
                  if (_date.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _date,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: Text(t('ပထမဆု (6 လုံး)', 'First Prize')),
                trailing: Text(
                  _firstPrize,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            if (_frontThree.isNotEmpty)
              Card(
                child: ListTile(
                  title: Text(t('ရှေ့ ၃ လုံး', 'Front 3 Digits')),
                  trailing: Text(
                    _frontThree.join('   '),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            if (_backThree.isNotEmpty)
              Card(
                child: ListTile(
                  title: Text(t('နောက် ၃ လုံး', 'Back 3 Digits')),
                  trailing: Text(
                    _backThree.join('   '),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            Card(
              child: ListTile(
                title: Text(t('နောက် ၂ လုံး', 'Last 2 Digits')),
                trailing: Text(
                  _lastTwo,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  bool _loading = true;
  String? _error;
  List<dynamic> _days = [];

  String t(String mm, String en) => widget.isMyanmar ? mm : en;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .get(Uri.parse('https://api.thaistock2d.com/2d_result'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final data = jsonDecode(res.body) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _days = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t('မှတ်တမ်းဒေတာ ရယူမရပါ', 'Unable to load history');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _fetchHistory,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _fetchHistory,
                      icon: const Icon(Icons.refresh),
                      label: Text(t('ပြန်စမ်းမည်', 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final day in _days)
              if (day is Map<String, dynamic>)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day['date']?.toString() ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final c in ((day['child'] as List<dynamic>?) ?? []))
                              if (c is Map<String, dynamic>)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        c['time']?.toString().substring(0, 5) ?? '',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        c['twod']?.toString() ?? '--',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.isDark,
    required this.isMyanmar,
    required this.onToggleDark,
    required this.onToggleLanguage,
  });

  final bool isDark;
  final bool isMyanmar;
  final ValueChanged<bool> onToggleDark;
  final ValueChanged<bool> onToggleLanguage;

  String t(String mm, String en) => isMyanmar ? mm : en;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(t('အနက်ရောင် ပုံစံ', 'Night Mode')),
            value: isDark,
            onChanged: onToggleDark,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language),
            title: Text(t('ဘာသာစကား', 'Language')),
            trailing: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('MM')),
                ButtonSegment(value: false, label: Text('EN')),
              ],
              selected: {isMyanmar},
              onSelectionChanged: (s) => onToggleLanguage(s.first),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t('ဗားရှင်း', 'Version')),
            trailing: const Text('1.1.0'),
          ),
        ),
      ],
    );
  }
}
