import 'package:flutter/material.dart';

class AlatPendakianPage extends StatefulWidget {
  const AlatPendakianPage({super.key});

  @override
  State<AlatPendakianPage> createState() => _AlatPendakianPageState();
}

class _AlatPendakianPageState extends State<AlatPendakianPage> {
  // State untuk checklist (disimpan di memori untuk demo)
  final Map<String, bool> _checkedItems = {
    // Wajib Dibawa
    'KTP/SIM': false,
    'Surat Izin Mendaki': false,
    'Uang Tunai (Cash)': false,
    'Power Bank (10.000mAh+)': false,
    'Headlamp + Baterai Cadangan': false,
    'Peluit Darurat': false,
    
    // Pakaian
    'Jaket Gunung (Waterproof)': false,
    'Celana Trekking (Quick Dry)': false,
    'Kaos Kaki Wol (2 Pasang)': false,
    'Sarung Tangan & Penutup Kepala': false,
    'Jas Hujan (Ponco)': false,
    'Sandal Gunung (Untuk Istirahat)': false,
    
    // Makanan & Minuman
    'Air Mineral (Minimal 3L)': false,
    'Electrolyte Powder': false,
    'Makanan Berenergi (Energy Bar, Chiki)': false,
    'Makanan Siap Saji (Indomie, Roti)': false,
    'Cokelat/Permen': false,
    
    // Navigasi & Safety
    'Peta Fisik (Print)': false,
    'Kompas Analog': false,
    'GPS/Smartphone + Offline Maps': false,
    'Tongkat Pendakian': false,
    'Tali Rafia (5m)': false,
    'P3K Lengkap': false,
    
    // Tidur & Shelter
    'Sleeping Bag (Suhu -5°C)': false,
    'Matras (EVA Foam)': false,
    'Tenda (Jika Camping)': false,
    'Lampu Tenda': false,
  };

  @override
  Widget build(BuildContext context) {
    // Hitung progress
    final totalItems = _checkedItems.length;
    final checkedCount = _checkedItems.values.where((v) => v).length;
    final progress = totalItems > 0 ? checkedCount / totalItems : 0.0;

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
                    "Alat Pendakian",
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

            // ===== CONTENT DENGAN PADDING KONSISTEN 24px =====
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  // ===== PROGRESS BAR =====
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Persiapan Pendakian",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF112D4E),
                            ),
                          ),
                          Text(
                            "${(progress * 100).toInt()}% Selesai",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3F72AF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: const Color(0xFFDBE2EF),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3F72AF)),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ===== CHECKLIST =====
                  _buildCategory(
                    title: "Wajib Dibawa",
                    icon: Icons.verified,
                    iconColor: const Color(0xFF3F72AF),
                    items: [
                      'KTP/SIM',
                      'Surat Izin Mendaki',
                      'Uang Tunai (Cash)',
                      'Power Bank (10.000mAh+)',
                      'Headlamp + Baterai Cadangan',
                      'Peluit Darurat',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCategory(
                    title: "Pakaian",
                    icon: Icons.checkroom,
                    iconColor: const Color(0xFF1560BD),
                    items: [
                      'Jaket Gunung (Waterproof)',
                      'Celana Trekking (Quick Dry)',
                      'Kaos Kaki Wol (2 Pasang)',
                      'Sarung Tangan & Penutup Kepala',
                      'Jas Hujan (Ponco)',
                      'Sandal Gunung (Untuk Istirahat)',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCategory(
                    title: "Makanan & Minuman",
                    icon: Icons.restaurant,
                    iconColor: const Color(0xFF00695C),
                    items: [
                      'Air Mineral (Minimal 3L)',
                      'Electrolyte Powder',
                      'Makanan Berenergi (Energy Bar, Chiki)',
                      'Makanan Siap Saji (Indomie, Roti)',
                      'Cokelat/Permen',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCategory(
                    title: "Navigasi & Safety",
                    icon: Icons.compass_calibration,
                    iconColor: const Color(0xFFD32F2F),
                    items: [
                      'Peta Fisik (Print)',
                      'Kompas Analog',
                      'GPS/Smartphone + Offline Maps',
                      'Tongkat Pendakian',
                      'Tali Rafia (5m)',
                      'P3K Lengkap',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCategory(
                    title: "Tidur & Shelter",
                    icon: Icons.bed,
                    iconColor: const Color(0xFF6A1B9A),
                    items: [
                      'Sleeping Bag (Suhu -5°C)',
                      'Matras (EVA Foam)',
                      'Tenda (Jika Camping)',
                      'Lampu Tenda',
                    ],
                  ),
                  const SizedBox(height: 40), // Spasi bawah untuk FAB
                ],
              ),
            ),
          ],
        ),
      ),
      // Floating action button untuk reset (posisi tetap di kanan bawah)
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3F72AF),
        onPressed: _showResetDialog,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildCategory({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header kategori
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                  ),
                ),
                const Spacer(),
                // Select all button
                IconButton(
                  icon: const Icon(Icons.check_box_outlined, size: 20),
                  color: iconColor,
                  onPressed: () {
                    setState(() {
                      for (final item in items) {
                        _checkedItems[item] = true;
                      }
                    });
                  },
                  tooltip: 'Pilih Semua',
                ),
              ],
            ),
          ),
          
          // Daftar item
          Column(
            children: items.map((item) {
              final isChecked = _checkedItems[item] ?? false;
              return CheckboxListTile(
                title: Text(
                  item,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isChecked 
                        ? const Color(0xFF112D4E).withOpacity(0.6) 
                        : const Color(0xFF112D4E),
                    decoration: isChecked ? TextDecoration.lineThrough : TextDecoration.none,
                  ),
                ),
                value: isChecked,
                onChanged: (value) {
                  setState(() {
                    _checkedItems[item] = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: const Color(0xFF3F72AF),
                checkColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                dense: true,
                secondary: isChecked
                    ? Icon(Icons.check_circle, color: const Color(0xFF3F72AF), size: 20)
                    : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Reset Checklist?",
          style: TextStyle(
            color: Color(0xFF112D4E),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          "Semua centang akan dihapus. Apakah Anda yakin ingin mengatur ulang checklist?",
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Batal",
              style: TextStyle(color: Color(0xFF112D4E)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _checkedItems.forEach((key, value) => _checkedItems[key] = false);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F72AF),
            ),
            child: const Text("Ya, Reset"),
          ),
        ],
      ),
    );
  }
}