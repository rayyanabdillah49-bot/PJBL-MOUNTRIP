import 'package:flutter/material.dart';

class SOSPage extends StatefulWidget {
  const SOSPage({super.key});

  @override
  State<SOSPage> createState() => _SOSPageState();
}

class _SOSPageState extends State<SOSPage> {
  bool _isLocationLoading = true;
  String _locationText = "Mencari lokasi Anda...";
  bool _isSOSActive = false;

  @override
  void initState() {
    super.initState();
    _simulateLocationFetch();
  }

  void _simulateLocationFetch() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isLocationLoading = false;
        _locationText = "Gunung Bromo, Jawa Timur\nKoordinat: -7.9447°, 112.9533°";
      });
    }
  }

  void _triggerSOS() {
    setState(() => _isSOSActive = true);
    
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && _isSOSActive) {
        _cancelSOS();
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFF44336),
        content: const Text(
          "⚠️ SOS DIAKTIFKAN! Dalam aplikasi nyata, lokasi akan dikirim ke Basarnas 115 dan kontak darurat.",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
        ),
        duration: const Duration(seconds: 8),
      ),
    );
  }

  void _cancelSOS() {
    setState(() => _isSOSActive = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF3F72AF),
        content: Text("SOS dibatalkan", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _callEmergencyDemo(String number, String service) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF3F72AF),
        content: Text(
          "📞 Demo: Akan menghubungi $service ($number)\n\n⚠️ Dalam aplikasi production, tambahkan package 'url_launcher' dan izin telepon",
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _shareLocationDemo() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF3F72AF),
        content: const Text(
          "📤 Demo: Lokasi akan dibagikan via WhatsApp\n\n⚠️ Untuk fitur nyata, integrasikan dengan package 'url_launcher'",
          style: TextStyle(color: Colors.white, fontSize: 13),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER 100% IDENTIK DENGAN TICKET MASUK PAGE =====
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF112D4E),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    splashRadius: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "SOS Darurat",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                    onPressed: () {},
                    splashRadius: 24,
                    tooltip: 'Notifikasi',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===== CONTENT (dengan padding horizontal 24px konsisten) =====
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  // ===== SOS BUTTON =====
                  _buildSOSButton(),
                  const SizedBox(height: 24),

                  // ===== LOKASI SAAT INI =====
                  Container(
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
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDBE2EF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.location_on, color: Color(0xFF3F72AF), size: 20),
                              ),
                              const SizedBox(width: 14),
                              const Text(
                                "Lokasi Anda",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF112D4E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_isLocationLoading)
                            const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF3F72AF),
                                strokeWidth: 2,
                              ),
                            )
                          else
                            Text(
                              _locationText,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF112D4E),
                                height: 1.5,
                              ),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            "⚠️ Pastikan GPS aktif untuk akurasi lokasi",
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFFF44336),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ===== KONTAK DARURAT =====
                  const Text(
                    "Kontak Darurat",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF112D4E),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildEmergencyContact(
                    icon: Icons.person_search,
                    color: const Color(0xFF3F72AF),
                    title: "Basarnas",
                    subtitle: "Rescue tim pendakian",
                    number: "115",
                    onTap: () => _callEmergencyDemo("115", "Basarnas"),
                  ),
                  const SizedBox(height: 12),
                  _buildEmergencyContact(
                    icon: Icons.local_police,
                    color: const Color(0xFF1560BD),
                    title: "Polisi",
                    subtitle: "Keamanan & evakuasi",
                    number: "110",
                    onTap: () => _callEmergencyDemo("110", "Polisi"),
                  ),
                  const SizedBox(height: 12),
                  _buildEmergencyContact(
                    icon: Icons.local_hospital,
                    color: const Color(0xFFD32F2F),
                    title: "Ambulans",
                    subtitle: "Medis darurat",
                    number: "118",
                    onTap: () => _callEmergencyDemo("118", "Ambulans"),
                  ),
                  const SizedBox(height: 12),
                  _buildEmergencyContact(
                    icon: Icons.fire_truck,
                    color: const Color(0xFFE65100),
                    title: "Pemadam Kebakaran",
                    subtitle: "Kebakaran hutan & evakuasi",
                    number: "113",
                    onTap: () => _callEmergencyDemo("113", "Pemadam Kebakaran"),
                  ),
                  const SizedBox(height: 24),

                  // ===== PANDUAN DARURAT =====
                  const Text(
                    "Panduan Darurat di Gunung",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF112D4E),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSafetyTip(
                    number: "1",
                    title: "Tetap Tenang",
                    description: "Tarik napas dalam, evaluasi kondisi, dan jangan panik",
                  ),
                  _buildSafetyTip(
                    number: "2",
                    title: "Cari Tempat Aman",
                    description: "Hindari tebing, sungai kering, dan area longsor",
                  ),
                  _buildSafetyTip(
                    number: "3",
                    title: "Hemat Energi",
                    description: "Matikan lampu HP, gunakan power bank hanya untuk darurat",
                  ),
                  _buildSafetyTip(
                    number: "4",
                    title: "Sinyal Darurat",
                    description: "Tiup peluit 6x dalam 1 menit atau buat asap di siang hari",
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _shareLocationDemo,
              icon: const Icon(Icons.share, color: Color(0xFF3F72AF)),
              label: const Text(
                "Bagikan Lokasi ke Keluarga",
                style: TextStyle(
                  color: Color(0xFF3F72AF),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF3F72AF), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSOSButton() {
    if (_isSOSActive) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF44336), Color(0xFFC62828)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF44336).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              const Text(
                "SOS AKTIF",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Bantuan dalam perjalanan...",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "10 detik tersisa",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _cancelSOS,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    "Batalkan SOS",
                    style: TextStyle(
                      color: Color(0xFFF44336),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTapDown: (_) => _showSOSConfirmation(),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF44336), Color(0xFFC62828)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF44336).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.priority_high, size: 48, color: Colors.white),
              const SizedBox(height: 8),
              const Text(
                "SOS DARURAT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Tekan & Tahan 3 Detik untuk Aktifkan",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSOSConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(
          "⚠️ AKTIFKAN SOS DARURAT?",
          style: TextStyle(
            color: Color(0xFFF44336),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          "Ini akan mengirim lokasi Anda ke Basarnas dan kontak darurat yang terdaftar. Pastikan ini benar-benar kondisi darurat!",
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Color(0xFF112D4E))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _triggerSOS();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
            ),
            child: const Text(
              "YA, AKTIFKAN SOS",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyContact({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String number,
    required VoidCallback onTap,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: const Color(0xFF112D4E).withOpacity(0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  number,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF112D4E),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.call, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyTip({
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            width: 4,
            color: const Color(0xFF3F72AF),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF3F72AF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF112D4E),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: const Color(0xFF112D4E).withOpacity(0.8),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}