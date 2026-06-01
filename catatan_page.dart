import 'package:flutter/material.dart';
import '../service/supabase_service.dart';
import 'notifikasi_page.dart';

class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});
  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  List<Map<String, dynamic>> _notes = [];
  bool _loading = true;
  final _titleController   = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _fetchNotes() async {
    final data = await SupabaseService.getNotes();
    if (mounted) setState(() { _notes = data; _loading = false; });
  }

  void _showForm({Map<String, dynamic>? note}) {
    _titleController.text   = note?['judul'] ?? '';
    _contentController.text = note?['isi'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: Colors.white,
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(builder: (ctx, setSS) {
          return Padding(
            padding: EdgeInsets.only(left: 16, right: 16, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(note == null ? 'Catatan Baru' : 'Edit Catatan',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleController,
                  maxLength: 50,
                  decoration: _inputDeco('Judul catatan...'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF112D4E)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 160,
                  child: TextField(
                    controller: _contentController,
                    maxLines: null, expands: true,
                    decoration: _inputDeco('Tulis catatan pendakianmu...'),
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  if (note != null) ...[
                    Expanded(child: OutlinedButton(
                      onPressed: saving ? null : () async {
                        await SupabaseService.deleteNote(note['id']);
                        if (mounted) Navigator.pop(ctx);
                        _fetchNotes();
                      },
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      child: const Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                    )),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: ElevatedButton(
                    onPressed: saving ? null : () async {
                      final judul = _titleController.text.trim().isEmpty ? 'Catatan Tanpa Judul' : _titleController.text.trim();
                      final isi   = _contentController.text.trim();
                      setSS(() => saving = true);
                      if (note == null) {
                        await SupabaseService.createNote(judul: judul, isi: isi);
                      } else {
                        await SupabaseService.updateNote(id: note['id'], judul: judul, isi: isi);
                      }
                      if (mounted) Navigator.pop(ctx);
                      _fetchNotes();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F72AF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(note == null ? 'Simpan' : 'Simpan Perubahan', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  )),
                ]),
                const SizedBox(height: 8),
              ],
            ),
          );
        });
      },
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.black38),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
  );

  String _formatDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    final now = DateTime.now();
    if (d.day == now.day && d.month == now.month && d.year == now.year) {
      return 'Hari ini, ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
    }
    return '${d.day} ${m[d.month-1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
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

        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
          : _notes.isEmpty ? _buildEmpty() : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notes.length,
              itemBuilder: (_, i) => _buildCard(_notes[i]),
            )),
      ])),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3F72AF),
        onPressed: () => _showForm(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmpty() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 80, height: 80, decoration: const BoxDecoration(color: Color(0xFFDBE2EF), shape: BoxShape.circle), child: const Icon(Icons.edit_note_outlined, size: 40, color: Color(0xFF3F72AF))),
      const SizedBox(height: 24),
      const Text('Belum ada catatan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
      const SizedBox(height: 8),
      const Text('Catat pengalaman pendakianmu di sini', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey)),
      const SizedBox(height: 32),
      ElevatedButton(
        onPressed: () => _showForm(),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F72AF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
        child: const Text('Buat Catatan Pertama', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    ]),
  ));

  Widget _buildCard(Map<String, dynamic> note) {
    final isi = (note['isi'] ?? '') as String;
    final snippet = isi.length > 80 ? '${isi.substring(0, 80)}...' : isi;
    return GestureDetector(
      onTap: () => _showForm(note: note),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDBE2EF), width: 1.5), boxShadow: [BoxShadow(blurRadius: 10, offset: const Offset(0, 4), color: Colors.black.withOpacity(0.06))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF3F72AF), shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(child: Text(note['judul'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF112D4E)))),
            Text(_formatDate(note['created_at'] ?? ''), style: const TextStyle(fontSize: 12, color: Color(0xFF3F72AF), fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 10),
          Text(snippet.isEmpty ? 'Tidak ada konten' : snippet, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.8), height: 1.4)),
        ]),
      ),
    );
  }
}
