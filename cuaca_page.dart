import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../service/supabase_service.dart';

class CuacaPage extends StatefulWidget {
  const CuacaPage({super.key});
  @override
  State<CuacaPage> createState() => _CuacaPageState();
}

class _CuacaPageState extends State<CuacaPage> {
  List<Map<String, dynamic>> _mountains = [];
  final Map<String, Map<String, dynamic>> _weatherData = {};
  bool _loading = true;

  static const _navy = Color(0xFF0B1F3A);
  static const _blue = Color(0xFF1E4D8C);
  static const _accent = Color(0xFF4A9EFF);
  static const _surface = Color(0xFFF0F4FA);
  static const _cardBg = Colors.white;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    final mountains = await SupabaseService.getMountains();
    final withCoords = mountains
        .where((m) => m['latitude'] != null && m['longitude'] != null)
        .toList();
    setState(() {
      _mountains = withCoords;
      _loading = false;
    });
    for (final m in withCoords) {
      _fetchWeather(m);
    }
  }

  Future<void> _fetchWeather(Map<String, dynamic> m) async {
    final lat = m['latitude'];
    final lon = m['longitude'];
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&hourly=temperature_2m,weathercode&daily=temperature_2m_max,temperature_2m_min,weathercode'
        '&current_weather=true&timezone=Asia%2FJakarta&forecast_days=7';
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() => _weatherData[m['id'].toString()] = data);
        }
      }
    } catch (_) {}
  }

  String _condFromCode(int code) {
    if (code == 0) return 'Cerah';
    if (code <= 2) return 'Cerah Berawan';
    if (code <= 3) return 'Berawan';
    if (code <= 49) return 'Berkabut';
    if (code <= 59) return 'Gerimis';
    if (code <= 69) return 'Hujan';
    if (code <= 79) return 'Hujan Salju';
    if (code <= 82) return 'Hujan Lebat';
    return 'Badai Petir';
  }

  IconData _iconFromCode(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 2) return Icons.wb_cloudy_rounded;
    if (code <= 3) return Icons.cloud_rounded;
    if (code <= 49) return Icons.foggy;
    if (code <= 69) return Icons.water_drop_rounded;
    if (code <= 79) return Icons.ac_unit_rounded;
    if (code <= 82) return Icons.thunderstorm_rounded;
    return Icons.bolt_rounded;
  }

  Color _colorFromCode(int code) {
    if (code == 0) return const Color(0xFFFFB800);
    if (code <= 2) return const Color(0xFF60A5FA);
    if (code <= 3) return const Color(0xFF94A3B8);
    if (code <= 49) return const Color(0xFF9CA3AF);
    if (code <= 69) return const Color(0xFF38BDF8);
    return const Color(0xFF6366F1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: Column(children: [
          _buildHeader(),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: _accent))
                : RefreshIndicator(
                    color: _accent,
                    onRefresh: _loadAll,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        _buildInfoBanner(),
                        const SizedBox(height: 16),
                        ..._mountains.map(
                          (m) => Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _buildCard(m),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_navy, _blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cuaca Gunung',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3)),
            Text('Prakiraan 7 hari ke depan',
                style: TextStyle(fontSize: 12, color: Color(0xFFABC4E8))),
          ],
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadAll,
            tooltip: 'Perbarui data',
          ),
        ),
      ]),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F0FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBDD7F5)),
      ),
      child: Row(children: [
        const Icon(Icons.info_outline_rounded, color: _blue, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Data real-time dari Open-Meteo berdasarkan koordinat gunung. Tarik ke bawah untuk memperbarui.',
            style: TextStyle(
                fontSize: 12,
                color: _navy.withValues(alpha: 0.8),
                height: 1.4),
          ),
        ),
      ]),
    );
  }

  Widget _buildCard(Map<String, dynamic> m) {
    final id = m['id'].toString();
    final weather = _weatherData[id];
    final current = weather?['current_weather'];
    final hourly = weather?['hourly'];

    final temp = current?['temperature']?.toInt() ?? '--';
    final code = (current?['weathercode'] ?? 3) as int;
    final cond = _condFromCode(code);
    final icon = _iconFromCode(code);
    final iconColor = _colorFromCode(code);

    // Jam berikutnya (6 jam)
    List<Map<String, dynamic>> hours = [];
    if (hourly != null) {
      final times = hourly['time'] as List;
      final temps = hourly['temperature_2m'] as List;
      final codes = hourly['weathercode'] as List;
      final now = DateTime.now();
      int start = times.indexWhere((t) => DateTime.parse(t).hour >= now.hour);
      if (start < 0) start = 0;
      for (int i = start; i < start + 6 && i < times.length; i++) {
        final dt = DateTime.parse(times[i]);
        hours.add({
          'time': '${dt.hour.toString().padLeft(2, '0')}:00',
          'temp': (temps[i] as num).toInt(),
          'code': (codes[i] as num).toInt(),
        });
      }
    }

    // Prakiraan 7 hari
    final daily = weather?['daily'];
    List<Map<String, dynamic>> days = [];
    if (daily != null) {
      final dTimes = daily['time'] as List;
      final dMax = daily['temperature_2m_max'] as List;
      final dMin = daily['temperature_2m_min'] as List;
      final dCodes = daily['weathercode'] as List;
      const hari = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
      for (int i = 0; i < dTimes.length; i++) {
        final dt = DateTime.parse(dTimes[i]);
        days.add({
          'day': i == 0 ? 'Hari Ini' : hari[dt.weekday % 7],
          'date': '${dt.day}/${dt.month}',
          'max': (dMax[i] as num).toInt(),
          'min': (dMin[i] as num).toInt(),
          'code': (dCodes[i] as num).toInt(),
        });
      }
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, _blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _navy.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header gunung
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m['nama'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.location_on_rounded, color: Color(0xFFABC4E8), size: 13),
              const SizedBox(width: 3),
              Text('${m['lokasi'] ?? ''}  •  ${m['ketinggian'] ?? '-'} mdpl',
                  style: const TextStyle(color: Color(0xFFABC4E8), fontSize: 12)),
            ]),
          ])),
          if (weather == null)
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
        ]),

        const SizedBox(height: 14),
        Divider(color: Colors.white.withValues(alpha: 0.15)),
        const SizedBox(height: 12),

        // Suhu & kondisi
        Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$temp°C', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
            const SizedBox(height: 4),
            Text(cond, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
            child: const Text('Hari Ini', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ]),

        // Per jam
        if (hours.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('Per Jam', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.7), letterSpacing: 0.5)),
          const SizedBox(height: 10),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: hours.length,
              itemBuilder: (_, i) {
                final h = hours[i];
                final isFirst = i == 0;
                return Container(
                  width: 68,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isFirst ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: isFirst ? Border.all(color: Colors.white.withValues(alpha: 0.4)) : null,
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(h['time'], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: isFirst ? 1 : 0.7))),
                    const SizedBox(height: 5),
                    Icon(_iconFromCode(h['code'] as int), size: 18, color: Colors.white),
                    const SizedBox(height: 5),
                    Text('${h['temp']}°', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                  ]),
                );
              },
            ),
          ),
        ],

        // 7 hari
        if (days.isNotEmpty) ...[
          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 10),
          Text('7 Hari ke Depan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.7), letterSpacing: 0.5)),
          const SizedBox(height: 10),
          ...days.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              SizedBox(width: 72, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d['day'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                Text(d['date'], style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
              ])),
              Icon(_iconFromCode(d['code'] as int), size: 18, color: Colors.white70),
              const SizedBox(width: 8),
              Expanded(child: Text(_condFromCode(d['code'] as int), style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)))),
              Text('${d['min']}° / ${d['max']}°', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
          )),
        ],

        // Peringatan
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFB800).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB800), size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'Cuaca gunung dapat berubah drastis. Selalu bawa perlengkapan hujan dan pakaian hangat.',
              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85), height: 1.4),
            )),
          ]),
        ),
      ]),
    );
  }
}