import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'home.dart' show fmtSize;
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

(String, Color) _kindInfo(String k) => switch (k) {
  'mp4' => ('mp4', C.mint),
  'mp4wm' => ('mp4 wm', C.yellow),
  'mp3' => ('mp3', C.peach),
  'img' => ('foto', C.pink),
  _ => ('file', C.track),
};

class HistoryPage extends StatefulWidget {
  final AppStore store;
  const HistoryPage(this.store, {super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _sc = ScrollController();
  @override
  void dispose() { _sc.dispose(); super.dispose(); }

  Future<void> _clear() async {
    if (widget.store.items.isEmpty) return toast(context, 'Riwayat sudah kosong');
    if (await confirmBox(context, 'hapus semua riwayat download?')) {
      await widget.store.clear();
      if (mounted) toast(context, 'Riwayat dihapus');
    }
  }

  Future<void> _act(String a, HistItem it) async {
    if (a == 'src') {
      await launchUrl(Uri.parse(it.src), mode: LaunchMode.externalApplication);
      return;
    }
    final exists = it.path != null && await File(it.path!).exists();
    if (a == 'open') {
      if (!exists) return toast(context, 'File sudah tidak ada');
      final r = await OpenFilex.open(it.path!);
      if (r.type != ResultType.done && mounted) toast(context, 'Tidak ada aplikasi pembuka');
      return;
    }
    if (a == 'save') {
      if (!exists) return toast(context, 'File sudah tidak ada');
      try {
        final ok = await Api.saveToDevice(it.kind, File(it.path!), it.path!.split('/').last);
        if (mounted) toast(context, ok ? 'Tersimpan' : 'Dibatalkan');
      } catch (e) {
        if (mounted) toast(context, 'Gagal menyimpan');
      }
      return;
    }
    if (await confirmBox(context, 'hapus item ini?')) {
      await widget.store.remove(it);
      if (mounted) toast(context, 'Dihapus');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final items = widget.store.items;
          final size = (MediaQuery.of(context).size.width * .17).clamp(46.0, 70.0).toDouble();
          return Stack(children: [
            DecoLayer(_sc),
            ListView(
              controller: _sc, cacheExtent: 0,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 48),
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: WordTitle([[const TW('history')]], size: size)),
                  if (items.isNotEmpty) NeoButton('hapus semua', block: false, color: C.pink, font: 16, onTap: _clear),
                ]),
                const SizedBox(height: 12),
                Reveal(delay: 300, child: Text('${items.length} file tersimpan di aplikasi ini.', style: ts(21, c: C.dim))),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  Reveal(
                    child: Container(
                      padding: const EdgeInsets.all(22), width: double.infinity, decoration: neo(c: C.bg, r: 18, sh: 0),
                      child: Column(children: [
                        Text('belum ada riwayat', style: ts(26)),
                        const SizedBox(height: 6),
                        Text('video, audio & foto yang kamu download akan muncul di sini.', style: ts(19, c: C.dim), textAlign: TextAlign.center),
                      ]),
                    ),
                  ),
                for (final it in items) _card(it),
              ],
            ),
          ]);
        },
      );

  Widget _card(HistItem it) {
    final k = _kindInfo(it.kind);
    final d = DateTime.fromMillisecondsSinceEpoch(it.ts);
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}.${two(d.minute)}';
    final hasFile = it.path != null && File(it.path!).existsSync();
    return Reveal(
      child: Container(
        margin: const EdgeInsets.only(bottom: 20), padding: const EdgeInsets.all(16), decoration: neo(r: 18, sh: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            NeoChip(k.$1, k.$2), const SizedBox(width: 10),
            Expanded(child: Text(it.user.isEmpty ? 'tiktok' : it.user, style: ts(21), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 12),
          Container(
            height: 150, width: double.infinity, decoration: neo(c: C.track, r: 12, sh: 0), clipBehavior: Clip.antiAlias,
            child: it.kind == 'img' && hasFile
                ? Image.file(File(it.path!), fit: BoxFit.cover)
                : Center(
                    child: Icon(it.kind == 'mp3' ? Icons.music_note_rounded : Icons.play_circle_fill_rounded, size: 56, color: C.ink)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(begin: const Offset(.9, .9), end: const Offset(1.08, 1.08), duration: 1400.ms, curve: Curves.easeInOut),
                  ),
          ),
          const SizedBox(height: 10),
          Text('$date${it.size > 0 ? ', ${fmtSize(it.size)}' : ''}${it.duration != null ? ', ${it.duration}' : ''}', style: ts(17, c: C.dim)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: NeoButton(it.kind == 'mp3' ? 'putar' : 'buka', color: C.mint, font: 17, onTap: () => _act('open', it))),
            const SizedBox(width: 10),
            Expanded(child: NeoButton('simpan', color: C.yellow, font: 17, onTap: () => _act('save', it))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: NeoButton('sumber', color: C.paper, font: 17, onTap: () => _act('src', it))),
            const SizedBox(width: 10),
            Expanded(child: NeoButton('hapus', color: C.pink, font: 17, onTap: () => _act('del', it))),
          ]),
        ]),
      ),
    );
  }
}
