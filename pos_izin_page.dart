import 'package:flutter/material.dart';
import 'data_diri_page.dart';
import '../service/supabase_service.dart';

class PosIzinPage extends StatefulWidget {
  final String mountainName;
  final String lokasi;
  final String tanggal;
  final int jumlahTiket;
  final int totalHarga;
  final String bookingId;

  const PosIzinPage({
    super.key,
    required this.mountainName,
    required this.lokasi,
    required this.tanggal,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.bookingId,
  });

  @override
  State<PosIzinPage> createState() => _PosIzinPageState();
}

class _PosIzinPageState extends State<PosIzinPage> {
  final _posMasukCtrl  = TextEditingController();
  final _posKeluarCtrl = TextEditingController();
  String _jalurMasuk  = '';
  String _jalurKeluar = '';

  // Jalur populer per gunung
  static const Map<String, List<String>> _jalurMap = {
    'Gunung Rinjani':  ['Senaru', 'Sembalun', 'Tete Batu'],
    'Gunung Bromo':    ['Cemoro Lawang', 'Wonokitri', 'Coban Trisula'],
    'Gunung Semeru':   ['Ranu Pani', 'Tumpang'],
    'Gunung Merapi':   ['Selo', 'Sapuangin', 'Balerante', 'Kinahrejo'],
    'Kawah Ijen':      ['Paltuding', 'Jampit'],
    'Gunung Batur':    ['Toya Bungkah', 'Pura Jati', 'Songan'],
  };

  List<String> get _jalurOptions => _jalurMap[widget.mountainName] ?? ['Pos Utama'];

  @override
  void initState() {
    super.initState();
    if (_jalurOptions.isNotEmpty) {
      _jalurMasuk  = _jalurOptions.first;
      _jalurKeluar = _jalurOptions.first;
    }
  }

  @override
  void dispose() {
    _posMasukCtrl.dispose();
    _posKeluarCtrl.dispose();
    super.dispose();
  }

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
            const Text('Pos Perizinan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          ]),
        ),

        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          // Step indicator
          _buildSteps(1),
          const SizedBox(height: 24),

          // Info gunung
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF3F72AF).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.landscape, color: Color(0xFF3F72AF), size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.mountainName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
                Text('${widget.tanggal} • ${widget.jumlahTiket} orang', style: const TextStyle(fontSize: 13, color: Color(0xFF3F72AF))),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          // Jalur Masuk
          _label('Jalur / Pos Masuk'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _jalurMasuk.isEmpty ? null : _jalurMasuk,
                isExpanded: true,
                hint: const Text('Pilih jalur masuk'),
                items: _jalurOptions.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                onChanged: (v) => setState(() => _jalurMasuk = v ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _posMasukCtrl,
            decoration: _inputDeco('Catatan pos masuk (opsional)', Icons.login),
          ),
          const SizedBox(height: 20),

          // Jalur Keluar
          _label('Jalur / Pos Keluar'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _jalurKeluar.isEmpty ? null : _jalurKeluar,
                isExpanded: true,
                hint: const Text('Pilih jalur keluar'),
                items: _jalurOptions.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                onChanged: (v) => setState(() => _jalurKeluar = v ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _posKeluarCtrl,
            decoration: _inputDeco('Catatan pos keluar (opsional)', Icons.logout),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: const Row(children: [
              Icon(Icons.info_outline, color: Colors.orange, size: 18),
              SizedBox(width: 8),
              Expanded(child: Text('Data ini digunakan untuk keperluan keselamatan dan perizinan resmi pendakian.', style: TextStyle(fontSize: 12, color: Colors.orange, height: 1.4))),
            ]),
          ),
          const SizedBox(height: 80),
        ])),
      ])),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3F72AF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: _jalurMasuk.isEmpty || _jalurKeluar.isEmpty ? null : () async {
            final jalurMasuk = _jalurMasuk + (_posMasukCtrl.text.trim().isNotEmpty ? ' - ${_posMasukCtrl.text.trim()}' : '');
            final jalurKeluar = _jalurKeluar + (_posKeluarCtrl.text.trim().isNotEmpty ? ' - ${_posKeluarCtrl.text.trim()}' : '');
            // Simpan pos perizinan, dapatkan posIzinId
            final posIzinId = await SupabaseService.savePosIzin(
              bookingId: widget.bookingId,
              mountainName: widget.mountainName,
              tanggal: widget.tanggal,
              jumlahTiket: widget.jumlahTiket,
              jalurMasuk: jalurMasuk,
              jalurKeluar: jalurKeluar,
            );
            if (!mounted) return;
            Navigator.push(context, MaterialPageRoute(builder: (_) => DataDiriPage(
              mountainName: widget.mountainName,
              lokasi: widget.lokasi,
              tanggal: widget.tanggal,
              jumlahTiket: widget.jumlahTiket,
              totalHarga: widget.totalHarga,
              bookingId: widget.bookingId,
              posIzinId: posIzinId,
              jalurMasuk: jalurMasuk,
              jalurKeluar: jalurKeluar,
            )));
          },
          child: const Text('Lanjut ke Data Diri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF112D4E)));

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
    prefixIcon: Icon(icon, color: const Color(0xFF3F72AF), size: 20),
    filled: true, fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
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
          decoration: BoxDecoration(
            color: done || active ? const Color(0xFF3F72AF) : const Color(0xFFDBE2EF),
            shape: BoxShape.circle,
          ),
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