import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'map_page.dart';
import '../service/supabase_service.dart';
import 'payment_confirmation_page.dart';
import 'pos_izin_page.dart';
import 'login_page.dart';

// MODEL CUACA (public class)
class WeatherHour {
  final String time;
  final int temp;
  final String condition;
  final IconData icon;

  const WeatherHour({
    required this.time,
    required this.temp,
    required this.condition,
    required this.icon,
  });
}

class MountainDetailPage extends StatefulWidget {
  final String title;
  final String lokasi;
  final String imagePath;
  final int ketinggian;
  final String tingkatKesulitan;
  final String deskripsi;
  final List<WeatherHour> cuaca;
  final double? latitude;
  final double? longitude;

  const MountainDetailPage({
    super.key,
    required this.title,
    required this.lokasi,
    required this.imagePath,
    this.ketinggian = 2000,
    this.tingkatKesulitan = "Menengah",
    this.deskripsi = "Deskripsi gunung belum tersedia. Pantau terus update aplikasi untuk informasi lengkap.",
    this.latitude,
    this.longitude,
    this.cuaca = const [
      WeatherHour(time: "08:00", temp: 20, condition: "Cerah", icon: Icons.wb_sunny),
      WeatherHour(time: "12:00", temp: 25, condition: "Berawan", icon: Icons.cloud),
      WeatherHour(time: "16:00", temp: 22, condition: "Hujan Ringan", icon: Icons.water_drop),
    ],
  });

  // Factory constructors untuk data gunung spesifik
  factory MountainDetailPage.rinjani() {
    return const MountainDetailPage(
      title: "Gunung Rinjani",
      lokasi: "Lombok, Nusa Tenggara Barat",
      imagePath: "assets/images/GunungRinjani.jpeg",
      latitude: -8.4167,
      longitude: 116.4667,
      ketinggian: 3726,
      tingkatKesulitan: "Ahli",
      deskripsi: "Gunung Rinjani adalah gunung berapi kedua tertinggi di Indonesia dengan ketinggian 3.726 mdpl. Terletak di Pulau Lombok, gunung ini merupakan bagian dari Taman Nasional Gunung Rinjani yang menjadi destinasi favorit para pendaki. Puncak Rinjani menawarkan pemandangan kaldera Segara Anak yang spektakuler dengan danau vulkanik berwarna biru toska di tengahnya. Pendakian membutuhkan 2-3 hari dengan medan menantang termasuk tanjakan curam 'Sundarapura' dan trek berpasir di puncak. Waktu terbaik untuk mendaki adalah bulan April hingga November saat musim kemarau.",
      cuaca: [
        WeatherHour(time: "08:00", temp: 22, condition: "Cerah", icon: Icons.wb_sunny),
        WeatherHour(time: "10:00", temp: 24, condition: "Cerah Berawan", icon: Icons.cloud),
        WeatherHour(time: "12:00", temp: 25, condition: "Berawan", icon: Icons.cloud),
        WeatherHour(time: "14:00", temp: 23, condition: "Hujan Ringan", icon: Icons.water_drop),
        WeatherHour(time: "16:00", temp: 20, condition: "Berawan", icon: Icons.cloud),
      ],
    );
  }

  factory MountainDetailPage.bromo() {
    return const MountainDetailPage(
      title: "Gunung Bromo",
      lokasi: "Probolinggo, Jawa Timur",
      imagePath: "assets/images/GunungBromo.jpg",
      latitude: -7.9425,
      longitude: 112.9530,
      ketinggian: 2329,
      tingkatKesulitan: "Pemula",
      deskripsi: "Gunung Bromo merupakan salah satu gunung berapi paling aktif di Indonesia yang terletak di kawasan Taman Nasional Bromo Tengger Semeru. Dengan ketinggian 2.329 mdpl, Bromo terkenal dengan pemandangan matahari terbit di Penanjakan, lautan pasir luas, dan kawah vulkanik yang masih aktif. Pendakian ke Bromo relatif mudah dan dapat ditempuh dalam satu hari, bahkan tersedia jeep untuk akses dari hotel hingga kaki gunung. Kawah Bromo sendiri dapat dijangkau dengan berjalan kaki atau menunggang kuda melintasi lautan pasir. Waktu terbaik mengunjungi Bromo adalah bulan Mei hingga September saat cuaca cerah dan minim kabut.",
      cuaca: [
        WeatherHour(time: "08:00", temp: 14, condition: "Berkabut", icon: Icons.cloud),
        WeatherHour(time: "10:00", temp: 16, condition: "Cerah Berawan", icon: Icons.cloud),
        WeatherHour(time: "12:00", temp: 18, condition: "Cerah", icon: Icons.wb_sunny),
        WeatherHour(time: "14:00", temp: 17, condition: "Berawan", icon: Icons.cloud),
        WeatherHour(time: "16:00", temp: 15, condition: "Berkabut", icon: Icons.cloud),
      ],
    );
  }

