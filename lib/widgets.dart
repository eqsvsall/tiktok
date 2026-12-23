import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:video_player/video_player.dart';
import 'api.dart';
import 'theme.dart';

/* ---------- Logo TikTok versi liquid glass ---------- */
const _kNote =
    'M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z';

/// t = 0..1 -> jarak lapisan pink/mint (efek glitch keras) saat animasi masuk.
class TikLogoPainter extends CustomPainter {
  final double t;
  TikLogoPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final path = parseSvgPathData(_kNote);
    canvas.scale(size.width / 24, size.height / 24);
    void layer(double o, Color c) => canvas.drawPath(path.shift(Offset(o, o)), Paint()..color = c);
    layer(.8 * t, C.pink);
    layer(-.8 * t, Color(0xFF25D0D6));
    layer(0, C.ink);
  }
  @override
  bool shouldRepaint(TikLogoPainter o) => true;
}

/* ---------- Tombol tekan ---------- */
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool block;
  final double font;
  const AppButton(this.label, {super.key, this.onTap, this.color, this.block = true, this.font = 21});
  @override
  State<AppButton> createState() => AppButtonState();
}
class AppButtonState extends State<AppButton> {
  bool _down = false, _done = false;
  Future<void> done() async {
    setState(() => _done = true);
    await Future.delayed(Duration(milliseconds: 1500));
    if (mounted) setState(() => _done = false);
  }
  @override
  Widget build(BuildContext context) {
    final en = widget.onTap != null;
    final btn = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: en ? (_) => setState(() => _down = true) : null,
      onTapUp: en ? (_) { setState(() => _down = false); widget.onTap!(); } : null,
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: _down ? 70 : 280),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        transform: Matrix4.translationValues(0, _down ? 2 : 0, 0),
        padding: EdgeInsets.symmetric(vertical: 13, horizontal: 22),
        alignment: Alignment.center,
        decoration: box(c: _done ? C.mint : (widget.color == C.paper ? C.track : widget.color ?? C.lilac), r: 14, sh: 0),
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: 160),
          child: Text(_done ? '✓ ${widget.label}' : widget.label,
              key: ValueKey(_done), style: ts(widget.font, c: !_done && widget.color == C.pink ? Colors.white : null), textAlign: TextAlign.center),
        ),
      ),
    );
    final w = Opacity(opacity: en ? 1 : .5, child: btn);
    return widget.block ? SizedBox(width: double.infinity, child: w) : w;
  }
}

/* ---------- Tap kecil dengan efek membal ---------- */
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Pressable({super.key, required this.child, this.onTap});
  @override
  State<Pressable> createState() => _PressableState();
}
class _PressableState extends State<Pressable> {
  bool d = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => d = true),
        onTapUp: (_) { setState(() => d = false); widget.onTap?.call(); },
        onTapCancel: () => setState(() => d = false),
        child: AnimatedScale(
          scale: d ? .88 : 1, duration: Duration(milliseconds: d ? 80 : 300),
          curve: d ? Curves.easeOut : Curves.elasticOut, child: widget.child),
      );
}

class AppChip extends StatelessWidget {
  final String text;
  final Color color;
  const AppChip(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: box(c: color, r: 999, sh: 2),
        child: Text(text, style: ts(16, c: color == C.pink ? Colors.white : null)),
      ).animate().scale(begin: Offset(.6, .6), duration: 500.ms, curve: Curves.elasticOut);
}

class AppToggle extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChanged;
  const AppToggle(this.on, this.onChanged, {super.key});
  @override
  Widget build(BuildContext context) => GlassSwitch(value: on, activeColor: Color(0xFF34C759), onChanged: onChanged);
}

/// value null/-1 = indeterminate
class AppProgress extends StatelessWidget {
  final double? value;
  const AppProgress({super.key, this.value});
  @override
  Widget build(BuildContext context) {
    final det = value != null && value! >= 0;
    return Container(
      height: 8,
      decoration: box(c: C.track, r: 999, sh: 0),
      clipBehavior: Clip.antiAlias,
      child: det
          ? Align(
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value!.clamp(0, 1).toDouble()),
                duration: Duration(milliseconds: 250),
                builder: (_, v, __) => FractionallySizedBox(widthFactor: v, child: Container(color: C.pink)),
              ))
          : FractionallySizedBox(
              widthFactor: .38, alignment: Alignment.centerLeft,
              child: Container(color: C.pink)
                  .animate(onPlay: (c) => c.repeat())
                  .slideX(begin: -1, end: 2.6, duration: 1000.ms, curve: Curves.easeInOut),
            ),
    );
  }
}

