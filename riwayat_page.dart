import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'notifikasi_page.dart';
import '../service/supabase_service.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});
  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await SupabaseService.getBookings();
    if (mounted) setState(() { _list = data; _loading = false; });
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Riwayat', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF112D4E))),
        content: const Text('Apakah Anda yakin ingin menghapus riwayat pendakian ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _list.removeWhere((b) => b['id'] == id));
              try {
                await SupabaseService.deleteBooking(id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Riwayat berhasil dihapus'), backgroundColor: Colors.green));
                }
              } catch (e) {
                _fetch();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0, i)}.${s.substring(i)}'; i -= 3; }
    return s;
  }

  String _formatDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    return '${d.day} ${m[d.month-1]} ${d.year}';
  }

  Color _statusColor(String s) {
    if (s == 'confirmed' || s == 'completed') return const Color(0xFF4CAF50);
    if (s == 'cancelled') return const Color(0xFFF44336);
    return const Color(0xFFFF9800);
  }

  String _statusLabel(String s) {
    const map = {'confirmed':'Dikonfirmasi','completed':'Selesai','cancelled':'Dibatalkan','pending':'Menunggu'};
    return map[s] ?? s;
  }

  Future<void> _downloadTicket(Map<String, dynamic> b) async {
    final mountain = b['mountains'] as Map<String, dynamic>? ?? {};
    final shortId = b['id'].toString().substring(0, 8).toUpperCase();
    final nama = mountain['nama'] ?? '-';
    final tanggal = _formatDate(b['tanggal'] ?? '');
    final tiket = b['jumlah_tiket'] ?? 1;
    final harga = _formatRupiah(b['total_harga'] as int? ?? 0);
    final qrData = 'MOUNTRIP|$shortId|$nama|$tanggal|$tiket';

    // Render QR ke bytes dulu
    final qrPainter = QrPainter(
      data: qrData,
      version: QrVersions.auto,
      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF112D4E)),
      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF112D4E)),
    );
    final qrImage = await qrPainter.toImage(600);
    final qrBytes = (await qrImage.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

    // Buat tiket dengan QR menggunakan canvas
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const w = 900.0, h = 1200.0;
    final paint = Paint();

    // Background putih
    paint.color = Colors.white;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(40)), paint);

    // Header navy
    paint.color = const Color(0xFF112D4E);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(40, 40, w - 80, 260), const Radius.circular(28)), paint);

    // Teks header
    final tp = TextPainter(textDirection: TextDirection.ltr);

    tp.text = const TextSpan(text: '▲', style: TextStyle(color: Colors.white, fontSize: 48));
    tp.layout(); tp.paint(canvas, Offset((w - tp.width) / 2, 80));

    tp.text = TextSpan(text: nama, style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w800));
    tp.layout(maxWidth: w - 80); tp.paint(canvas, Offset((w - tp.width) / 2, 150));

    tp.text = TextSpan(text: 'E-Ticket • $shortId', style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 30));
    tp.layout(); tp.paint(canvas, Offset((w - tp.width) / 2, 220));

    // QR code image
    final codec = await ui.instantiateImageCodec(qrBytes, targetWidth: 500, targetHeight: 500);
    final frame = await codec.getNextFrame();
    canvas.drawImageRect(frame.image, Rect.fromLTWH(0, 0, frame.image.width.toDouble(), frame.image.height.toDouble()), Rect.fromLTWH((w - 500) / 2, 340, 500, 500), Paint());

    // Info rows
    void drawRow(String label, String value, double y) {
      tp.text = TextSpan(text: label, style: const TextStyle(color: Color(0xFF999999), fontSize: 32));
      tp.layout(); tp.paint(canvas, Offset(60, y));
      tp.text = TextSpan(text: value, style: const TextStyle(color: Color(0xFF112D4E), fontSize: 32, fontWeight: FontWeight.w700));
      tp.layout(); tp.paint(canvas, Offset(w - tp.width - 60, y));
    }

    // Divider
    paint.color = const Color(0xFFEEEEEE);
    canvas.drawRect(Rect.fromLTWH(40, 870, w - 80, 2), paint);

    drawRow('Tanggal', tanggal, 890);
    drawRow('Jumlah', '$tiket Orang', 950);
    drawRow('Total', 'Rp $harga', 1010);

    // Footer
    tp.text = const TextSpan(text: 'mounTrip - Explore & Discover', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 26));
    tp.layout(); tp.paint(canvas, Offset((w - tp.width) / 2, 1130));

    final picture = recorder.endRecording();
    final finalImage = await picture.toImage(w.toInt(), h.toInt());
    final finalBytes = (await finalImage.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/tiket_$shortId.png');
    await file.writeAsBytes(finalBytes);
    await Share.shareXFiles([XFile(file.path)], text: 'E-Tiket $nama - mounTrip');
  }

  void _showReviewSheet(Map<String, dynamic> b) async {
    final existing = await SupabaseService.getReview(b['id']);
    int rating = existing?['rating'] ?? 0;
    final ctrl = TextEditingController(text: existing?['komentar'] ?? '');
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDBE2EF), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Ulasan ${b['mountains']?['nama'] ?? ''}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
              onTap: () => setSt(() => rating = i + 1),
              child: Icon(i < rating ? Icons.star_rounded : Icons.star_outline_rounded, color: const Color(0xFFFF9800), size: 36),
            ))),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ceritakan pengalamanmu...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF3F72AF))),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: rating == 0 ? Colors.grey : const Color(0xFF3F72AF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () async {
                if (rating == 0) return;
                await SupabaseService.saveReview(
                  bookingId: b['id'],
                  mountainId: b['mountain_id'] ?? '',
                  rating: rating,
                  komentar: ctrl.text.trim(),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan berhasil disimpan ✅'), backgroundColor: Color(0xFF3F72AF)));
                }
              },
              child: Text(existing != null ? 'Perbarui Ulasan' : 'Kirim Ulasan', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            )),
          ]),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(color: Color(0xFF112D4E), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22))),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            const SizedBox(width: 8),
            const Text('Riwayat Pendakian', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.notifications, color: Colors.white, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifikasiPage()))),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
          : _list.isEmpty ? _buildEmpty()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: _list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, i) => _buildCard(_list[i]),
            )),
      ])),
    );
  }

  Widget _buildEmpty() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 100, height: 100, decoration: const BoxDecoration(color: Color(0xFFDBE2EF), shape: BoxShape.circle), child: const Icon(Icons.history, size: 50, color: Color(0xFF3F72AF))),
      const SizedBox(height: 28),
      const Text('Belum Ada Riwayat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF112D4E)), textAlign: TextAlign.center),
      const SizedBox(height: 12),
      const Text('Pesan tiket pendakian untuk memulai petualangan!', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5)),
    ]),
  ));

  Widget _buildCard(Map<String, dynamic> b) {
    final mountain = b['mountains'] as Map<String, dynamic>? ?? {};
    final status   = b['status'] as String? ?? 'pending';
    final color    = _statusColor(status);
    final harga    = b['total_harga'] as int? ?? 0;
    final tiket    = b['jumlah_tiket'] as int? ?? 1;
    final imagePath = mountain['image_url'] as String? ?? 'assets/images/GunungBromo.jpg';

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))]),
      child: Column(children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Image.asset(imagePath, height: 140, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 140, color: const Color(0xFFDBE2EF), child: const Icon(Icons.landscape, size: 60, color: Color(0xFF3F72AF)))),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(b['id'].toString().substring(0, 8).toUpperCase(), style: TextStyle(fontSize: 13, color: const Color(0xFF112D4E).withOpacity(0.7))),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                  child: Text(_statusLabel(status), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                ),
                if (status == 'confirmed' ||
                    status == 'completed' ||
                    status == 'cancelled' ||
                    status == 'expired' ||
                    status == 'pending') ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    onPressed: () => _confirmDelete(b['id']),
                  ),
                ],
              ]),
            ]),
            const SizedBox(height: 12),
            Text(mountain['nama'] ?? '-', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.calendar_month, size: 16, color: Color(0xFF3F72AF)),
              const SizedBox(width: 6),
              Text(_formatDate(b['tanggal'] ?? ''), style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.85))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.people, size: 16, color: Color(0xFF3F72AF)),
              const SizedBox(width: 4),
              Text('$tiket Orang', style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.85))),
              const SizedBox(width: 20),
              Text('Rp ${_formatRupiah(harga)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              if (status == 'confirmed' || status == 'completed') ...[
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.download, size: 18, color: Color(0xFF3F72AF)),
                  label: const Text('Download Tiket', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF3F72AF))),
                  onPressed: () => _downloadTicket(b),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF3F72AF)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 12)),
                )),
                if (status == 'confirmed' || status == 'completed') ...[
                  const SizedBox(width: 12),
                  Expanded(child: OutlinedButton.icon(
                    icon: const Icon(Icons.star_outline, size: 18, color: Color(0xFFFF9800)),
                    label: const Text('Beri Ulasan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFFF9800))),
                    onPressed: () => _showReviewSheet(b),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFFF9800)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  )),
                ],
              ],
            ]),
          ]),
        ),
      ]),
    );
  }
}