  factory MountainDetailPage.semeru() {
    return const MountainDetailPage(
      title: "Gunung Semeru",
      lokasi: "Malang, Jawa Timur",
      imagePath: "assets/images/GunungSemeru.jpeg",
      latitude: -8.1076,
      longitude: 112.9225,
      ketinggian: 3676,
      tingkatKesulitan: "Ahli",
      deskripsi: "Gunung Semeru atau dikenal juga sebagai Mahameru adalah gunung tertinggi di Pulau Jawa dengan puncaknya yang mencapai 3.676 mdpl. Terletak di Kabupaten Malang dan Lumajang, Jawa Timur, Semeru merupakan bagian dari Taman Nasional Bromo Tengger Semeru. Jalur pendakian via Ranu Pani menawarkan petualangan ekstrem dengan medan berat termasuk tanjakan curam 'Tanah Merah' dan 'Kembar I-II', serta medan berbatu di puncak. Pendakian membutuhkan waktu 2-3 hari dengan persiapan fisik dan peralatan yang matang. Puncak Mahameru memberikan pemandangan spektakuler matahari terbit di atas awan. Waktu terbaik mendaki adalah bulan Juni hingga September saat musim kemarau.",
      cuaca: [
        WeatherHour(time: "08:00", temp: 10, condition: "Berkabut Tebal", icon: Icons.cloud),
        WeatherHour(time: "10:00", temp: 12, condition: "Berkabut", icon: Icons.cloud),
        WeatherHour(time: "12:00", temp: 13, condition: "Hujan Gerimis", icon: Icons.water_drop),
        WeatherHour(time: "14:00", temp: 11, condition: "Berkabut Tebal", icon: Icons.cloud),
        WeatherHour(time: "16:00", temp: 9, condition: "Berawan", icon: Icons.cloud),
      ],
    );
  }


  @override
  State<MountainDetailPage> createState() => _MountainDetailPageState();
}