/* ---------- Animasi masuk ---------- */
/// Dibangun saat masuk layar (list malas), jadi animasi jalan saat discroll.
/// Clips [child] with a circle that grows from [center] (fraction of the box, 0..1 on
/// each axis) out to a radius of [fraction] * the distance to the farthest corner —
/// the classic Material "circular reveal": at fraction 0 nothing shows, at 1 the
/// circle fully covers the box.
class CircularRevealClipper extends CustomClipper<Path> {
  final double fraction;
  final Alignment center;
  const CircularRevealClipper(this.fraction, {this.center = Alignment.center});
  @override
  Path getClip(Size size) {
    final c = center.alongSize(size);
    final corners = [
      c,
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final maxR = corners.skip(1).map((p) => (p - c).distance).reduce((a, b) => a > b ? a : b);
    return Path()..addOval(Rect.fromCircle(center: c, radius: maxR * fraction.clamp(0.0, 1.0)));
  }

  @override
  bool shouldReclip(CircularRevealClipper old) => old.fraction != fraction || old.center != center;
}

/// Drives [CircularRevealClipper] off an `Animation<double>` (0..1) so it can be used
/// both as a one-shot entrance (an `AnimationController`) and as a page-route transition
/// (the route's own `animation`).
class CircularReveal extends AnimatedWidget {
  final Widget child;
  final Alignment center;
  const CircularReveal({super.key, required Animation<double> animation, required this.child, this.center = Alignment.center}) : super(listenable: animation);
  @override
  Widget build(BuildContext context) {
    final a = (listenable as Animation<double>).value;
    return ClipPath(clipper: CircularRevealClipper(a, center: center), child: child);
  }
}

class Reveal extends StatelessWidget {
  final Widget child;
  final int delay;
  const Reveal({super.key, required this.child, this.delay = 0});
  @override
  Widget build(BuildContext context) => child
      .animate(delay: delay.ms)
      .fadeIn(duration: 420.ms)
      .slideY(begin: .16, end: 0, duration: 700.ms, curve: Curves.easeOutBack)
      .scale(begin: Offset(.94, .94), end: Offset(1, 1), duration: 700.ms, curve: Curves.easeOutBack);
}

class TW {
  final String t;
  final Color? bg;
  final double rot;
  const TW(this.t, {this.bg, this.rot = 0});
}

/// Judul muncul per kata
class WordTitle extends StatelessWidget {
  final List<List<TW>> lines;
  final double size;
  final int delay;
  const WordTitle(this.lines, {super.key, this.size = 56, this.delay = 0});
  @override
  Widget build(BuildContext context) {
    var i = 0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final line in lines)
        Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Wrap(spacing: 10, runSpacing: 6, children: [for (final w in line) _word(w, i++)]),
        ),
    ]);
  }
  Widget _word(TW w, int i) {
    final Widget t = Text(w.t, style: ts(size, h: 1.1, c: w.bg != null ? C.pink : null));
    return t
        .animate(delay: (delay + i * 130).ms)
        .fadeIn(duration: 300.ms)
        .slideY(begin: .9, end: 0, duration: 560.ms, curve: Curves.easeOutBack);
  }
}

/* ---------- Toast & konfirmasi ---------- */
void toast(BuildContext ctx, String m) {
  final o = Overlay.of(ctx);
  late OverlayEntry e;
  e = OverlayEntry(
    builder: (_) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 84, left: 16, right: 16,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: box(c: C.mint, r: 14, sh: 4),
            child: Text(m, style: ts(19), textAlign: TextAlign.center),
          )
              .animate()
              .slideY(begin: -1.6, end: 0, duration: 380.ms, curve: Curves.easeOutBack)
              .fadeIn(duration: 200.ms)
              .then(delay: 1900.ms)
              .slideY(begin: 0, end: -1.6, duration: 260.ms)
              .fadeOut(duration: 260.ms),
        ),
      ),
    ),
  );
  o.insert(e);
  Future.delayed(Duration(milliseconds: 2900), () { try { e.remove(); } catch (_) {} });
}

