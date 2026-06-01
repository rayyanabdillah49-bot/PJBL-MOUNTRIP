import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'mountain_detail_page.dart';
import 'account_page.dart';
import 'ticket_masuk_page.dart';
import 'pesanan_page.dart';
import '../service/supabase_service.dart';

import 'notifikasi_page.dart';
import 'catatan_page.dart';
import 'cuaca_page.dart'; 
import 'sos_page.dart';

import 'alat_pendakian_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            _HomeTab(),
            PesananPage(),
            CatatanPage(),
            AccountPage(),
          ],
        ),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _tab,
        height: 60,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF3F72AF),
        buttonBackgroundColor: const Color(0xFF112D4E),
        items: const [
          Icon(Icons.home, color: Colors.white),
          Icon(Icons.event_note, color: Colors.white),
          Icon(Icons.edit_note, color: Colors.white),
          Icon(Icons.person, color: Colors.white),
        ],
        onTap: (i) {
          setState(() => _tab = i);
          _pageController.jumpToPage(i);
        },
      ),
    );
  }
}

// =================================================================
// MODEL GUNUNG DENGAN INFORMASI LENGKAP
class _Mountain {
  final String title;
  final String lokasi;
  final String imagePath;
  final int ketinggian; // dalam mdpl
  final String tingkatKesulitan; // "Pemula", "Menengah", "Ahli"
  final String provinsi;
  final double? latitude;
  final double? longitude;

  const _Mountain({
    required this.title,
    required this.lokasi,
    required this.imagePath,
    required this.ketinggian,
    required this.tingkatKesulitan,
    required this.provinsi,
    this.latitude,
    this.longitude,
  });

  Color get difficultyColor {
    switch (tingkatKesulitan.toLowerCase()) {
      case 'pemula':
        return const Color(0xFF4CAF50); // Hijau
      case 'menengah':
        return const Color(0xFFFF9800); // Oranye
      case 'ahli':
        return const Color(0xFFF44336); // Merah
      default:
        return const Color(0xFF3F72AF); // Biru
    }
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  List<Map<String, dynamic>> _mountains = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await SupabaseService.getMountains();
    if (mounted) setState(() { _mountains = data; _loading = false; }); 
  }

