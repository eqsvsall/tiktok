import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

String safeName(String s) {
  final r = s.replaceAll(RegExp(r'[^\w]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return r.isEmpty ? 'tiktok' : (r.length > 30 ? r.substring(0, 30) : r);
}

String fmtSize(int b) =>
    b > 1048576 ? '${(b / 1048576).toStringAsFixed(1)} MB' : '${(b / 1024).round().clamp(1, 999999)} KB';

class HomePage extends StatefulWidget {
  final AppStore store;
  const HomePage(this.store, {super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _ctl = TextEditingController();
  final _sc = ScrollController();

  TikInfo? _info;
  String? _err, _errTitle;
  bool _loading = false;
  String? _busy;
  double _prog = -1;
  bool _btnLoading = false;

  @override
  void dispose() {
    _ctl.dispose();
    _sc.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final t = data?.text?.trim() ?? '';
    if (t.isNotEmpty) {
      setState(() => _ctl.text = t);
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _fetch() async {
    FocusScope.of(context).unfocus();
    final link = RegExp(r'https?://\S+').firstMatch(_ctl.text.trim())?.group(0) ?? '';
    setState(() {
      _info = null;
      _err = null;
    });
    if (link.isEmpty) {
      return setState(() {
        _errTitle = 'Link kosong';
        _err = 'Tempel link TikTok dulu ya.';
      });
    }
    if (!RegExp(r'tiktok\.com', caseSensitive: false).hasMatch(link)) {
      return setState(() {
        _errTitle = 'Link tidak valid';
        _err = 'Link harus dari TikTok (tiktok.com / vt.tiktok.com).';
      });
    }
    _ctl.text = link;
    setState(() => _loading = true);
    try {
      final i = await Api.info(link);
      if (!mounted) return;
      setState(() => _info = i);
      await Future.delayed(const Duration(milliseconds: 120));
      if (_sc.hasClients && mounted) {
        _sc.animateTo(320, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errTitle = 'Gagal mengambil video';
          _err = '${e.toString().replaceFirst('Exception: ', '')} — cek link-nya atau coba lagi.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _dl(String kind, List<String> urls, String key) async {
    if (_busy != null || urls.isEmpty || _info == null) return;
    final info = _info!;
    final name = '${safeName(info.username)}_${DateTime.now().millisecondsSinceEpoch}.${kExt[kind] ?? 'bin'}';
    setState(() {
      _busy = key;
      _prog = -1;
      _btnLoading = true;
    });
    try {
      final f = await Api.fetchFile(urls, name: name, onProgress: (p) {
        if (mounted) setState(() => _prog = p);
      });
      final size = await f.length();
      final saved = await Api.saveToDevice(kind == 'mp4wm' ? 'mp4' : kind, f, name);
      if (!saved) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dibatalkan')));
        }
        return;
      }
      if (widget.store.autosave) {
        await widget.store.add(
          HistItem(
            id: '${info.username}_${info.src.hashCode.abs()}',
            kind: kind == 'mp4wm' ? 'mp4' : kind,
            user: info.username,
            src: info.src,
            duration: info.duration,
            ts: DateTime.now().millisecondsSinceEpoch,
            size: size,
          ),
          f,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(kind == 'mp3' ? 'Audio tersimpan' : 'Tersimpan ke galeri'),
            backgroundColor: context.c.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = null;
          _prog = -1;
          _btnLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = MediaQuery.of(context).padding.top;
    return ListView(
      controller: _sc,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: EdgeInsets.fromLTRB(20, top + 16, 20, 120),
      children: [
        FadeSlide(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [c.primary, c.primary.withValues(alpha: 0.7)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.download_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TiktokDL', style: Theme.of(context).textTheme.titleLarge),
                  Text('Tanpa watermark · HD · MP3', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FadeSlide(
          delayMs: 60,
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tempel link TikTok', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctl,
                        style: TextStyle(color: c.ink, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'https://vt.tiktok.com/...',
                          hintStyle: TextStyle(color: c.muted),
                          filled: true,
                          fillColor: c.surface2,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _fetch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: c.surface2,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _paste,
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(Icons.content_paste_rounded, color: c.primary, size: 22),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppButton(
                  _loading ? 'Memuat...' : 'Ambil video',
                  icon: Icons.search_rounded,
                  loading: _loading,
                  onTap: _loading ? null : _fetch,
                ),
              ],
            ),
          ),
        ),
        if (_err != null) ...[
          const SizedBox(height: 16),
          FadeSlide(
            child: GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline_rounded, color: c.danger, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_errTitle ?? 'Error', style: TextStyle(fontWeight: FontWeight.w700, color: c.danger)),
                        const SizedBox(height: 4),
                        Text(_err!, style: TextStyle(color: c.muted, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (_info != null) ...[
          const SizedBox(height: 20),
          FadeSlide(child: _resultCard(_info!)),
        ],
        const SizedBox(height: 24),
        FadeSlide(
          delayMs: 100,
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cara pakai', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
                for (final (i, t) in [
                  'Buka TikTok, tekan Bagikan → Salin tautan.',
                  'Tempel di kotak di atas (atau ikon paste).',
                  'Pilih MP4 / MP3, selesai.',
                ].indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w700, color: c.primary, fontSize: 13)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(t, style: TextStyle(color: c.ink, fontSize: 15, height: 1.35))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultCard(TikInfo r) {
    final c = context.c;
    final preview = r.nowm.isNotEmpty
        ? r.nowm.first
        : (r.wm.isNotEmpty ? r.wm.first : null);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (r.avatar != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Image.network(r.avatar!, width: 44, height: 44, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => CircleAvatar(backgroundColor: c.surface2, child: Icon(Icons.person, color: c.muted))),
                )
              else
                CircleAvatar(backgroundColor: c.surface2, child: Icon(Icons.person, color: c.muted)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('@${r.username.isEmpty ? 'tiktok' : r.username}',
                        style: TextStyle(fontWeight: FontWeight.w700, color: c.ink, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      [if (r.duration != null) r.duration!, r.views, '${r.likes} likes'].join(' · '),
                      style: TextStyle(color: c.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              ChipTag(r.type == 'slideshow' ? 'Slideshow' : 'Video'),
            ],
          ),
          if (r.title.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(r.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.ink, fontSize: 14, height: 1.35)),
          ],
          const SizedBox(height: 14),
          if (r.slides.isNotEmpty) ...[
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: r.slides.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final s = r.slides[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Image.network(s.url, width: 120, height: 160, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 120, color: c.surface2)),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: _busy != null ? null : () => _dl('img', [s.url], 'img$i'),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(999)),
                              child: const Icon(Icons.download_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ] else if (preview != null) ...[
            VideoBox(url: preview),
            const SizedBox(height: 14),
          ],
          if (r.nowm.isEmpty && r.wm.isEmpty && r.mp3.isEmpty && r.slides.isEmpty)
            Text('Link download tidak ditemukan', style: TextStyle(color: c.muted))
          else ...[
            if (r.nowm.isNotEmpty)
              AppButton(
                'MP4 tanpa watermark',
                icon: Icons.hd_rounded,
                color: c.success,
                loading: _busy == 'mp4',
                onTap: _busy != null ? null : () => _dl('mp4', r.nowm, 'mp4'),
              ),
            if (r.wm.isNotEmpty) ...[
              const SizedBox(height: 10),
              AppButton(
                'MP4 dengan watermark',
                icon: Icons.movie_outlined,
                color: c.warning,
                outlined: true,
                loading: _busy == 'mp4wm',
                onTap: _busy != null ? null : () => _dl('mp4wm', r.wm, 'mp4wm'),
              ),
            ],
            if (r.mp3.isNotEmpty) ...[
              const SizedBox(height: 10),
              AppButton(
                'MP3 audio',
                icon: Icons.music_note_rounded,
                color: c.primary,
                outlined: true,
                loading: _busy == 'mp3',
                onTap: _busy != null ? null : () => _dl('mp3', r.mp3, 'mp3'),
              ),
            ],
          ],
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _busy == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_prog >= 1 ? 'Selesai' : 'Mengunduh...', style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
                        const SizedBox(height: 8),
                        SoftProgress(value: _prog),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => launchUrl(Uri.parse(r.src), mode: LaunchMode.externalApplication),
            icon: Icon(Icons.open_in_new_rounded, size: 16, color: c.muted),
            label: Text('Buka di TikTok', style: TextStyle(color: c.muted, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