class _MountainDetailPageState extends State<MountainDetailPage> {
  String get title => widget.title;
  String get lokasi => widget.lokasi;
  String get imagePath => widget.imagePath;
  int get ketinggian => widget.ketinggian;
  String get tingkatKesulitan => widget.tingkatKesulitan;
  String get deskripsi => widget.deskripsi;
  List<WeatherHour> get cuaca => widget.cuaca;
  List<WeatherHour> _realtimeCuaca = [];
  List<Map<String, dynamic>> _weeklyData = [];
  bool _loadingCuaca = false;
  LatLng? _userLocation;
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    if (widget.latitude != null && widget.longitude != null) _fetchWeather();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() => _loadingLocation = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
        );
        if (mounted) setState(() => _userLocation = LatLng(pos.latitude, pos.longitude));
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingLocation = false);
  }

  Future<void> _fetchWeather() async {
    if (widget.latitude == null || widget.longitude == null) return;
    setState(() => _loadingCuaca = true);
    try {
      final url = 'https://api.open-meteo.com/v1/forecast?latitude=${widget.latitude}&longitude=${widget.longitude}'
          '&hourly=temperature_2m,weathercode&daily=temperature_2m_max,temperature_2m_min,weathercode&current_weather=true&timezone=Asia%2FJakarta&forecast_days=7';
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final current = data['current_weather'];
        final hourly = data['hourly'];
        if (current == null || hourly == null) { if (mounted) setState(() => _loadingCuaca = false); return; }
        final times = (hourly['time'] as List?) ?? [];
        final temps = (hourly['temperature_2m'] as List?) ?? [];
        final codes = (hourly['weathercode'] as List?) ?? [];
        if (times.isEmpty) { if (mounted) setState(() => _loadingCuaca = false); return; }
        final now = DateTime.now();
        int start = times.indexWhere((t) { try { return DateTime.parse(t.toString()).hour >= now.hour; } catch(_) { return false; } });
        if (start < 0) start = 0;
        final List<WeatherHour> result = [];
        final curCode = (current['weathercode'] as num).toInt();
        result.add(WeatherHour(time: 'Sekarang', temp: (current['temperature'] as num).toInt(), condition: _condFromCode(curCode), icon: _iconFromCode(curCode)));
        for (int i = start; i < start + 5 && i < times.length; i++) {
          final dt = DateTime.parse(times[i]);
          final code = (codes[i] as num).toInt();
          result.add(WeatherHour(time: '${dt.hour.toString().padLeft(2,'0')}:00', temp: (temps[i] as num).toInt(), condition: _condFromCode(code), icon: _iconFromCode(code)));
        }
        // Parse daily 7-day
        final daily = data['daily'];
        final List<Map<String, dynamic>> weekly = [];
        if (daily != null) {
          final dTimes = daily['time'] as List;
          final dMax = daily['temperature_2m_max'] as List;
          final dMin = daily['temperature_2m_min'] as List;
          final dCodes = daily['weathercode'] as List;
          final hari = ['Min','Sen','Sel','Rab','Kam','Jum','Sab'];
          for (int i = 0; i < dTimes.length; i++) {
            final dt = DateTime.parse(dTimes[i]);
            weekly.add({
              'day': i == 0 ? 'Hari Ini' : hari[dt.weekday % 7],
              'date': '${dt.day}/${dt.month}',
              'max': (dMax[i] as num).toInt(),
              'min': (dMin[i] as num).toInt(),
              'code': (dCodes[i] as num).toInt(),
            });
          }
        }
        if (mounted) setState(() { _realtimeCuaca = result; _weeklyData = weekly; _loadingCuaca = false; });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingCuaca = false);
    }
  }

  String _condFromCode(int code) {
    if (code == 0) return 'Cerah';
    if (code <= 2) return 'Cerah Berawan';
    if (code <= 3) return 'Berawan';
    if (code <= 49) return 'Berkabut';
    if (code <= 59) return 'Gerimis';
    if (code <= 69) return 'Hujan Ringan';
    return 'Hujan Lebat';
  }

  IconData _iconFromCode(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 2) return Icons.wb_cloudy;
    if (code <= 49) return Icons.cloud;
    if (code <= 69) return Icons.water_drop;
    return Icons.thunderstorm;
  }

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0,i)}.${s.substring(i)}'; i -= 3; }
    return 'Rp $s';
  }

  void _showBookingDialog() {
    int jumlah = 1;
    DateTime? tanggal;
    bool saving = false;
    int kuotaTersedia = 100;
    bool loadingKuota = false;
    int harga = 50000; // diupdate dari Supabase

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSS) {
        return Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 28, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF112D4E)))),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
            ]),
            Text(lokasi, style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.7))),
            const SizedBox(height: 20),

            // Tanggal
            const Text('Tanggal Pendakian', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: tanggal ?? now.add(const Duration(days: 1)),
                  firstDate: now,
                  lastDate: DateTime(now.year + 1),
                );
                if (picked != null) {
                  setSS(() { tanggal = picked; loadingKuota = true; });
                  try {
                    final mountains = await Supabase.instance.client
                        .from('mountains').select('id, price_ticket').eq('nama', title).single();
                    final mountainId = mountains['id'] as String;
                    setSS(() { harga = (mountains['price_ticket'] as num?)?.toInt() ?? 50000; });
                    final result = await Supabase.instance.client.rpc(
                      'get_available_quota',
                      params: {
                        'p_mountain_id': mountainId,
                        'p_tanggal': '${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}',
                      },
                    );
                    setSS(() { kuotaTersedia = result as int; loadingKuota = false; if (jumlah > kuotaTersedia) jumlah = kuotaTersedia < 1 ? 1 : kuotaTersedia; });
                  } catch (_) { setSS(() => loadingKuota = false); }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: tanggal == null ? const Color(0xFFDBE2EF) : const Color(0xFF3F72AF), width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_month, color: Color(0xFF3F72AF), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    tanggal == null ? 'Pilih tanggal...' : '${tanggal!.day.toString().padLeft(2,"0")}/${tanggal!.month.toString().padLeft(2,"0")}/${tanggal!.year}',
                    style: TextStyle(fontSize: 15, color: tanggal == null ? Colors.grey : const Color(0xFF112D4E), fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
            ),
            if (tanggal != null) ...[
              const SizedBox(height: 8),
              loadingKuota
                  ? const LinearProgressIndicator(color: Color(0xFF3F72AF))
                  : Row(children: [
                      Icon(Icons.people, size: 14, color: kuotaTersedia > 10 ? const Color(0xFF3F72AF) : Colors.red),
                      const SizedBox(width: 6),
                      Text(
                        kuotaTersedia == 0 ? 'Kuota habis untuk tanggal ini!' : 'Kuota tersedia: $kuotaTersedia orang',
                        style: TextStyle(fontSize: 12, color: kuotaTersedia == 0 ? Colors.red : const Color(0xFF3F72AF), fontWeight: FontWeight.w600),
                      ),
                    ]),
            ],
            const SizedBox(height: 20),

            // Jumlah tiket
            const Text('Jumlah Tiket', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
            const SizedBox(height: 8),
            Row(children: [
              IconButton(
                onPressed: () { if (jumlah > 1) setSS(() => jumlah--); },
                icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF3F72AF), size: 28),
              ),
              Expanded(child: Center(child: Text('$jumlah Tiket', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))))),
              IconButton(
                onPressed: () { if (jumlah < 10) setSS(() => jumlah++); },
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF3F72AF), size: 28),
              ),
            ]),
            const SizedBox(height: 16),

            // Total
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total Harga', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
              Text(_formatRupiah(harga * jumlah), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
            ]),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F72AF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: saving || kuotaTersedia == 0 ? null : () async {
                  if (tanggal == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih tanggal terlebih dahulu'), backgroundColor: Colors.red));
                    return;
                  }
                  if (SupabaseService.currentUser == null) {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                    return;
                  }
                  setSS(() => saving = true);
                  try {
                    final result = await Supabase.instance.client.rpc('book_by_mountain_name', params: {
                      'p_nama': title,
                      'p_tanggal': '${tanggal!.year}-${tanggal!.month.toString().padLeft(2,'0')}-${tanggal!.day.toString().padLeft(2,'0')}',
                      'p_jumlah': jumlah,
                      'p_total': harga * jumlah,
                    });
                    final bookingId = result.toString();
                    if (mounted) {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => PosIzinPage(
                        mountainName: title,
                        lokasi: lokasi,
                        tanggal: '${tanggal!.day}/${tanggal!.month}/${tanggal!.year}',
                        jumlahTiket: jumlah,
                        totalHarga: harga * jumlah,
                        bookingId: bookingId,
                      )));
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memesan: $e'), backgroundColor: Colors.red));
                    setSS(() => saving = false);
                  }
                },
                child: saving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Konfirmasi Pemesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ]),
        );
      }),
    );
  }

  Color _getDifficultyColor(String tingkat) {
    switch (tingkat.toLowerCase()) {
      case 'pemula':
        return const Color(0xFF4CAF50);
      case 'menengah':
        return const Color(0xFFFF9800);
      case 'ahli':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF3F72AF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: CustomScrollView(
        slivers: [
          // ===== CUSTOM HEADER DENGAN BACK BUTTON =====
          SliverAppBar(
            backgroundColor: const Color(0xFF112D4E),
            expandedHeight: 320,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  // Hero image
                  imagePath.startsWith('http')
                    ? Image.network(imagePath, width: double.infinity, height: double.infinity, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: const Color(0xFF112D4E), child: const Icon(Icons.landscape, size: 80, color: Colors.white)))
                    : Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  // Gradient overlay untuk teks
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Color(0xFF112D4E),
                          Color(0x80112D4E),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Konten header
                  Positioned(
                    bottom: 24,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Judul gunung (HILANGKAN const pada TextStyle karena ada shadow non-const)
                        Text(
                          title,
                          style: TextStyle( // ✅ TANPA const karena ada shadow dengan Colors.black.withOpacity
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.4), // ✅ Non-const color
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Lokasi & info
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.location_on, size: 16, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    lokasi,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  // ✅ GANTI Icons.elevation dengan Icons.arrow_upward (valid di semua Flutter)
                                  const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${ketinggian} mdpl",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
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
                ],
              ),
            ),
          ),

          // ===== KONTEN DETAIL =====
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),

                // ===== OVERVIEW =====
                _buildSectionHeader("Tentang Gunung", Icons.info_outline),
                _buildOverviewCard(context),

                const SizedBox(height: 24),

                // ===== CUACA =====
                _buildSectionHeader("Prakiraan Cuaca", Icons.cloud),
                _buildWeatherSection(context),

                const SizedBox(height: 24),

                // ===== PETA =====
                _buildSectionHeader("Lokasi & Akses", Icons.map),
                _buildMapPreview(context),

                const SizedBox(height: 24),

                // ===== TIPS =====
                _buildSectionHeader("Tips Pendakian", Icons.lightbulb_outline),
                _buildTipsCard(context),

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
      // Floating action button untuk booking
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3F72AF),
        onPressed: _showBookingDialog,
        child: const Icon(Icons.shopping_cart, color: Colors.white),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFDBE2EF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF3F72AF), size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF112D4E),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Deskripsi
            Text(
              deskripsi,
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: const Color(0xFF112D4E).withOpacity(0.9),
              ),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 20),
            
            // Detail dalam grid
            Row(
              children: [
                _buildDetailItem(
                  label: "Ketinggian",
                  value: "${ketinggian} mdpl",
                  icon: Icons.arrow_upward, // ✅ GANTI Icons.elevation dengan Icons.arrow_upward
                ),
                const SizedBox(width: 24),
                _buildDetailItem(
                  label: "Kesulitan",
                  value: tingkatKesulitan,
                  icon: Icons.hiking,
                  color: _getDifficultyColor(tingkatKesulitan),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDetailItem(
                  label: "Waktu Terbaik",
                  value: tingkatKesulitan == "Ahli" ? "Jun-Sep" : "Apr-Nov",
                  icon: Icons.calendar_month,
                ),
                const SizedBox(width: 24),
                _buildDetailItem(
                  label: "Durasi",
                  value: tingkatKesulitan == "Pemula" ? "1 Hari" : "2-3 Hari",
                  icon: Icons.timer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    required IconData icon,
    Color? color,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color ?? const Color(0xFF3F72AF)),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: const Color(0xFF112D4E).withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color ?? const Color(0xFF112D4E),
            ),
          ),
        ],
      ),
    );
  }

  Color _colorFromCode(int code) {
    if (code == 0) return const Color(0xFFFFB800);
    if (code <= 2) return const Color(0xFF60A5FA);
    if (code <= 3) return const Color(0xFF94A3B8);
    if (code <= 49) return const Color(0xFF9CA3AF);
    if (code <= 69) return const Color(0xFF38BDF8);
    return const Color(0xFF6366F1);
  }

  Widget _buildWeatherSection(BuildContext context) {
    final displayCuaca = _realtimeCuaca.isNotEmpty ? _realtimeCuaca : cuaca;
    if (_loadingCuaca) return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: Color(0xFF3F72AF))));
    if (displayCuaca.isEmpty) return const SizedBox.shrink();

    final current = displayCuaca[0];
    final iconColor = _colorFromCode(
      _realtimeCuaca.isNotEmpty
        ? (_realtimeCuaca.isNotEmpty ? 0 : 3)
        : 3,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B1F3A), Color(0xFF1E4D8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: const Color(0xFF0B1F3A).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Suhu & kondisi saat ini
          Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(_getWeatherIcon(current.condition), size: 36, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${current.temp}°C', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
              const SizedBox(height: 4),
              Text(current.condition, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w500)),
            ]),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: const Text('Hari Ini', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ]),

          const SizedBox(height: 18),
          Divider(color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 12),

          // Per Jam
          const Text('Per Jam', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 0.5)),
          const SizedBox(height: 10),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayCuaca.length,
              itemBuilder: (_, i) {
                final w = displayCuaca[i];
                final isFirst = i == 0;
                return Container(
                  width: 68,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isFirst ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: isFirst ? Border.all(color: Colors.white.withOpacity(0.4)) : null,
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(w.time, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white.withOpacity(isFirst ? 1 : 0.7)), textAlign: TextAlign.center),
                    const SizedBox(height: 5),
                    Icon(w.icon, size: 18, color: Colors.white),
                    const SizedBox(height: 5),
                    Text('${w.temp}°', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                  ]),
                );
              },
            ),
          ),

          // Prakiraan 7 hari
          if (_weeklyData.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 12),
            const Text('7 Hari ke Depan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            ..._weeklyData.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                SizedBox(width: 72, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d['day'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(d['date'], style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.5))),
                ])),
                Icon(_iconFromCode(d['code'] as int), size: 18, color: Colors.white70),
                const SizedBox(width: 8),
                Expanded(child: Text(_condFromCode(d['code'] as int), style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)))),
                Text('${d['max']}°/${d['min']}°', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ]),
            )),
          ],

          // Peringatan
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB800).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFB800).withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB800), size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Cuaca gunung dapat berubah drastis. Selalu bawa perlengkapan hujan dan pakaian hangat.',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85), height: 1.4),
              )),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildMapPreview(BuildContext context) {
    final lat = widget.latitude ?? -8.1076;
    final lng = widget.longitude ?? 112.9225;
    final center = LatLng(lat, lng);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Preview peta flutter_map
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: 180,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 12,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.mountrip.app',
                    additionalOptions: const {
                      'User-Agent': 'MountripApp/1.0',
                    },
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: center,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Color(0xFFF44336),
                          size: 40,
                        ),
                      ),
                      if (_userLocation != null)
                        Marker(
                          point: _userLocation!,
                          width: 36,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 8),
                              ],
                            ),
                            child: const Icon(Icons.person, color: Colors.white, size: 18),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Info lokasi user
          if (_loadingLocation)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: LinearProgressIndicator(color: Color(0xFF3F72AF)),
            )
          else if (_userLocation != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                const Icon(Icons.my_location, size: 16, color: Color(0xFF3F72AF)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Posisi kamu: ${_userLocation!.latitude.toStringAsFixed(4)}, ${_userLocation!.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF3F72AF), fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),

          // Info akses
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Akses Menuju $title",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF112D4E),
                  ),
                ),
                const SizedBox(height: 12),
                _buildAccessItem(
                  title: "Dari Kota Terdekat",
                  description: title == "Gunung Rinjani" 
                      ? "Bandara Internasional Lombok → Desa Senaru/Sembalun (2 jam)"
                      : title == "Gunung Bromo" 
                          ? "Stasiun Pasuruan/Probolinggo → Desa Cemoro Lawang (1.5 jam)"
                          : "Stasiun Malang → Ranu Pani (4 jam)",
                ),
                const SizedBox(height: 12),
                _buildAccessItem(
                  title: "Basecamp Resmi",
                  description: title == "Gunung Rinjani" 
                      ? "Basecamp Senaru atau Sembalun"
                      : title == "Gunung Bromo" 
                          ? "Desa Cemoro Lawang"
                          : "Ranu Pani",
                ),
                const SizedBox(height: 20),
                // Tombol buka peta penuh (TANPA const pada MapPage)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MapPage(
                                latitude: widget.latitude,
                                longitude: widget.longitude,
                                mountainName: title,
                              )),
                      );
                    },
                    icon: const Icon(Icons.map_outlined, size: 20),
                    label: const Text(
                      "Buka Peta Interaktif",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3F72AF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessItem({required String title, required String description}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF112D4E),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF112D4E).withOpacity(0.85),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildTipsCard(BuildContext context) {
    final tips = title == "Gunung Rinjani"
        ? [
            "Bawa masker untuk melindungi dari debu vulkanik di puncak",
            "Persiapkan fisik minimal 1 bulan sebelum pendakian",
            "Bawa air mineral minimal 3 liter per hari",
            "Hindari mendaki saat musim hujan (Desember-Maret)",
          ]
        : title == "Gunung Bromo"
            ? [
                "Berangkat jam 03.00 dari hotel untuk kejar sunrise di Penanjakan",
                "Bawa jaket tebal, suhu bisa mencapai 5°C saat subuh",
                "Gunakan masker saat menyeberangi lautan pasir berdebu",
                "Siapkan uang cash untuk sewa jeep dan kuda",
              ]
            : [
                "Pastikan izin pendakian sudah disetujui via online",
                "Bawa headlamp cadangan dan power bank berkapasitas besar",
                "Persiapan fisik ekstra untuk tanjakan 'Tanah Merah' yang curam",
                "Hindari mendaki saat status gunung waspada/awas",
              ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Persiapan yang Direkomendasikan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF112D4E),
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(
              tips.length,
              (index) => _buildTipItem(
                number: index + 1,
                text: tips[index],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem({required int number, required String text}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: const Color(0xFF3F72AF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                "$number",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: const Color(0xFF112D4E),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('cerah') && !condition.contains('berawan')) return Icons.wb_sunny;
    if (condition.contains('berawan') || condition.contains('berkabut')) return Icons.cloud;
    if (condition.contains('hujan')) return Icons.water_drop;
    return Icons.cloud;
  }

  String _shortCondition(String cond) {
    if (cond.contains('Cerah Berawan')) return 'Cerah Ber';
    if (cond.contains('Berkabut Tebal')) return 'Kabut';
    if (cond.contains('Hujan Sedang')) return 'Hujan';
    if (cond.contains('Hujan Ringan')) return 'Gerimis';
    if (cond.contains('Berawan')) return 'Berawan';
    return cond;
  }
}