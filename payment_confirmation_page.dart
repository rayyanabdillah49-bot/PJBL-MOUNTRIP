import 'package:flutter/material.dart';
import 'payment_detail_page.dart';

class PaymentConfirmationPage extends StatefulWidget {
  final String mountainName;
  final String lokasi;
  final String tanggal;
  final int jumlahTiket;
  final int totalHarga;
  final String bookingId;

  const PaymentConfirmationPage({
    super.key,
    required this.mountainName,
    required this.lokasi,
    required this.tanggal,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.bookingId,
  });

  @override
  State<PaymentConfirmationPage> createState() => _PaymentConfirmationPageState();
}

class _PaymentConfirmationPageState extends State<PaymentConfirmationPage> {
  String _selectedMethod = '';
  bool _loading = false;

  String _formatRupiah(int n) {
    String s = n.toString();
    int i = s.length - 3;
    while (i > 0) { s = '${s.substring(0,i)}.${s.substring(i)}'; i -= 3; }
    return 'Rp $s';
  }

  final List<Map<String, dynamic>> _methods = [
    {'id': 'bca',      'name': 'BCA Virtual Account',    'icon': Icons.account_balance,     'color': Color(0xFF0066AE)},
    {'id': 'mandiri',  'name': 'Mandiri Virtual Account', 'icon': Icons.account_balance,     'color': Color(0xFF003D7A)},
    {'id': 'gopay',    'name': 'GoPay',                   'icon': Icons.account_balance_wallet, 'color': Color(0xFF00AED6)},
    {'id': 'qris',     'name': 'QRIS',                    'icon': Icons.qr_code,             'color': Color(0xFF112D4E)},
    {'id': 'ovo',      'name': 'OVO',                     'icon': Icons.account_balance_wallet, 'color': Color(0xFF4C3494)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: Color(0xFF112D4E),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22)),
          ),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            const SizedBox(width: 8),
            const Text('Konfirmasi Pembayaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          ]),
        ),

        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          // Ringkasan pesanan
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0,3), color: Colors.black.withOpacity(0.06))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Ringkasan Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              _row('Gunung', widget.mountainName),
              const SizedBox(height: 8),
              _row('Lokasi', widget.lokasi),
              const SizedBox(height: 8),
              _row('Tanggal', widget.tanggal),
              const SizedBox(height: 8),
              _row('Jumlah Tiket', '${widget.jumlahTiket} orang'),
              const Divider(height: 20, color: Color(0xFFDBE2EF)),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
                Text(_formatRupiah(widget.totalHarga), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF3F72AF))),
              ]),
            ]),
          ),

          const SizedBox(height: 24),

          // Pilih metode pembayaran
          const Text('Pilih Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
          const SizedBox(height: 12),

          ..._methods.map((m) => GestureDetector(
            onTap: () => setState(() => _selectedMethod = m['id']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _selectedMethod == m['id'] ? const Color(0xFF3F72AF) : const Color(0xFFDBE2EF),
                  width: _selectedMethod == m['id'] ? 2 : 1.5,
                ),
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: (m['color'] as Color).withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(m['icon'] as IconData, color: m['color'] as Color, size: 20),
                ),
                const SizedBox(width: 14),
                Text(m['name'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF112D4E))),
                const Spacer(),
                if (_selectedMethod == m['id'])
                  const Icon(Icons.check_circle, color: Color(0xFF3F72AF), size: 22),
              ]),
            ),
          )),

          const SizedBox(height: 24),
        ])),

        // Tombol bayar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedMethod.isEmpty ? Colors.grey : const Color(0xFF3F72AF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onPressed: _selectedMethod.isEmpty || _loading ? null : () async {
                setState(() => _loading = true);
                await Future.delayed(const Duration(seconds: 2)); // simulasi proses
                if (!mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentDetailPage(
                  mountainName: widget.mountainName,
                  lokasi: widget.lokasi,
                  tanggal: widget.tanggal,
                  jumlahTiket: widget.jumlahTiket,
                  totalHarga: widget.totalHarga,
                  bookingId: widget.bookingId,
                  paymentMethod: _methods.firstWhere((m) => m['id'] == _selectedMethod)['name'] as String,
                )));
                setState(() => _loading = false);
              },
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Lanjutkan Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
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
}