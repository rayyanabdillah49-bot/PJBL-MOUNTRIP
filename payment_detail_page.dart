import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../service/supabase_service.dart';
import 'payment_success_page.dart';

class PaymentDetailPage extends StatefulWidget {
  final String mountainName;
  final String lokasi;
  final String tanggal;
  final int jumlahTiket;
  final int totalHarga;
  final String bookingId;
  final String paymentMethod;

  const PaymentDetailPage({
    super.key,
    required this.mountainName,
    required this.lokasi,
    required this.tanggal,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.bookingId,
    required this.paymentMethod,
  });

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  bool _loading = false;
  // Nomor VA simulasi
  final String _vaNumber = '8277 0812 3456 7890';
  int _countdown = 900; // 15 menit dalam detik

  String get _formatCountdown {
    final m = (_countdown ~/ 60).toString().padLeft(2, '0');
    final s = (_countdown % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0,i)}.${s.substring(i)}'; i -= 3; }
    return 'Rp $s';
  }

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _countdown--);
      return _countdown > 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: Color(0xFF112D4E),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22)),
          ),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            const SizedBox(width: 8),
            const Text('Detail Pembayaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          ]),
        ),

        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [

          // Timer countdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.orange.withOpacity(0.4))),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.timer, color: Colors.orange, size: 22),
              const SizedBox(width: 10),
              Text('Selesaikan pembayaran dalam ', style: TextStyle(fontSize: 14, color: Colors.orange.shade800)),
              Text(_formatCountdown, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.orange.shade800)),
            ]),
          ),

          const SizedBox(height: 20),

          // Metode & nomor VA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0,3), color: Colors.black.withOpacity(0.06))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.paymentMethod, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
              const SizedBox(height: 12),
              const Text('Nomor Virtual Account', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_vaNumber, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF112D4E), letterSpacing: 1.5)),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _vaNumber.replaceAll(' ', '')));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor VA disalin!'), backgroundColor: Color(0xFF3F72AF)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF3F72AF).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Salin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF3F72AF))),
                  ),
                ),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Detail pesanan
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0,3), color: Colors.black.withOpacity(0.06))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Detail Pesanan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              _row('ID Booking', widget.bookingId.substring(0,8).toUpperCase()),
              const SizedBox(height: 8),
              _row('Gunung', widget.mountainName),
              const SizedBox(height: 8),
              _row('Tanggal', widget.tanggal),
              const SizedBox(height: 8),
              _row('Jumlah', '${widget.jumlahTiket} tiket'),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total Bayar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
                Text(_formatRupiah(widget.totalHarga), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Cara pembayaran
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFDBE2EF).withOpacity(0.5), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Cara Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
              const SizedBox(height: 10),
              _step('1', 'Buka aplikasi mobile banking atau ATM'),
              _step('2', 'Pilih menu Transfer / Virtual Account'),
              _step('3', 'Masukkan nomor VA di atas'),
              _step('4', 'Konfirmasi jumlah pembayaran'),
              _step('5', 'Selesaikan transaksi'),
            ]),
          ),

          const SizedBox(height: 24),
        ])),

        // Tombol konfirmasi
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F72AF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onPressed: _loading ? null : () async {
                setState(() => _loading = true);
                try {
                  await SupabaseService.savePayment(
                    amount: widget.totalHarga,
                    paymentMethod: widget.paymentMethod,
                    bookingId: widget.bookingId,
                  );
                  await SupabaseService.updateBookingStatus(widget.bookingId, 'pending');
                  await SupabaseService.addNotification(
                    judul: 'Pembayaran Terkirim! 🎉',
                    pesan: 'Pembayaran tiket ${widget.mountainName} sebesar ${_formatRupiah(widget.totalHarga)} sedang diverifikasi admin.',
                  );
                } catch (_) {}
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => PaymentSuccessPage(
                    mountainName: widget.mountainName,
                    tanggal: widget.tanggal,
                    jumlahTiket: widget.jumlahTiket,
                    totalHarga: widget.totalHarga,
                    bookingId: widget.bookingId,
                  )),
                  (route) => route.isFirst,
                );
              },
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Saya Sudah Bayar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ),
      ])),
    );
  }

  Widget _row(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.7))),
      Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF112D4E))),
    ],
  );

  Widget _step(String num, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 22, height: 22,
        decoration: const BoxDecoration(color: Color(0xFF3F72AF), shape: BoxShape.circle),
        child: Center(child: Text(num, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700))),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF112D4E), height: 1.4))),
    ]),
  );
}