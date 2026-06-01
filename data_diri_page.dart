import 'package:flutter/material.dart';
import 'payment_confirmation_page.dart';
import '../service/supabase_service.dart';

class DataDiriPage extends StatefulWidget {
  final String mountainName;
  final String lokasi;
  final String tanggal;
  final int jumlahTiket;
  final int totalHarga;
  final String bookingId;
  final String jalurMasuk;
  final String jalurKeluar;
  final String? posIzinId;

  const DataDiriPage({
    super.key,
    required this.mountainName,
    required this.lokasi,
    required this.tanggal,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.bookingId,
    required this.jalurMasuk,
    required this.jalurKeluar,
    this.posIzinId,
  });

  @override
  State<DataDiriPage> createState() => _DataDiriPageState();
}

class _DataDiriPageState extends State<DataDiriPage> {
  // Semua peserta (jumlahTiket orang)
  late List<Map<String, TextEditingController>> _peserta;
  int _ketuaIndex = 0; // index peserta yang jadi ketua

  final _hpCtrl           = TextEditingController();
  final _asalCtrl         = TextEditingController();
  final _kontakDaruratCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _peserta = List.generate(widget.jumlahTiket, (_) => {
      'nama': TextEditingController(),
      'nik' : TextEditingController(),
    });
    _autoFill();
  }

  Future<void> _autoFill() async {
    final profile = await SupabaseService.getProfile();
    if (profile == null || !mounted) return;
    setState(() {
      _peserta[0]['nama']!.text = profile['full_name'] ?? '';
      _peserta[0]['nik']!.text  = profile['nik'] ?? '';
      _hpCtrl.text = profile['phone_number'] ?? '';
    });
  }

  @override
  void dispose() {
    for (final p in _peserta) { p['nama']!.dispose(); p['nik']!.dispose(); }
    _hpCtrl.dispose(); _asalCtrl.dispose(); _kontakDaruratCtrl.dispose();
    super.dispose();
  }

  bool get _valid {
    for (final p in _peserta) {
      if (p['nama']!.text.trim().isEmpty) return false;
      if (p['nik']!.text.trim().length != 16) return false;
    }
    return _hpCtrl.text.trim().isNotEmpty;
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
            const Text('Data Diri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          ]),
        ),

        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          _buildSteps(2),
          const SizedBox(height: 24),

          // Ringkasan jalur
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF3F72AF).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.mountainName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
              const SizedBox(height: 4),
              Text('Masuk: ${widget.jalurMasuk}', style: const TextStyle(fontSize: 12, color: Color(0xFF3F72AF))),
              Text('Keluar: ${widget.jalurKeluar}', style: const TextStyle(fontSize: 12, color: Color(0xFF3F72AF))),
            ]),
          ),
          const SizedBox(height: 24),

          // Data semua peserta
          _sectionTitle('Data Semua Peserta (${widget.jumlahTiket} orang)'),
          const SizedBox(height: 12),
          ...List.generate(_peserta.length, (i) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    color: i == _ketuaIndex ? const Color(0xFF3F72AF) : const Color(0xFFDBE2EF),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text('${i+1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: i == _ketuaIndex ? Colors.white : const Color(0xFF112D4E)))),
                ),
                const SizedBox(width: 8),
                Text('Peserta ${i + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF3F72AF))),
                if (i == _ketuaIndex) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFF3F72AF), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Ketua', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ],
              ]),
              const SizedBox(height: 8),
              _field(_peserta[i]['nama']!, 'Nama Lengkap', Icons.person_outline, onChanged: (_) => setState(() {})),
              const SizedBox(height: 8),
              _field(_peserta[i]['nik']!, 'NIK (16 digit)', Icons.badge_outlined, keyboard: TextInputType.number, maxLength: 16, onChanged: (_) => setState(() {})),
              const SizedBox(height: 16),
            ],
          )),

          // Pilih Ketua
          _sectionTitle('Pilih Ketua Rombongan'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _ketuaIndex,
                isExpanded: true,
                items: List.generate(_peserta.length, (i) {
                  final nama = _peserta[i]['nama']!.text.trim();
                  return DropdownMenuItem(
                    value: i,
                    child: Text(nama.isEmpty ? 'Peserta ${i + 1}' : nama,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF112D4E))),
                  );
                }),
                onChanged: (v) => setState(() => _ketuaIndex = v ?? 0),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Info kontak ketua
          _sectionTitle('Kontak Ketua Rombongan'),
          const SizedBox(height: 12),
          _field(_hpCtrl, 'No. HP / WhatsApp', Icons.phone_outlined, keyboard: TextInputType.phone, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          _field(_asalCtrl, 'Kota Asal', Icons.location_city_outlined),
          const SizedBox(height: 12),
          _field(_kontakDaruratCtrl, 'Kontak Darurat (Nama - No. HP)', Icons.emergency_outlined),

          const SizedBox(height: 80),
        ])),
      ])),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _valid ? const Color(0xFF3F72AF) : Colors.grey,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: _valid ? () async {
            final ketuaData = _peserta[_ketuaIndex];
            final anggotaList = _peserta.asMap().entries
                .where((e) => e.key != _ketuaIndex)
                .map((e) => {
                  'nama': e.value['nama']!.text.trim(),
                  'nik' : e.value['nik']!.text.trim(),
                }).toList();

            await SupabaseService.saveDataDiri(
              bookingId: widget.bookingId,
              posIzinId: widget.posIzinId,
              nama: ketuaData['nama']!.text.trim(),
              nik: ketuaData['nik']!.text.trim(),
              noHp: _hpCtrl.text.trim(),
              kotaAsal: _asalCtrl.text.trim().isEmpty ? null : _asalCtrl.text.trim(),
              kontakDarurat: _kontakDaruratCtrl.text.trim().isEmpty ? null : _kontakDaruratCtrl.text.trim(),
              anggota: anggotaList,
            );
            if (!mounted) return;
            Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentConfirmationPage(
              mountainName: widget.mountainName,
              lokasi: widget.lokasi,
              tanggal: widget.tanggal,
              jumlahTiket: widget.jumlahTiket,
              totalHarga: widget.totalHarga,
              bookingId: widget.bookingId,
            )));
          } : null,
          child: const Text('Lanjut ke Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF112D4E)));

  Widget _field(TextEditingController ctrl, String hint, IconData icon, {
    TextInputType keyboard = TextInputType.text,
    int? maxLength,
    void Function(String)? onChanged,
  }) => TextField(
    controller: ctrl,
    keyboardType: keyboard,
    maxLength: maxLength,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF3F72AF), size: 20),
      counterText: '',
      filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
    ),
  );

  Widget _buildSteps(int current) {
    final steps = ['Pos Izin', 'Data Diri', 'Pembayaran'];
    return Row(children: List.generate(steps.length * 2 - 1, (i) {
      if (i.isOdd) return Expanded(child: Container(height: 2, color: i ~/ 2 < current ? const Color(0xFF3F72AF) : const Color(0xFFDBE2EF)));
      final idx = i ~/ 2;
      final done = idx < current;
      final active = idx == current - 1;
      return Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: done || active ? const Color(0xFF3F72AF) : const Color(0xFFDBE2EF), shape: BoxShape.circle),
          child: Center(child: done && !active
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : Text('${idx + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: active ? Colors.white : const Color(0xFF112D4E)))),
        ),
        const SizedBox(height: 4),
        Text(steps[idx], style: TextStyle(fontSize: 10, color: active ? const Color(0xFF3F72AF) : Colors.grey, fontWeight: active ? FontWeight.w700 : FontWeight.normal)),
      ]);
    }));
  }
}