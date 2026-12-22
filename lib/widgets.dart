import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:video_player/video_player.dart';
import 'api.dart';
import 'theme.dart';

/* ---------- Logo TikTok versi neo brutalism ---------- */
const _kNote =
    'M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z';

/// t = 0..1 -> jarak lapisan pink/mint (efek glitch keras) saat animasi masuk.
class TikLogoPainter extends CustomPainter {
  final double t;
  final bool flat; // true = satu warna ink (dipakai di header)
  TikLogoPainter(this.t, {this.flat = false});
  @override
  void paint(Canvas canvas, Size size) {
    final path = parseSvgPathData(_kNote);
    canvas.scale(size.width / 24, size.height / 24);
    final d = 1.15 * t;
    void layer(double dx, double dy, Color fill) {
      canvas.save();
      canvas.translate(dx, dy);
      canvas.drawPath(path, Paint()..color = fill);
      if (!flat) {
        canvas.drawPath(path, Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.55
          ..strokeJoin = StrokeJoin.round);
      }
      canvas.restore();
    }
    if (flat) { layer(0, 0, C.ink); return; }
    layer(d, d, C.pink);
    layer(-d, -d, C.mint);
    layer(0, 0, C.paper);
  }
  @override
  bool shouldRepaint(TikLogoPainter o) => o.t != t || o.flat != flat;
}

/// Traces the same logo path as a growing stroke outline -- a literal "the logo draws
/// itself" animation, used by the splash screen before the full coloured logo fades in.
class TikLogoDrawPainter extends CustomPainter {
  final double progress; // 0..1, how much of the outline has been drawn
  final Color color;
  TikLogoDrawPainter(this.progress, {this.color = Colors.white});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final path = parseSvgPathData(_kNote);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)), paint);
    }
  }

  @override
  bool shouldRepaint(TikLogoDrawPainter o) => o.progress != progress || o.color != color;
}

/// Teks tebal bergaris + bayangan keras
class OutlinedText extends StatelessWidget {
  final String text;
  final double size;
  final Color? fill, shadow;
  const OutlinedText(this.text, this.size, {super.key, this.fill, this.shadow});
  @override
  Widget build(BuildContext context) {
    final w = size * .09;
    Widget t(Color c, {bool stroke = false}) => Text(text,
        style: stroke
            ? TextStyle(
                fontFamily: kFont, fontSize: size, height: 1, decoration: TextDecoration.none,
                foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = w * 2..strokeJoin = StrokeJoin.round..color = c)
            : ts(size, c: c, h: 1));
    final o = size * .07;
    return Stack(clipBehavior: Clip.none, children: [
      Transform.translate(offset: Offset(o, o), child: t(shadow ?? C.ink, stroke: true)),
      t(C.ink, stroke: true),
      t(fill ?? C.paper),
    ]);
  }
}

/* ---------- Latar titik-titik ---------- */
class DotGrid extends StatelessWidget {
  const DotGrid({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DotPainter(), size: Size.infinite);
}
class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = C.bg);
    final p = Paint()..color = C.ink.withOpacity(.07);
    for (double x = 14; x < s.width; x += 22) {
      for (double y = 14; y < s.height; y += 22) { c.drawCircle(Offset(x, y), 1.3, p); }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

/* ---------- Tekan = bergeser (tombol neo) ---------- */
class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool block;
  final double font;
  const NeoButton(this.label, {super.key, this.onTap, this.color, this.block = true, this.font = 21});
  @override
  State<NeoButton> createState() => NeoButtonState();
}
class NeoButtonState extends State<NeoButton> {
  bool _down = false, _done = false;
  Future<void> done() async {
    setState(() => _done = true);
    await Future.delayed(const Duration(milliseconds: 1500));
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
        transform: Matrix4.translationValues(_down ? 4 : 0, _down ? 4 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 22),
        alignment: Alignment.center,
        decoration: neo(c: _done ? C.mint : (widget.color ?? C.lilac), r: 12, sh: _down ? 0 : 4),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          child: Text(_done ? '✓ ${widget.label}' : widget.label,
              key: ValueKey(_done), style: ts(widget.font), textAlign: TextAlign.center),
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

class NeoChip extends StatelessWidget {
  final String text;
  final Color color;
  const NeoChip(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: neo(c: color, r: 999, sh: 2, bw: 2),
        child: Text(text, style: ts(16)),
      ).animate().scale(begin: const Offset(.6, .6), duration: 500.ms, curve: Curves.elasticOut);
}

/// A frosted "liquid glass" switch: the blob slides with real spring physics and
/// glows blue when on, instead of a flat colour swap on a fixed-duration curve.
class NeoToggle extends StatefulWidget {
  final bool on;
  final ValueChanged<bool> onChanged;
  const NeoToggle(this.on, this.onChanged, {super.key});
  @override
  State<NeoToggle> createState() => _NeoToggleState();
}

class _NeoToggleState extends State<NeoToggle> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController.unbounded(vsync: this)
    ..addListener(() => setState(() {}))
    ..value = widget.on ? 1 : 0;

  @override
  void didUpdateWidget(covariant NeoToggle old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) _settle(widget.on);
  }

