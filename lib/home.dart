import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

String safeName(String s) {
  final r = s.replaceAll(RegExp(r'[^\w]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return r.isEmpty ? 'tiktok' : (r.length > 30 ? r.substring(0, 30) : r);
}
String fmtSize(int b) => b > 1048576 ? '${(b / 1048576).toStringAsFixed(1)} MB' : '${(b / 1024).round().clamp(1, 999999)} KB';

class HomePage extends StatefulWidget {
  final AppStore store;
  const HomePage(this.store, {super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _ctl = TextEditingController();
  final _sc = ScrollController();
  final _kMp4 = GlobalKey<NeoButtonState>(), _kWm = GlobalKey<NeoButtonState>();
  final _kMp3 = GlobalKey<NeoButtonState>(), _kAll = GlobalKey<NeoButtonState>();
  final _kImg = <int, GlobalKey<NeoButtonState>>{};

  TikInfo? _info;
  String? _err, _errTitle;
  bool _loading = false;
  String? _busy; // kunci tombol yang sedang mengunduh
  double _prog = -1;

  @override
  void dispose() { _ctl.dispose(); _sc.dispose(); super.dispose(); }

  Future<void> _fetch() async {
    FocusScope.of(context).unfocus();
    final link = RegExp(r'https?://\S+').firstMatch(_ctl.text.trim())?.group(0) ?? '';
    setState(() { _info = null; _err = null; });
    if (link.isEmpty) return setState(() { _errTitle = 'Link kosong'; _err = 'Tempel link TikTok dulu ya.'; });
    if (!RegExp(r'tiktok\.com', caseSensitive: false).hasMatch(link)) {
      return setState(() { _errTitle = 'Link tidak valid'; _err = 'Link harus dari TikTok (tiktok.com / vt.tiktok.com).'; });
    }
    _ctl.text = link;
    setState(() => _loading = true);
    try {
      final i = await Api.info(link);
      if (!mounted) return;
      setState(() => _info = i);
      await Future.delayed(const Duration(milliseconds: 150));
      if (_sc.hasClients && mounted) {
        _sc.animateTo(380, duration: const Duration(milliseconds: 900), curve: Curves.easeInOutCubic);
      }
    } catch (e) {
      if (mounted) setState(() { _errTitle = 'Gagal mengambil video'; _err = '${e.toString().replaceFirst('Exception: ', '')} — cek link-nya atau coba lagi.'; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _paste() async {
    final d = await Clipboard.getData('text/plain');
    final t = d?.text ?? '';
    if (t.isEmpty) return toast(context, 'Clipboard kosong');
    _ctl.text = RegExp(r'https?://\S+').firstMatch(t)?.group(0) ?? t;
    if (RegExp(r'tiktok\.com', caseSensitive: false).hasMatch(t)) _fetch();
  }

  Future<bool> _dl(String kind, List<String> urls, String key, {int? idx, GlobalKey<NeoButtonState>? btn, bool single = true}) async {
    final info = _info!;
    final name = 'tiktok_${safeName(info.username)}_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}${idx != null ? '_$idx' : ''}.${kExt[kind]}';
    if (single) setState(() { _busy = key; _prog = 0; });
    final s = widget.store;
    File? file;
    try {
      file = await Api.fetchFile(urls, name: name, proxyFirst: s.proxyFirst, onProgress: (p) { if (mounted && single) setState(() => _prog = p); });
    } catch (_) {}
    if (file == null) {
      if (mounted) {
        if (single) setState(() => _busy = null);
        toast(context, 'Gagal, dibuka di browser');
      }
      launchUrl(Uri.parse(urls.first), mode: LaunchMode.externalApplication);
      return false;
    }
    try {
      final ok = await Api.saveToDevice(kind, file, name);
      if (!ok) { if (mounted) { if (single) setState(() => _busy = null); toast(context, 'Dibatalkan'); } return false; }
    } catch (e) {
      if (mounted) { if (single) setState(() => _busy = null); toast(context, 'Gagal menyimpan: ${e.toString().replaceFirst('Exception: ', '')}'); }
      return false;
    }
    final size = await file.length();
    if (s.autosave) {
      await s.add(HistItem(id: DateTime.now().millisecondsSinceEpoch.toRadixString(36), kind: kind, user: info.username,
          src: info.src, duration: info.duration, ts: DateTime.now().millisecondsSinceEpoch, size: size), file);
    }
    if (!mounted) return true;
    if (single) {
      setState(() { _prog = 1; });
      btn?.currentState?.done();
      toast(context, 'Tersimpan (${fmtSize(size)})');
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) setState(() => _busy = null);
    }
    return true;
  }

  Future<void> _all() async {
    final sl = _info!.slides;
    setState(() { _busy = 'all'; _prog = 0; });
    var n = 0;
    for (var i = 0; i < sl.length; i++) {
      if (await _dl('img', [sl[i].url], 'all', idx: sl[i].index, single: false)) n++;
      if (mounted) setState(() => _prog = (i + 1) / sl.length);
    }
    if (!mounted) return;
    _kAll.currentState?.done();
    toast(context, '$n foto tersimpan');
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final size = (w * .155).clamp(44.0, 66.0).toDouble();
    return Stack(children: [
      DecoLayer(_sc),
      ListView(
        controller: _sc,
        cacheExtent: 0,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 48),
        children: [
          Reveal(child: Align(
            alignment: Alignment.centerLeft,
            child: Transform.rotate(
              angle: -.03,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: neo(c: C.mint, r: 999, sh: 4),
                child: Text('gratis, cepat, tanpa watermark', style: ts(20)),
              ),
            ),
          )),
          const SizedBox(height: 22),
          WordTitle([
            [const TW('paste.')],
            [const TW('download.', bg: C.pink, rot: -1.5)],
            [const TW('selesai.', bg: C.yellow, rot: 1)],
          ], size: size, delay: 250),
          const SizedBox(height: 14),
          Reveal(delay: 700, child: Text('tempel link video tiktok, pilih mp4 atau mp3, langsung tersimpan.', style: ts(21, c: C.dim, h: 1.3))),
          const SizedBox(height: 26),
          Reveal(child: _inputCard()),
          AnimatedSize(
            duration: const Duration(milliseconds: 350), curve: Curves.easeOutBack, alignment: Alignment.topCenter,
            child: _loading ? _loadingBox() : (_err != null ? _errBox() : const SizedBox(width: double.infinity)),
          ),
          if (_info != null) _result(_info!),
          const SizedBox(height: 22),
          Reveal(child: _howTo()),
        ],
      ),
    ]);
  }

  Widget _inputCard() => Container(
        padding: const EdgeInsets.all(18), decoration: neo(c: C.yellow, r: 18, sh: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('link tiktok', style: ts(22)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: C.paper, border: Border.all(color: C.ink, width: 3), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctl, style: ts(19), cursorColor: C.ink,
                  keyboardType: TextInputType.url, autocorrect: false, enableSuggestions: false,
                  onSubmitted: (_) => _fetch(),
                  decoration: InputDecoration(
                    border: InputBorder.none, hintText: 'tempel link tiktok di sini...',
                    hintStyle: ts(19, c: const Color(0xFF8D8678)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(5),
                child: Pressable(
                  onTap: _paste,
                  child: Container(width: 46, height: 46, decoration: neo(c: C.mint, r: 10, sh: 2), child: const Icon(Icons.content_paste_rounded, color: C.ink)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            NeoButton('✕', block: false, color: C.paper, onTap: () { _ctl.clear(); setState(() { _info = null; _err = null; }); }),
            const SizedBox(width: 12),
            Expanded(child: NeoButton(_loading ? 'memuat...' : 'download', color: C.pink, onTap: _loading ? null : _fetch)),
          ]),
        ]),
      );

  Widget _loadingBox() => Container(
        margin: const EdgeInsets.only(top: 18), padding: const EdgeInsets.all(16), decoration: neo(r: 14, sh: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Mengambil video…', style: ts(21)), const SizedBox(height: 10), const NeoProgress(),
        ]),
      ).animate().fadeIn(duration: 250.ms).slideY(begin: .2, end: 0, duration: 400.ms, curve: Curves.easeOutBack);

  Widget _errBox() => Container(
        margin: const EdgeInsets.only(top: 18), padding: const EdgeInsets.all(16), width: double.infinity, decoration: neo(c: C.danger, r: 14, sh: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_errTitle ?? 'Error', style: ts(23)), const SizedBox(height: 4), Text(_err ?? '', style: ts(18, h: 1.25)),
        ]),
      ).animate().shake(duration: 500.ms, hz: 5, offset: const Offset(6, 0)).fadeIn(duration: 200.ms);

  Widget _result(TikInfo r) {
    final slides = r.type == 'photo' && r.slides.isNotEmpty;
    final v = r.nowm.isNotEmpty ? r.nowm.first : (r.wm.isNotEmpty ? r.wm.first : null);
    final chips = [('Views', r.views, C.mint), ('Likes', r.likes, C.pink), ('Komen', r.comments, C.yellow), ('Share', r.shares, C.lilac)];
    return Reveal(
      child: Container(
        margin: const EdgeInsets.only(top: 22), padding: const EdgeInsets.all(18), decoration: neo(r: 18, sh: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.username.isEmpty ? 'TikTok' : r.username, style: ts(27)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in chips) NeoChip('${c.$1} ${c.$2}', c.$3),
            if (r.duration != null) NeoChip(r.duration!, C.track),
          ]),
          if (slides) ...[
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .6,
              children: [
                for (final s in r.slides)
                  Column(children: [
                    Expanded(
                      child: Container(
                        width: double.infinity, decoration: neo(c: C.track, r: 12, sh: 3), clipBehavior: Clip.antiAlias,
                        child: Image.network(s.url, fit: BoxFit.cover, headers: const {'User-Agent': kUA},
                            errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_rounded))),
                      ),
                    ),
                    const SizedBox(height: 10),
                    NeoButton('simpan ${s.index}', color: C.mint, font: 18,
                        key: _kImg.putIfAbsent(s.index, () => GlobalKey<NeoButtonState>()),
                        onTap: _busy != null ? null : () => _dl('img', [s.url], 'img${s.index}', idx: s.index, btn: _kImg[s.index])),
                  ]),
              ],
            ),
            const SizedBox(height: 14),
            NeoButton('simpan semua (${r.slides.length})', key: _kAll, color: C.pink, onTap: _busy != null ? null : _all),
          ] else ...[
            if (v != null) VideoBox(url: v),
            const SizedBox(height: 14),
            if (r.nowm.isEmpty && r.wm.isEmpty && r.mp3.isEmpty)
              Text('Link download tidak ditemukan', style: ts(19, c: C.dim))
            else
              Column(children: [
                if (r.nowm.isNotEmpty) NeoButton('mp4, tanpa watermark', key: _kMp4, color: C.mint, onTap: _busy != null ? null : () => _dl('mp4', r.nowm, 'mp4', btn: _kMp4)),
                if (r.wm.isNotEmpty) ...[const SizedBox(height: 12), NeoButton('mp4, watermark', key: _kWm, color: C.yellow, onTap: _busy != null ? null : () => _dl('mp4wm', r.wm, 'mp4wm', btn: _kWm))],
                if (r.mp3.isNotEmpty) ...[const SizedBox(height: 12), NeoButton('mp3, audio', key: _kMp3, color: C.peach, onTap: _busy != null ? null : () => _dl('mp3', r.mp3, 'mp3', btn: _kMp3))],
              ]),
          ],
          AnimatedSize(
            duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack, alignment: Alignment.topCenter,
            child: _busy == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_prog >= 1 ? 'Selesai' : 'Mengunduh', style: ts(18)), const SizedBox(height: 6), NeoProgress(value: _prog),
                    ]),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _howTo() => Container(
        padding: const EdgeInsets.all(18), decoration: neo(r: 18, sh: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const WordTitle([[TW('cara'), TW('pakai')]], size: 38),
          const SizedBox(height: 12),
          for (final (i, t) in [
            'buka tiktok, tekan bagikan → salin tautan.',
            'tekan ikon paste di kotak input.',
            'pilih mp4 atau mp3, selesai.',
          ].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 32, height: 32, alignment: Alignment.center, decoration: neo(c: C.pink, r: 999, sh: 2, bw: 2), child: Text('${i + 1}', style: ts(18))),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: ts(20, h: 1.25))),
              ]),
            ),
        ]),
      );
}
