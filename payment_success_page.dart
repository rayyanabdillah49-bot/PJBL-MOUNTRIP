import 'package:flutter/material.dart';
import 'home_page.dart';
import 'pesanan_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String mountainName;
  final String tanggal;
  final int jumlahTiket;
  final int totalHarga;
  final String bookingId;

  const PaymentSuccessPage({
    super.key,
    required this.mountainName,
    required this.tanggal,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.bookingId,
  });

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0,i)}.${s.substring(i)}'; i -= 3; }
    return 'Rp $s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 24), children: [
          const SizedBox(height: 40),

          // Animasi sukses
          Center(child: Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFFF9800).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.hourglass_top_rounded, size: 80, color: Color(0xFFFF9800)),
          )),

          const SizedBox(height: 24),

          const Text('Pembayaran Terkirim!', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
          const SizedBox(height: 8),
          const Text('Pembayaran kamu sedang diverifikasi oleh admin.\nTiket aktif setelah dikonfirmasi.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5)),

          const SizedBox(height: 32),

          // Kartu tiket
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(blurRadius: 12, offset: const Offset(0,4), color: Colors.black.withOpacity(0.08))],
            ),
            child: Column(children: [
              // Header tiket
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF112D4E), borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  const Icon(Icons.landscape, color: Colors.white, size: 36),
                  const SizedBox(height: 8),
                  Text(mountainName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('E-Ticket Pendakian', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
                ]),
              ),

              const SizedBox(height: 16),

              _row('ID Booking', bookingId.substring(0,8).toUpperCase()),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              _row('Tanggal Pendakian', tanggal),
              const SizedBox(height: 8),
              _row('Jumlah Tiket', '$jumlahTiket orang'),
              const SizedBox(height: 8),
              _row('Status', '⏳ Menunggu Konfirmasi Admin'),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total Dibayar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
                Text(_formatRupiah(totalHarga), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
              ]),

              const SizedBox(height: 16),

              // Info menunggu konfirmasi
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFF9800).withOpacity(0.4))),
                child: Row(children: [
                  const Icon(Icons.info_outline, color: Color(0xFFFF9800), size: 22),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('QR tiket akan tersedia setelah admin mengkonfirmasi pembayaran kamu.', style: TextStyle(fontSize: 13, color: Color(0xFF795548), height: 1.4))),
                ]),
              ),
            ]),
          ),

          const SizedBox(height: 32),
        ])),

        // Tombol aksi
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F72AF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PesananPage())),
                child: const Text('Lihat Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF3F72AF), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomePage()), (r) => false),
                child: const Text('Kembali ke Beranda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF3F72AF))),
              ),
            ),
          ]),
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
}