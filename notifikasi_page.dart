import 'package:flutter/material.dart';
import '../service/supabase_service.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});
  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await SupabaseService.getNotifications();
    if (mounted) setState(() { _list = data; _loading = false; });
  }

  Future<void> _markRead(String id, int index) async {
    await SupabaseService.markNotificationRead(id);
    if (mounted) setState(() => _list[index]['is_read'] = true);
  }

  String _timeAgo(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24)   return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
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
            Image.asset('assets/images/logo_mountrip.png', height: 36),
            const Spacer(),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Notifikasi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
            if (_list.any((n) => n['is_read'] == false))
              TextButton(
                onPressed: () async {
                  for (int i = 0; i < _list.length; i++) {
                    if (_list[i]['is_read'] == false) await _markRead(_list[i]['id'], i);
                  }
                },
                child: const Text('Tandai semua dibaca', style: TextStyle(color: Color(0xFF3F72AF), fontSize: 13)),
              ),
          ]),
        ),

        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
          : _list.isEmpty ? _buildEmpty()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final n      = _list[i];
                final isRead = n['is_read'] == true;
                return GestureDetector(
                  onTap: isRead ? null : () => _markRead(n['id'], i),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isRead ? const Color(0xFFDBE2EF) : const Color(0xFF3F72AF), width: isRead ? 1 : 1.5),
                      boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.04))],
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (!isRead) ...[
                        Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 4, right: 12), decoration: const BoxDecoration(color: Color(0xFF3F72AF), shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                      ],
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(n['judul'] ?? '', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isRead ? const Color(0xFF112D4E).withOpacity(0.7) : const Color(0xFF112D4E)))),
                          Text(_timeAgo(n['created_at'] ?? ''), style: TextStyle(fontSize: 11, color: isRead ? Colors.grey : const Color(0xFF3F72AF), fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 8),
                        Text(n['pesan'] ?? '', style: TextStyle(fontSize: 13, color: const Color(0xFF112D4E).withOpacity(isRead ? 0.75 : 1), height: 1.4)),
                      ])),
                    ]),
                  ),
                );
              },
            )),
      ])),
    );
  }

  Widget _buildEmpty() => const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.notifications_none, size: 64, color: Color(0xFFDBE2EF)),
    SizedBox(height: 16),
    Text('Belum ada notifikasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF112D4E))),
    SizedBox(height: 8),
    Text('Notifikasi akan muncul di sini', style: TextStyle(fontSize: 14, color: Colors.grey)),
  ]));
}
