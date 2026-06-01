import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notifikasi_page.dart';
import '../service/supabase_service.dart';
import 'pos_izin_page.dart';
import 'mountain_detail_page.dart';

class TicketMasukPage extends StatefulWidget {
  const TicketMasukPage({super.key});
  @override
  State<TicketMasukPage> createState() => _TicketMasukPageState();
}

class _TicketMasukPageState extends State<TicketMasukPage> {
  List<Map<String, dynamic>> _mountains = [];
  bool _loading = true;
  String _selectedProvinsi = 'Semua Provinsi';

  static const _navy  = Color(0xFF0B1F3A);
  static const _blue  = Color(0xFF1E4D8C);
  static const _accent = Color(0xFF4A9EFF);
  static const _surface = Color(0xFFF0F4FA);

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    try {
      final data = await SupabaseService.getMountains();
      if (mounted) setState(() { _mountains = data; _loading = false; });
    } catch (e) {
      debugPrint('Error fetch mountains: $e');
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
      }
    }
  }

  List<String> get _provinsiList {
    final set = <String>{'Semua Provinsi'};
    for (final m in _mountains) set.add(m['provinsi'] ?? '');
    return set.toList();
  }

  List<Map<String, dynamic>> get _filtered => _selectedProvinsi == 'Semua Provinsi'
      ? _mountains
      : _mountains.where((m) => m['provinsi'] == _selectedProvinsi).toList();

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0, i)}.${s.substring(i)}'; i -= 3; }
    return s;
  }

  Color _tipeColor(String t) {
    switch (t.toLowerCase()) {
      case 'pemula':  return const Color(0xFF22C55E);
      case 'ahli':    return const Color(0xFFEF4444);
      default:        return const Color(0xFFF97316);
    }
  }

  void _showBookingDialog(Map<String, dynamic> g) {
    int jumlah = 1;
    DateTime? tanggal;
    final harga    = g['price_ticket'] as int? ?? 0;
    final kuotaMax = g['kuota_per_hari'] as int? ?? 100;
    int kuotaTersedia = kuotaMax;
    bool saving = false, loadingKuota = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSS) {
        return Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 28, bottom: MediaQuery.of(ctx).viewInsets.bottom + 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Handle bar
            Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: const Color(0xFFDBE2EF), borderRadius: BorderRadius.circular(2)))),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g['nama'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _navy)),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.location_on_rounded, size: 13, color: _accent),
                  const SizedBox(width: 4),
                  Text(g['lokasi'] ?? '', style: TextStyle(fontSize: 13, color: _navy.withOpacity(0.6))),
                ]),
              ])),
              IconButton(icon: const Icon(Icons.close_rounded, color: Colors.grey), onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 24),

            // Tanggal
            const Text('Tanggal Pendakian', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _navy)),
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
                    final result = await SupabaseService.getAvailableQuota(mountainId: g['id'], tanggal: picked);
                    setSS(() {
                      kuotaTersedia = result; loadingKuota = false;
                      if (jumlah > kuotaTersedia) jumlah = kuotaTersedia < 1 ? 1 : kuotaTersedia;
                    });
                  } catch (_) { setSS(() => loadingKuota = false); }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _surface,
                  border: Border.all(color: tanggal == null ? const Color(0xFFDBE2EF) : _accent, width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_month_rounded, color: _blue, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    tanggal == null ? 'Pilih tanggal...'
                      : '${tanggal!.day.toString().padLeft(2, "0")}/${tanggal!.month.toString().padLeft(2, "0")}/${tanggal!.year}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                      color: tanggal == null ? Colors.grey : _navy),
                  ),
                ]),
              ),
            ),
            if (tanggal != null) ...[
              const SizedBox(height: 8),
              loadingKuota
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _blue))
                : Row(children: [
                    Icon(Icons.people_rounded, size: 14, color: kuotaTersedia == 0 ? Colors.red : _blue),
                    const SizedBox(width: 6),
                    Text(
                      kuotaTersedia == 0 ? 'Kuota habis untuk tanggal ini' : 'Sisa kuota: $kuotaTersedia orang',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: kuotaTersedia == 0 ? Colors.red : _blue),
                    ),
                  ]),
            ],
            const SizedBox(height: 20),

            // Jumlah tiket
            const Text('Jumlah Tiket', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _navy)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                IconButton(
                  onPressed: () { if (jumlah > 1) setSS(() => jumlah--); },
                  icon: const Icon(Icons.remove_circle_outline_rounded, color: _blue, size: 28),
                ),
                Expanded(child: Center(child: Text('$jumlah Tiket',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _navy)))),
                IconButton(
                  onPressed: () { if (jumlah < kuotaTersedia) setSS(() => jumlah++); },
                  icon: const Icon(Icons.add_circle_outline_rounded, color: _blue, size: 28),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            // Total
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: _navy.withOpacity(0.05), borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _navy)),
                Text('Rp ${_formatRupiah(harga * jumlah)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _blue)),
              ]),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                ),
                onPressed: saving ? null : () async {
                  if (tanggal == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pilih tanggal terlebih dahulu'), backgroundColor: Colors.red));
                    return;
                  }
                  if (SupabaseService.currentUser == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Masuk terlebih dahulu untuk memesan'), backgroundColor: Colors.red));
                    return;
                  }
                  setSS(() => saving = true);
                  try {
                    final result = await Supabase.instance.client.rpc('book_by_mountain_name', params: {
                      'p_nama': g['nama'],
                      'p_tanggal': '${tanggal!.year}-${tanggal!.month.toString().padLeft(2,"0")}-${tanggal!.day.toString().padLeft(2,"0")}',
                      'p_jumlah': jumlah,
                      'p_total': harga * jumlah,
                    });
                    if (mounted) {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => PosIzinPage(
                        mountainName: g['nama'] ?? '',
                        lokasi: g['lokasi'] ?? '',
                        tanggal: '${tanggal!.day}/${tanggal!.month}/${tanggal!.year}',
                        jumlahTiket: jumlah,
                        totalHarga: harga * jumlah,
                        bookingId: result.toString(),
                      )));
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Pemesanan gagal: $e'), backgroundColor: Colors.red));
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

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 16, 18),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [_navy, _blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
          ),
          child: Row(children: [
            Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18), onPressed: () => Navigator.pop(context)),
            ),
            const SizedBox(width: 12),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Tiket Masuk', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
              Text('Pilih destinasi pendakianmu', style: TextStyle(fontSize: 12, color: Color(0xFFABC4E8))),
            ]),
            const Spacer(),
            Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: IconButton(
                icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 22),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifikasiPage())),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        // Filter provinsi
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedProvinsi,
                items: _provinsiList.map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p, style: const TextStyle(fontSize: 14, color: _navy, fontWeight: FontWeight.w600)),
                )).toList(),
                onChanged: (v) { if (v != null) setState(() => _selectedProvinsi = v); },
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _blue),
                dropdownColor: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : filtered.isEmpty
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.search_off_rounded, size: 60, color: Color(0xFFDBE2EF)),
                const SizedBox(height: 12),
                const Text('Gunung tidak ditemukan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _navy)),
                Text('Coba pilih provinsi lain', style: TextStyle(fontSize: 13, color: _navy.withOpacity(0.5))),
              ]))
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, i) {
                  final g    = filtered[i];
                  final harga = g['price_ticket'] as int? ?? 0;
                  final kuota = g['kuota_per_hari'] as int? ?? 0;
                  final tipe  = g['tingkat_kesulitan'] as String? ?? '';
                  return Material(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MountainDetailPage(
                        title: g['nama'] ?? '', lokasi: g['lokasi'] ?? '', imagePath: g['image_url'] ?? '',
                        ketinggian: g['ketinggian'] ?? 0, tingkatKesulitan: tipe, deskripsi: g['deskripsi'] ?? '',
                        cuaca: [], latitude: (g['latitude'] as num?)?.toDouble(), longitude: (g['longitude'] as num?)?.toDouble(),
                      ))),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: (g['image_url'] != null && g['image_url'].toString().startsWith('http'))
                              ? Image.network(g['image_url'], height: 160, width: double.infinity, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(height: 160, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape_rounded, size: 60, color: Color(0xFF3F72AF))))
                              : Image.asset(g['image_url'] ?? 'assets/images/GunungBromo.jpg', height: 160, width: double.infinity, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(height: 160, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape_rounded, size: 60, color: Color(0xFF3F72AF)))),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(g['nama'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _navy, letterSpacing: -0.3)),
                              const SizedBox(height: 5),
                              Row(children: [
                                const Icon(Icons.location_on_rounded, size: 14, color: _accent),
                                const SizedBox(width: 4),
                                Text(g['lokasi'] ?? '', style: TextStyle(fontSize: 13, color: _navy.withOpacity(0.7))),
                              ]),
                              const SizedBox(height: 10),
                              Row(children: [
                                _chip(Icons.terrain_rounded, '${g["ketinggian"]} mdpl', _blue),
                                const SizedBox(width: 10),
                                _chip(Icons.signal_cellular_alt_rounded, tipe, _tipeColor(tipe)),
                                const SizedBox(width: 10),
                                _chip(Icons.people_rounded, '$kuota tersedia', kuota > 10 ? _blue : Colors.red),
                              ]),
                              const SizedBox(height: 14),
                              Row(children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Mulai dari', style: TextStyle(fontSize: 12, color: _navy.withOpacity(0.5))),
                                  Text('Rp ${_formatRupiah(harga)}',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _blue)),
                                ]),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => _showBookingDialog(g),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [_navy, _blue]),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                      Icon(Icons.confirmation_number_rounded, size: 16, color: Colors.white),
                                      SizedBox(width: 6),
                                      Text('Pesan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ]),
                                  ),
                                ),
                              ]),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  );
                },
              )),
      ])),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 13, color: color),
    const SizedBox(width: 4),
    Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
  ]);
}