  Widget _buildImage(String? url, {double height = 115}) {
    if (url == null || url.isEmpty) {
      return Container(height: height, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 40, color: Color(0xFF3F72AF)));
    }
    if (url.startsWith('http')) {
      return Image.network(url, height: height, width: double.infinity, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(height: height, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 40, color: Color(0xFF3F72AF))));
    }
    return Image.asset(url, height: height, width: double.infinity, fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(height: height, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 40, color: Color(0xFF3F72AF))));
  }

  static const List<String> gunungList = [
    "Gunung Rinjani","Gunung Bromo","Gunung Semeru","Gunung Merapi","Gunung Kerinci","Gunung Batur","Kawah Ijen",
  ];

  static const List<_Mountain> popularMountains = [
    _Mountain(title:"Gunung Rinjani",latitude:-8.4167,longitude:116.4667,lokasi:"Lombok, NTB",imagePath:"assets/images/GunungRinjani.jpeg",ketinggian:3726,tingkatKesulitan:"Ahli",provinsi:"NTB"),
    _Mountain(title:"Gunung Bromo",latitude:-7.9425,longitude:112.953,lokasi:"Probolinggo, Jawa Timur",imagePath:"assets/images/GunungBromo.jpg",ketinggian:2329,tingkatKesulitan:"Pemula",provinsi:"Jawa Timur"),
    _Mountain(title:"Gunung Semeru",latitude:-8.1076,longitude:112.9225,lokasi:"Malang, Jawa Timur",imagePath:"assets/images/GunungSemeru.jpeg",ketinggian:3676,tingkatKesulitan:"Ahli",provinsi:"Jawa Timur"),
    _Mountain(title:"Gunung Merapi",latitude:-7.5407,longitude:110.4457,lokasi:"Yogyakarta, Jawa Tengah",imagePath:"assets/images/GunungMerapi.jpeg",ketinggian:2930,tingkatKesulitan:"Menengah",provinsi:"DI Yogyakarta"),
    _Mountain(title:"Kawah Ijen",latitude:-8.0583,longitude:114.2425,lokasi:"Banyuwangi, Jawa Timur",imagePath:"assets/images/KawahIjen.jpg",ketinggian:2799,tingkatKesulitan:"Pemula",provinsi:"Jawa Timur"),
    _Mountain(title:"Gunung Batur",latitude:-8.2415,longitude:115.3751,lokasi:"Bangli, Bali",imagePath:"assets/images/GunungBatur.jpg",ketinggian:1717,tingkatKesulitan:"Pemula",provinsi:"Bali"),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF112D4E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset("assets/images/logo_mountrip.png", height: 35),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.notifications, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context, 
                          MaterialPageRoute(
                            builder: (_) => const NotifikasiPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Autocomplete<String>(
                  optionsBuilder: (value) {
                    if (value.text.isEmpty) return const Iterable.empty();
                    return gunungList.where(
                      (g) => g.toLowerCase().contains(value.text.toLowerCase()),
                    );
                  },
                  onSelected: (selection) {
                    // Cari mountain berdasarkan nama untuk navigasi detail
                    final mountain = popularMountains.firstWhere(
                      (m) => m.title == selection,
                      orElse: () => popularMountains[0],
                    );
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MountainDetailPage(
                          title: mountain.title,
                          lokasi: mountain.lokasi,
                          imagePath: mountain.imagePath,
                          ketinggian: mountain.ketinggian,
                          tingkatKesulitan: mountain.tingkatKesulitan,
                          latitude: mountain.latitude,
                          longitude: mountain.longitude,
                        ),
                      ),
                    );
                  },
                  fieldViewBuilder: (context, controller, focusNode, _) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        hintText: "Cari Gunung...",
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF112D4E)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                      color: Colors.black.withOpacity(0.06),
                    ),
                  ],
                ),
                child: GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.78,
                  children: [
                    _MenuIcon(
                      imagePath: "assets/images/tiket.png",
                      label: "Tiket Masuk",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TicketMasukPage(),
                          ),
                        );
                      },
                    ),
                    _MenuIcon(
                      imagePath: "assets/images/cuaca.png",
                      label: "Cuaca",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CuacaPage(),
                          ),
                        );
                      },
                    ),
                    _MenuIcon(
                      imagePath: "assets/images/sos.png",
                      label: "SOS",
                      onTap: () {
                        Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (_) => const SOSPage()),
                        );
                      },
                    ),
                    _MenuIcon(
                      imagePath: "assets/images/alat_pendakian.png",
                      label: "Alat Pendakian",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AlatPendakianPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Gunung Populer Belakangan Ini",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF112D4E),
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 240,
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
              : _mountains.isEmpty
                ? ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: popularMountains.map((m) => _MountainCardSmall(mountain: m)).toList())
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _mountains.length,
                    itemBuilder: (_, i) {
                      final m = _mountains[i];
                      return GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MountainDetailPage(
                          title: m['nama'] ?? '',
                          lokasi: m['lokasi'] ?? '',
                          imagePath: m['image_url'] ?? '',
                          ketinggian: m['ketinggian'] ?? 0,
                          tingkatKesulitan: m['tingkat_kesulitan'] ?? 'Pemula',
                          latitude: (m['latitude'] as num?)?.toDouble() ?? 0,
                          longitude: (m['longitude'] as num?)?.toDouble() ?? 0,
                        ))),
                        child: Container(
                          width: 175,
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(color: const Color(0xFF3F72AF), borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 6))]),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: _buildImage(m['image_url']),
                            ),
                            Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(m['nama'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                              const SizedBox(height: 4),
                              Text(m['lokasi'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Colors.white70)),
                              const SizedBox(height: 8),
                              Row(children: [
                                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
                                  child: Text('${m['ketinggian'] ?? '-'} mdpl', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
                              ]),
                            ])),
                          ]),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback? onTap;

  const _MenuIcon({
    required this.imagePath,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFDBE2EF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Transform.scale(
                scale: label == "Tiket Masuk" ? 1.3 : 1.15,
                child: Image.asset(imagePath, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF112D4E),
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MountainCardSmall extends StatelessWidget {
  final _Mountain mountain;

  const _MountainCardSmall({required this.mountain});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MountainDetailPage(
                title: mountain.title,
                lokasi: mountain.lokasi,
                imagePath: mountain.imagePath,
                ketinggian: mountain.ketinggian,
                tingkatKesulitan: mountain.tingkatKesulitan,
                latitude: mountain.latitude,
                longitude: mountain.longitude,
              ),
            ),
          );
        },
        child: Container(
          width: 175, // Sedikit diperlebar untuk accommodate info tambahan
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF3F72AF),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar gunung
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: mountain.imagePath.startsWith('http')
                  ? Image.network(mountain.imagePath, height: 115, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(height: 115, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 40, color: Color(0xFF3F72AF))))
                  : Image.asset(mountain.imagePath, height: 115, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(height: 115, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 40, color: Color(0xFF3F72AF)))),
              ),
              
              // Konten informasi
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama gunung
                    Text(
                      mountain.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Lokasi
                    Text(
                      mountain.lokasi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Baris ketinggian + tingkat kesulitan
                    Row(
                      children: [
                        // Ketinggian
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${mountain.ketinggian} mdpl",
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        
                        // Tingkat kesulitan (badge berwarna)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: mountain.difficultyColor.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            mountain.tingkatKesulitan,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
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
    );
  }
}