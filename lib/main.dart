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
      CalendarPage(isMyanmar: widget.isMyanmar),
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
            1 => t('3D ထွက်ဂဏန်း', '3D Results'),
            2 => t('ပြက္ခဒိန် / ပိတ်ရက်', 'Calendar / Holidays'),
            _ => t('ပြင်ဆင်ခန်း', 'Settings'),
          },
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: pages[_index],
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
            label: t('ပြက္ခဒိန်', 'Calendar'),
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t('ဒေတာရယူမရပါ — အင်တာနက်စစ်ဆေးပါ', 'Failed to load live data');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final twod = _live['twod']?.toString() ?? '--';
    final setVal = _live['set']?.toString() ?? '--';
    final valueVal = _live['value']?.toString() ?? '--';
    final updated = _live['time']?.toString() ?? '--';

    return RefreshIndicator(
      onRefresh: _fetchLive,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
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
                Text(
                  t('ယခုတိုက်ရိုက် 2D', 'LIVE 2D'),
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: 0.9),
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 12),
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
                    Expanded(child: _MiniStat(label: 'SET', value: setVal, color: scheme.onPrimary)),
                    const SizedBox(width: 12),
                    Expanded(child: _MiniStat(label: 'VALUE', value: valueVal, color: scheme.onPrimary)),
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
          const SizedBox(height: 16),
          Text(
            t('ယနေ့ ထွက်ဂဏန်းများ', "Today's Results"),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (_results.isEmpty && !_loading)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t('ယနေ့အတွက် မှတ်တမ်းမရှိသေးပါ', 'No results yet today')),
              ),
            ),
          for (final item in _results)
            if (item is Map<String, dynamic>)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      item['twod']?.toString() ?? '--',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(item['open_time']?.toString() ?? ''),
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

class ThreeDPage extends StatelessWidget {
  const ThreeDPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  Widget build(BuildContext context) {
    final samples = const [
      {'date': '16-12-2026', 'num': '---'},
      {'date': '01-12-2026', 'num': '---'},
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              isMyanmar
                  ? '3D API URL ကို သင့် backend (သို့) Supabase table နဲ့ ချိတ်ဆက်အသုံးပြုနိုင်ပါသည်။'
                  : 'Connect your 3D API endpoint or Supabase table here.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final s in samples)
          Card(
            child: ListTile(
              title: Text(s['date']!),
              trailing: Text(
                s['num']!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
      ],
    );
  }
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key, required this.isMyanmar});

  final bool isMyanmar;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.event_busy),
            title: Text(isMyanmar ? 'SET ပိတ်ရက်များ' : 'SET Holidays'),
            subtitle: Text(
              isMyanmar
                  ? 'စနေ၊ တနင်္ဂနွေ နှင့် ထိုင်းအစိုးရ ရုံးပိတ်ရက်များ'
                  : 'Weekends & official Thailand public holidays',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(isMyanmar ? 'ဖွင့်ချိန် / ပိတ်ချိန်' : 'Market Sessions'),
            subtitle: const Text('Morning: 12:01 PM  •  Evening: 4:30 PM'),
          ),
        ),
      ],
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
      ],
    );
  }
}
