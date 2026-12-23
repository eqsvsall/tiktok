import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'home.dart' show fmtSize;
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class HistoryPage extends StatelessWidget {
  final AppStore store;
  const HistoryPage(this.store, {super.key});

  static const _kinds = {
    'mp4': ('Video', Color(0xFF10B981)),
    'mp3': ('Audio', Color(0xFF0EA5E9)),
    'img': ('Foto', Color(0xFFF59E0B)),
  };

  Future<void> _act(BuildContext context, String act, HistItem it) async {
    final c = context.c;
    try {
      if (act == 'del') {
        await store.remove(it);
        return;
      }
      if (act == 'src') {
        await launchUrl(Uri.parse(it.src), mode: LaunchMode.externalApplication);
        return;
      }
      if (it.path == null || !File(it.path!).existsSync()) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File tidak ditemukan')));
        return;
      }
      if (act == 'open') {
        await OpenFilex.open(it.path!);
        return;
      }
      if (act == 'save') {
        final ok = await Api.saveToDevice(it.kind, File(it.path!), '${it.user}_${it.id}.${kExt[it.kind] ?? 'bin'}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok ? 'Tersimpan' : 'Dibatalkan'),
              backgroundColor: ok ? c.success : null,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = MediaQuery.of(context).padding.top;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.items;
        return ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 120),
          children: [
            Row(
              children: [
                Expanded(child: Text('Riwayat', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28))),
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Hapus semua?'),
                          content: const Text('Riwayat unduhan akan dihapus permanen.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Hapus', style: TextStyle(color: c.danger))),
                          ],
                        ),
                      );
                      if (ok == true) await store.clear();
                    },
                    child: Text('Hapus semua', style: TextStyle(color: c.danger, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              items.isEmpty ? 'Belum ada unduhan' : '${items.length} item tersimpan',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              GlassCard(
                child: Column(
                  children: [
                    Icon(Icons.history_rounded, size: 48, color: c.muted),
                    const SizedBox(height: 12),
                    Text('Riwayat kosong', style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
                    const SizedBox(height: 4),
                    Text('Unduhan akan muncul di sini', style: TextStyle(color: c.muted, fontSize: 14)),
                  ],
                ),
              )
            else
              for (final it in items) _card(context, it),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, HistItem it) {
    final c = context.c;
    final k = _kinds[it.kind] ?? ('File', c.muted);
    final d = DateTime.fromMillisecondsSinceEpoch(it.ts);
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}.${two(d.minute)}';
    final hasFile = it.path != null && File(it.path!).existsSync();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChipTag(k.$1, color: k.$2),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    it.user.isEmpty ? 'tiktok' : '@${it.user}',
                    style: TextStyle(fontWeight: FontWeight.w700, color: c.ink, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 130,
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: it.kind == 'img' && hasFile
                  ? Image.file(File(it.path!), fit: BoxFit.cover)
                  : Center(
                      child: Icon(
                        it.kind == 'mp3' ? Icons.music_note_rounded : Icons.play_circle_fill_rounded,
                        size: 48,
                        color: c.primary.withValues(alpha: 0.7),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              '$date${it.size > 0 ? ' · ${fmtSize(it.size)}' : ''}${it.duration != null ? ' · ${it.duration}' : ''}',
              style: TextStyle(color: c.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton('Buka', fontSize: 13, color: c.success, onTap: () => _act(context, 'open', it)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton('Simpan', fontSize: 13, outlined: true, color: c.primary, onTap: () => _act(context, 'save', it)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton('Sumber', fontSize: 13, outlined: true, color: c.muted, onTap: () => _act(context, 'src', it)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton('Hapus', fontSize: 13, outlined: true, color: c.danger, onTap: () => _act(context, 'del', it)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
