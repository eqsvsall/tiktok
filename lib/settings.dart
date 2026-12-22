import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class SettingsPage extends StatefulWidget {
  final AppStore store;
  const SettingsPage(this.store, {super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _sc = ScrollController();
  final _devKey = GlobalKey();
  @override
  void dispose() { _sc.dispose(); super.dispose(); }

  Widget _toggle(String t, String sub, bool on, ValueChanged<bool> f) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: ts(21)), Text(sub, style: ts(16, c: C.dim)),
          ])),
          const SizedBox(width: 12),
          NeoToggle(on, f),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final size = (MediaQuery.of(context).size.width * .17).clamp(46.0, 70.0).toDouble();
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final s = widget.store;
        return Stack(children: [
          DecoLayer(_sc),
          ListView(
            controller: _sc, cacheExtent: 0,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 48),
            children: [
              WordTitle([[const TW('setting')]], size: size),
              const SizedBox(height: 22),
              Reveal(
                child: Container(
                  padding: const EdgeInsets.all(18), decoration: neo(r: 18, sh: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const WordTitle([[TW('tentang'), TW('aplikasi')]], size: 36),
                    const SizedBox(height: 10),
                    Text('tiktok download adalah tools gratis untuk menyimpan video tiktok tanpa watermark, mengambil audionya sebagai mp3, dan menyimpan foto dari post slideshow.', style: ts(19, h: 1.3)),
                    const SizedBox(height: 10),
                    for (final t in ['mp4 tanpa watermark (atau dengan watermark)', 'mp3 audio dari video', 'foto slideshow bisa disimpan satu per satu', 'history otomatis tersimpan di aplikasi (tanpa akun)'])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(margin: const EdgeInsets.only(top: 7, right: 10), width: 12, height: 12, decoration: neo(c: C.pink, r: 3, sh: 0, bw: 2)),
                          Expanded(child: Text(t, style: ts(19, h: 1.25))),
                        ]),
                      ),
                    const SizedBox(height: 6),
                    Text('versi 2.0. unduh hanya konten milikmu atau yang kamu punya izinnya. aplikasi ini tidak berafiliasi dengan tiktok.', style: ts(16, c: C.dim, h: 1.3)),
                  ]),
                ),
              ),
              const SizedBox(height: 22),
              Reveal(
                child: Container(
                  padding: const EdgeInsets.all(18), decoration: neo(r: 18, sh: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const WordTitle([[TW('tampilan')]], size: 36),
                    const SizedBox(height: 6),
                    _toggle('mode gelap', s.isDark ? 'aktif -- ketuk untuk kembali terang' : 'nonaktif -- aplikasi memakai tema terang', s.isDark, s.setDark),
                  ]),
                ),
              ),
              const SizedBox(height: 22),
              Reveal(
                child: Container(
                  padding: const EdgeInsets.all(18), decoration: neo(r: 18, sh: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const WordTitle([[TW('preferensi')]], size: 36),
                    const SizedBox(height: 6),
                    _toggle('simpan otomatis ke history', 'salinan file disimpan di aplikasi', s.autosave, s.setAutosave),
                    Container(height: 3, color: C.ink.withOpacity(.12)),
                    _toggle('mode kompatibilitas unduhan', 'aktifkan kalau download langsung gagal', s.proxyFirst, s.setProxyFirst),
                    const SizedBox(height: 8),
                    Text('${s.items.length} item di history', style: ts(16, c: C.dim)),
                    const SizedBox(height: 12),
                    NeoButton('hapus semua history', color: C.pink, onTap: () async {
                      if (s.items.isEmpty) return toast(context, 'Riwayat sudah kosong');
                      if (await confirmBox(context, 'hapus semua riwayat download?')) {
                        await s.clear();
                        if (context.mounted) toast(context, 'Riwayat dihapus');
                      }
                    }),
                  ]),
                ),
              ),
              const SizedBox(height: 26),
              Reveal(child: _dev()),
            ],
          ),
        ]);
      },
    );
  }

  Widget _dev() => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AspectRatio(
            aspectRatio: .86,
            child: Container(
              key: _devKey, decoration: neo(r: 18, sh: 6), clipBehavior: Clip.antiAlias,
              child: Stack(fit: StackFit.expand, children: [
                // video dengan parallax: bergeser mengikuti posisi kartu di layar
                AnimatedBuilder(
                  animation: _sc,
                  builder: (ctx, _) {
                    var t = 0.0;
                    final rb = _devKey.currentContext?.findRenderObject();
                    if (rb is RenderBox && rb.attached) {
                      final y = rb.localToGlobal(Offset.zero).dy + rb.size.height / 2;
                      t = (y / MediaQuery.of(ctx).size.height - .5).clamp(-1.0, 1.0).toDouble();
                    }
                    return Transform.translate(
                      offset: Offset(0, t * 34),
                      child: Transform.scale(
                        scale: 1.22,
                        child: Stack(fit: StackFit.expand, children: [
                          Image.asset('assets/media/dev-poster.jpg', fit: BoxFit.cover),
                          const VideoBox(asset: 'assets/media/dev.mp4', cover: true, muted: true, loop: true, autoplay: true),
                        ]),
                      ),
                    );
                  },
                ),
                Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x99000000)], stops: [.5, 1]))),
                Positioned(
                  left: 16, right: 16, bottom: 16,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Text('EQSVSALL', style: ts(34, c: C.paper, h: 1)),
                        Container(
                          margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                          decoration: neo(c: C.yellow, r: 999, sh: 2, bw: 2), child: Text('Developer', style: ts(17)),
                        ),
                      ]),
                    ),
                    Container(
                      width: 62, height: 62, decoration: neo(r: 999, sh: 3), clipBehavior: Clip.antiAlias,
                      child: Image.asset('assets/media/dev-avatar.jpg', fit: BoxFit.cover),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -5, duration: 1600.ms, curve: Curves.easeInOut),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}