Future<bool> confirmBox(BuildContext ctx, String msg, {String yes = 'Ya, hapus'}) async {
  final r = await showGeneralDialog<bool>(
    context: ctx, barrierDismissible: true, barrierLabel: 'tutup',
    barrierColor: Color(0x731B1B1B), transitionDuration: Duration(milliseconds: 300),
    pageBuilder: (c, _, __) => Center(
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 340),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 22), padding: EdgeInsets.all(20),
            decoration: box(r: 18, sh: 7),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(msg, style: ts(26), textAlign: TextAlign.center),
              SizedBox(height: 18),
              Row(children: [
                Expanded(child: AppButton('Batal', color: C.paper, onTap: () => Navigator.pop(c, false))),
                SizedBox(width: 12),
                Expanded(child: AppButton(yes, color: C.pink, onTap: () => Navigator.pop(c, true))),
              ]),
            ]),
          ),
        ),
      ),
    ),
    transitionBuilder: (c, a, _, child) => FadeTransition(
      opacity: a, child: ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack), child: child)),
  );
  return r == true;
}

/* ---------- Video (preview hasil + kartu developer) ---------- */
class VideoBox extends StatefulWidget {
  final String? asset, url;
  final bool cover, muted, loop, autoplay;
  const VideoBox({super.key, this.asset, this.url, this.cover = false, this.muted = false, this.loop = false, this.autoplay = false});
  @override
  State<VideoBox> createState() => _VideoBoxState();
}
class _VideoBoxState extends State<VideoBox> with AutomaticKeepAliveClientMixin {
  VideoPlayerController? c;
  bool err = false;
  @override
  bool get wantKeepAlive => true;
  @override
  void initState() {
    super.initState();
    final ctl = widget.asset != null
        ? VideoPlayerController.asset(widget.asset!)
        : VideoPlayerController.networkUrl(Uri.parse(widget.url!), httpHeaders: {'User-Agent': kUA, 'Referer': '$kHost/'});
    c = ctl;
    ctl.initialize().then((_) {
      if (!mounted) return;
      ctl.setLooping(widget.loop);
      ctl.setVolume(widget.muted ? 0 : 1);
      if (widget.autoplay) ctl.play();
      setState(() {});
    }).catchError((_) { if (mounted) setState(() => err = true); });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.of(context)) {
      c?.pause();
    } else if (widget.autoplay) {
      c?.play();
    }
  }
  @override
  void dispose() { c?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (err) return SizedBox.shrink();
    final ctl = c!;
    if (!ctl.value.isInitialized) {
      if (widget.cover) return SizedBox.expand();
      return Container(
        height: 190, margin: EdgeInsets.only(top: 12), alignment: Alignment.center,
        decoration: box(c: C.ink, r: 12, sh: 0),
        child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: C.paper, strokeWidth: 3)),
      );
    }
    final v = ctl.value;
    if (widget.cover) {
      return SizedBox.expand(
        child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge,
            child: SizedBox(width: v.size.width, height: v.size.height, child: VideoPlayer(ctl))),
      );
    }
    final player = Container(
      margin: EdgeInsets.only(top: 12),
      decoration: box(c: Colors.black, r: 12, sh: 0),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 440),
        child: AspectRatio(
          aspectRatio: v.aspectRatio,
          child: GestureDetector(
            onTap: () => ctl.value.isPlaying ? ctl.pause() : ctl.play(),
            child: Stack(alignment: Alignment.center, children: [
              VideoPlayer(ctl),
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: ctl,
                builder: (_, val, __) => AnimatedScale(
                  scale: val.isPlaying ? 0 : 1, duration: Duration(milliseconds: 280), curve: Curves.easeOutBack,
                  child: Container(
                    width: 62, height: 62, decoration: box(c: C.yellow, r: 999, sh: 3),
                    child: Icon(Icons.play_arrow_rounded, size: 38, color: C.ink),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
      return Column(children: [
      player,
      SizedBox(height: 8),
      ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: ctl,
        builder: (_, val, __) {
          final max = val.duration.inMilliseconds.toDouble();
          if (max <= 0) return SizedBox.shrink();
          return GlassSlider(
            value: val.position.inMilliseconds.toDouble().clamp(0, max).toDouble(),
            max: max,
            activeColor: C.pink,
            onChanged: (x) => ctl.seekTo(Duration(milliseconds: x.round())),
          );
        },
      ),
    ]);
  }
}