  void _settle(bool on) {
    _ac.stop();
    _ac.animateWith(SpringSimulation(const SpringDescription(mass: .8, stiffness: 220, damping: 16), _ac.value, on ? 1 : 0, 0));
  }

  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final v = _ac.value.clamp(0.0, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () { HapticFeedback.selectionClick(); widget.onChanged(!widget.on); },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 58, height: 32, padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: C.ink.withOpacity(.14), width: 1.4),
              color: Color.lerp(C.track, C.blue.withOpacity(.4), v),
            ),
            child: Align(
              alignment: Alignment(-1 + v * 2, 0),
              child: Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white.withOpacity(.9), Color.lerp(C.paper, C.blue, v)!]),
                  boxShadow: [BoxShadow(color: C.blue.withOpacity(v * .55), blurRadius: 10)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The TikTok downloader's progress bar, as a frosted glass slide track: a blurred
/// glass tube with a glowing blue fill and a brighter "head" glint riding its leading
/// edge -- like a bead of liquid moving through the glass. value null/-1 = indeterminate.
class NeoProgress extends StatelessWidget {
  final double? value;
  const NeoProgress({super.key, this.value});

  Widget _fill(double widthFactor) => FractionallySizedBox(
        widthFactor: widthFactor.clamp(0.001, 1.0),
        alignment: Alignment.centerLeft,
        child: Stack(children: [
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [C.blue.withOpacity(.55), C.blue]))),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 14,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.white.withOpacity(.85)])),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final det = value != null && value! >= 0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: C.track,
            border: Border.all(color: C.ink.withOpacity(.14), width: 1.4),
            boxShadow: [BoxShadow(color: C.blue.withOpacity(.25), blurRadius: 14)],
          ),
          clipBehavior: Clip.antiAlias,
          child: det
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value!.clamp(0, 1).toDouble()),
                    duration: const Duration(milliseconds: 250),
                    builder: (_, v, __) => _fill(v),
                  ))
              : _fill(.38)
                  .animate(onPlay: (c) => c.repeat())
                  .slideX(begin: -1, end: 2.6, duration: 1000.ms, curve: Curves.easeInOut),
        ),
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
      .scale(begin: const Offset(.94, .94), end: const Offset(1, 1), duration: 700.ms, curve: Curves.easeOutBack);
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
          padding: const EdgeInsets.only(bottom: 6),
          child: Wrap(spacing: 10, runSpacing: 6, children: [for (final w in line) _word(w, i++)]),
        ),
    ]);
  }
  Widget _word(TW w, int i) {
    Widget t = Text(w.t, style: ts(size, h: 1.05));
    if (w.bg != null) {
      t = Transform.rotate(
        angle: w.rot * math.pi / 180,
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 10), decoration: neo(c: w.bg!, r: 12, sh: 4), child: t),
      );
    }
    return t
        .animate(delay: (delay + i * 130).ms)
        .fadeIn(duration: 300.ms)
        .slideY(begin: .9, end: 0, duration: 560.ms, curve: Curves.easeOutBack)
        .rotate(begin: .03, end: 0, duration: 560.ms);
  }
}

