import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../service/supabase_service.dart';
import 'ticket_masuk_page.dart';
import 'notifikasi_page.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});
  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await SupabaseService.getBookings();
    if (mounted) setState(() { _list = data; _loading = false; });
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

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Pesanan', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF112D4E))),
        content: const Text('Apakah Anda yakin ingin menghapus pesanan ini?'),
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
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan berhasil dihapus'), backgroundColor: Colors.green));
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  String get _dateLabel {
    if (_selectedDate == null) return 'Tanggal';
    final d = _selectedDate!;
    return '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
  }

  List<Map<String, dynamic>> get _filtered {
    if (_selectedDate == null) return _list;
    return _list.where((b) {
      final t = DateTime.tryParse(b['tanggal'] ?? '');
      if (t == null) return false;
      return t.year == _selectedDate!.year && t.month == _selectedDate!.month && t.day == _selectedDate!.day;
    }).toList();
  }

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0,i)}.${s.substring(i)}'; i -= 3; }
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

  void _showQR(Map<String, dynamic> b) {
    final mountain = b['mountains'] as Map<String, dynamic>? ?? {};
    final shortId  = b['id'].toString().substring(0, 8).toUpperCase();
    final qrData   = 'MOUNTRIP|$shortId|${mountain['nama'] ?? ''}|${b['tanggal'] ?? ''}|${b['jumlah_tiket'] ?? 1}';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDBE2EF), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF112D4E), borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              const Icon(Icons.landscape, color: Colors.white, size: 28),
              const SizedBox(height: 6),
              Text(mountain['nama'] ?? '-', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              Text('E-Ticket • $shortId', style: const TextStyle(fontSize: 12, color: Colors.white60)),
            ]),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5), borderRadius: BorderRadius.circular(16)),
            child: QrImageView(data: qrData, version: QrVersions.auto, size: 200, backgroundColor: Colors.white),
          ),
          const SizedBox(height: 12),
          Text('Tunjukkan QR ini ke petugas basecamp', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _infoChip(Icons.calendar_month, _formatDate(b['tanggal'] ?? '')),
            const SizedBox(width: 12),
            _infoChip(Icons.people, '${b['jumlah_tiket'] ?? 1} Orang'),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F72AF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          )),
        ]),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xFFDBE2EF), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: const Color(0xFF3F72AF)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF112D4E))),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(color: Color(0xFF112D4E), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22))),
          child: Row(children: [
            Image.asset('assets/images/logo_mountrip.png', height: 40),
            const Spacer(),
            IconButton(icon: const Icon(Icons.notifications, color: Colors.white, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifikasiPage()))),
          ]),
        ),

        // Filter tanggal
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.calendar_month, size: 18, color: Color(0xFF3F72AF)),
                  const SizedBox(width: 10),
                  Text(_dateLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF112D4E))),
                ]),
              ),
            ),
            if (_selectedDate != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _selectedDate = null),
                child: const Icon(Icons.close, size: 20, color: Colors.grey),
              ),
            ],
          ]),
        ),

        // Content
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
          : filtered.isEmpty ? _buildEmpty()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _buildCard(filtered[i]),
            )),
      ])),
    );
  }

  Widget _buildEmpty() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 80, height: 80, decoration: const BoxDecoration(color: Color(0xFFDBE2EF), shape: BoxShape.circle), child: const Icon(Icons.receipt_long_outlined, size: 40, color: Color(0xFF3F72AF))),
    const SizedBox(height: 20),
    const Text('Belum Ada Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
    const SizedBox(height: 8),
    const Text('Pesan tiket pendakian favoritmu\ndan lihat riwayat pesanan di sini', style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4), textAlign: TextAlign.center),
    const SizedBox(height: 28),
    ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F72AF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketMasukPage())).then((_) => _fetch()),
      child: const Text('Pesan Tiket Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
    ),
  ]));

  Widget _buildCard(Map<String, dynamic> b) {
    final mountain = b['mountains'] as Map<String, dynamic>? ?? {};
    final status   = b['status'] as String? ?? 'pending';
    final color    = _statusColor(status);
    final harga    = b['total_harga'] as int? ?? 0;
    final tiket    = b['jumlah_tiket'] as int? ?? 1;

    final isConfirmed = status == 'confirmed' || status == 'completed';

    return GestureDetector(
      onTap: isConfirmed ? () => _showQR(b) : null,
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0,3), color: Colors.black.withValues(alpha: 0.06))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(b['id'].toString().substring(0,8).toUpperCase(), style: TextStyle(fontSize: 12, color: const Color(0xFF112D4E).withValues(alpha: 0.6))),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Text(_statusLabel(status), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ),
            if (status == 'cancelled' || status == 'completed' || status == 'expired' || status == 'confirmed') ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _confirmDelete(b['id']),
                child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
              ),
            ],
          ]),
        ]),
        const SizedBox(height: 10),
        Text(mountain['nama'] ?? '-', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.calendar_month, size: 15, color: Color(0xFF3F72AF)),
          const SizedBox(width: 6),
          Text(_formatDate(b['tanggal'] ?? ''), style: TextStyle(fontSize: 13, color: const Color(0xFF112D4E).withValues(alpha: 0.8))),
          const SizedBox(width: 16),
          const Icon(Icons.people, size: 15, color: Color(0xFF3F72AF)),
          const SizedBox(width: 4),
          Text('$tiket orang', style: TextStyle(fontSize: 13, color: const Color(0xFF112D4E).withValues(alpha: 0.8))),
        ]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Rp ${_formatRupiah(harga)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (isConfirmed) ...[
              TextButton.icon(
                icon: const Icon(Icons.download, size: 16, color: Color(0xFF3F72AF)),
                label: const Text('Unduh', style: TextStyle(color: Color(0xFF3F72AF), fontWeight: FontWeight.w600, fontSize: 13)),
                onPressed: () => _downloadTicket(b),
              ),
              TextButton.icon(
                icon: const Icon(Icons.qr_code, size: 16, color: Color(0xFF3F72AF)),
                label: const Text('QR', style: TextStyle(color: Color(0xFF3F72AF), fontWeight: FontWeight.w600, fontSize: 13)),
                onPressed: () => _showQR(b),
              ),
            ] else if (status == 'pending') ...[
              const Row(children: [
                Icon(Icons.hourglass_top, size: 14, color: Color(0xFFFF9800)),
                SizedBox(width: 4),
                Text('Menunggu konfirmasi admin', style: TextStyle(fontSize: 12, color: Color(0xFFFF9800), fontWeight: FontWeight.w600)),
              ]),
            ],
            if (status == 'confirmed') ...[
              const SizedBox(width: 4),
              TextButton(
                onPressed: () async {
                  await SupabaseService.cancelBooking(b['id']);
                  _fetch();
                },
                child: const Text('Batalkan', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
              ),
            ],
          ]),
        ]),
      ]),
      ),
    );
  }
}