/// Dekorasi latar yang bergeser lebih lambat dari konten (parallax)
class Parallax extends StatelessWidget {
  final ScrollController ctl;
  final double speed;
  final Widget child;
  const Parallax(this.ctl, this.speed, this.child, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        child: child,
        builder: (_, c) => Transform.translate(offset: Offset(0, -(ctl.hasClients ? ctl.offset : 0) * speed), child: c),
      );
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
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: neo(c: C.mint, r: 14, sh: 4),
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
  Future.delayed(const Duration(milliseconds: 2900), () { try { e.remove(); } catch (_) {} });
}

Future<bool> confirmBox(BuildContext ctx, String msg, {String yes = 'Ya, hapus'}) async {
  final r = await showGeneralDialog<bool>(
    context: ctx, barrierDismissible: true, barrierLabel: 'tutup',
    barrierColor: const Color(0x731B1B1B), transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (c, _, __) => Center(
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 22), padding: const EdgeInsets.all(20),
            decoration: neo(r: 18, sh: 7),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(msg, style: ts(26), textAlign: TextAlign.center),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: NeoButton('Batal', color: C.paper, onTap: () => Navigator.pop(c, false))),
                const SizedBox(width: 12),
                Expanded(child: NeoButton(yes, color: C.pink, onTap: () => Navigator.pop(c, true))),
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
        : VideoPlayerController.networkUrl(Uri.parse(widget.url!), httpHeaders: {'User-Agent': kUA, 'Referer': 'https://savett.cc/'});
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
  void dispose() { c?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (err) return const SizedBox.shrink();
    final ctl = c!;
    if (!ctl.value.isInitialized) {
      if (widget.cover) return const SizedBox.expand();
      return Container(
        height: 190, margin: const EdgeInsets.only(top: 12), alignment: Alignment.center,
        decoration: neo(c: C.ink, r: 12, sh: 0),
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
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: neo(c: C.ink, r: 12, sh: 0),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 440),
        child: AspectRatio(
          aspectRatio: v.aspectRatio,
          child: GestureDetector(
            onTap: () => ctl.value.isPlaying ? ctl.pause() : ctl.play(),
            child: Stack(alignment: Alignment.center, children: [
              VideoPlayer(ctl),
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: ctl,
                builder: (_, val, __) => AnimatedScale(
                  scale: val.isPlaying ? 0 : 1, duration: const Duration(milliseconds: 280), curve: Curves.easeOutBack,
                  child: Container(
                    width: 62, height: 62, decoration: neo(c: C.yellow, r: 999, sh: 3),
                    child: Icon(Icons.play_arrow_rounded, size: 38, color: C.ink),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/* ---------- Dekorasi parallax latar halaman ---------- */
class DecoLayer extends StatelessWidget {
  final ScrollController ctl;
  const DecoLayer(this.ctl, {super.key});
  Widget _box(double s, Color c, {bool round = false, bool ring = false, double rot = 0}) => Transform.rotate(
        angle: rot,
        child: Container(
          width: s, height: s,
          decoration: BoxDecoration(
            color: ring ? null : c,
            shape: round ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: round ? null : BorderRadius.circular(12),
            border: Border.all(color: C.ink, width: 3),
            boxShadow: ring ? null : [BoxShadow(color: C.ink, offset: const Offset(3, 3))],
          ),
        ),
      );
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Stack(children: [
          Positioned(right: -22, top: 130, child: Parallax(ctl, .30, _box(78, C.mint, round: true))),
          Positioned(left: -26, top: 560, child: Parallax(ctl, .50, _box(58, C.peach, rot: .25))),
          Positioned(right: -36, top: 980, child: Parallax(ctl, .35, _box(100, C.bg, round: true, ring: true))),
          Positioned(left: 8, top: 1400, child: Parallax(ctl, .62, _box(42, C.pink, rot: -.3))),
          Positioned(right: 14, top: 1800, child: Parallax(ctl, .42, _box(50, C.yellow, round: true))),
        ]),
      );
}

/* ---------- iOS 26 "Liquid Glass" bottom nav -- draggable, spring-settled ---------- */

/// A frosted floating pill nav bar whose selection blob can be tapped OR dragged:
/// press anywhere on the bar and the glass blob follows your finger continuously
/// (squishing slightly as it moves), then springs to the nearest tab on release --
/// the iOS 26 "Liquid Glass" drag gesture. Reads [C.*] live, so it relights correctly
/// in both light and dark mode with no extra wiring.
class LiquidGlassNavBar extends StatefulWidget {
  final List<IconData> icons;
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const LiquidGlassNavBar({super.key, required this.icons, required this.labels, required this.index, required this.onChanged});
  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController.unbounded(vsync: this)
    ..addListener(() => setState(() => _pos = _ac.value));
  late double _pos = widget.index.toDouble();
  bool _dragging = false;
  double _barWidth = 0;

  int get _n => widget.icons.length;

  @override
  void didUpdateWidget(covariant LiquidGlassNavBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !_dragging) _settleTo(widget.index.toDouble());
  }

  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  void _settleTo(double target) {
    _ac.stop();
    _ac.animateWith(SpringSimulation(const SpringDescription(mass: .9, stiffness: 180, damping: 16), _pos, target, 0));
  }

  double _indexFromLocalX(double x) => (x / (_barWidth / _n)).clamp(0.0, _n - 1.0);

  void _onDown(DragDownDetails d) { _ac.stop(); setState(() { _dragging = true; _pos = _indexFromLocalX(d.localPosition.dx); }); }
  void _onUpdate(DragUpdateDetails d) => setState(() => _pos = _indexFromLocalX(d.localPosition.dx));
  void _onEnd(DragEndDetails d) {
    final target = _pos.round().clamp(0, _n - 1);
    setState(() => _dragging = false);
    _settleTo(target.toDouble());
    if (target != widget.index) { HapticFeedback.selectionClick(); widget.onChanged(target); }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        _barWidth = c.maxWidth;
        final per = _barWidth / _n;
        final frac = _pos - _pos.floorToDouble();
        final squish = (math.sin(frac * math.pi)).abs() * (_dragging ? 1 : .5);
        return ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: GestureDetector(
              onPanDown: _onDown,
              onPanUpdate: _onUpdate,
              onPanEnd: _onEnd,
              onPanCancel: () => setState(() => _dragging = false),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: C.ink.withOpacity(gIsDark.value ? .07 : .06),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: C.ink.withOpacity(.16), width: 1.2),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(gIsDark.value ? .5 : .16), blurRadius: 26, offset: const Offset(0, 12))],
                ),
                child: Stack(children: [
                  Positioned(
                    left: _pos * per + 6,
                    top: 6,
                    bottom: 6,
                    width: (per - 12) + squish * 14,
                    child: Transform.scale(
                      scaleY: 1 - squish * .14,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [Colors.white.withOpacity(.4), C.blue.withOpacity(.85)],
                          ),
                          boxShadow: [BoxShadow(color: C.blue.withOpacity(.55), blurRadius: 18)],
                          border: Border.all(color: Colors.white.withOpacity(.5), width: 1),
                        ),
                      ),
                    ),
                  ),
                  Row(children: [for (var i = 0; i < _n; i++) Expanded(child: _tab(i))]),
                ]),
              ),
            ),
          ),
        );
      });

  Widget _tab(int i) {
    final active = (1 - (_pos - i).abs()).clamp(0.0, 1.0);
    return SizedBox(
      height: 64,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icons[i], size: 22, color: Color.lerp(C.dim, Colors.white, active)),
        const SizedBox(height: 3),
        Text(widget.labels[i], style: ts(11, c: Color.lerp(C.dim, Colors.white, active), h: 1)),
      ]),
    );
  }
}
