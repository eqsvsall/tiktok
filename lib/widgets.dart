import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import 'theme.dart';

/* ---------- Glass surfaces ---------- */

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final VoidCallback? onTap;
  const GlassCard({super.key, required this.child, this.padding, this.radius = 20, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final body = Container(
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: child,
    );
    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: body,
      ),
    );
  }
}

/// Bottom glass nav bar inspired by Viblys / liquid glass
class GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<({IconData icon, IconData active, String label})> items;

  const GlassNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: c.glass,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: c.glassBorder, width: 1.2),
              boxShadow: [
                BoxShadow(color: c.shadow, blurRadius: 30, offset: const Offset(0, 10)),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: items[i].icon,
                      activeIcon: items[i].active,
                      label: items[i].label,
                      selected: index == i,
                      onTap: () => onChanged(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: selected ? c.primary : c.muted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? c.primary : c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glass toggle inspired by GlassSwitch (Viblys / liquid glass)
class GlassToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;
  const GlassToggle(this.value, this.onChanged, {super.key, this.activeColor});

  @override
  State<GlassToggle> createState() => _GlassToggleState();
}

class _GlassToggleState extends State<GlassToggle> with SingleTickerProviderStateMixin {
  late AnimationController _ctl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _anim = CurvedAnimation(parent: _ctl, curve: Curves.easeOutCubic);
    if (widget.value) _ctl.value = 1;
  }

  @override
  void didUpdateWidget(GlassToggle old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      widget.value ? _ctl.forward() : _ctl.reverse();
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final active = widget.activeColor ?? c.primary;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onChanged(!widget.value);
      },
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) {
          final t = _anim.value;
          return Container(
            width: 52,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: Color.lerp(c.surface2, active, t),
              border: Border.all(
                color: Color.lerp(c.border, active.withValues(alpha: 0.4), t)!,
              ),
              boxShadow: [
                BoxShadow(
                  color: active.withValues(alpha: 0.25 * t),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment(-1 + 2 * t, 0),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Glass slider inspired by GlassSlider
class GlassSlider extends StatelessWidget {
  final double value;
  final double min, max;
  final ValueChanged<double>? onChanged;
  final Color? activeColor;
  const GlassSlider({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.onChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final active = activeColor ?? c.primary;
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: active,
        inactiveTrackColor: c.surface2,
        thumbColor: Colors.white,
        overlayColor: active.withValues(alpha: 0.15),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 3),
        trackShape: const RoundedRectSliderTrackShape(),
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        onChanged: onChanged,
      ),
    );
  }
}

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final IconData? icon;
  final bool loading;
  final bool outlined;
  final double fontSize;
  const AppButton(
    this.label, {
    super.key,
    this.onTap,
    this.color,
    this.icon,
    this.loading = false,
    this.outlined = false,
    this.fontSize = 15,
  });

  @override
  State<AppButton> createState() => AppButtonState();
}

class AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = widget.color ?? c.primary;
    final enabled = widget.onTap != null && !widget.loading;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 100),
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.5,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: double.infinity,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.outlined ? Colors.transparent : col,
              borderRadius: BorderRadius.circular(16),
              border: widget.outlined ? Border.all(color: col, width: 1.5) : null,
              boxShadow: widget.outlined
                  ? null
                  : [
                      BoxShadow(
                        color: col.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: widget.loading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: widget.outlined ? col : Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 20, color: widget.outlined ? col : Colors.white),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: widget.fontSize,
                          fontWeight: FontWeight.w700,
                          color: widget.outlined ? col : Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class SoftProgress extends StatelessWidget {
  final double value; // -1 indeterminate, 0..1
  const SoftProgress({super.key, this.value = -1});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (value < 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          minHeight: 8,
          backgroundColor: c.surface2,
          color: c.primary,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 8,
        backgroundColor: c.surface2,
        color: c.primary,
      ),
    );
  }
}

class ChipTag extends StatelessWidget {
  final String text;
  final Color? color;
  const ChipTag(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = color ?? c.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: col.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: col),
      ),
    );
  }
}

class VideoBox extends StatefulWidget {
  final String url;
  const VideoBox({super.key, required this.url});
  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  VideoPlayerController? _ctl;
  bool _ready = false;
  bool _err = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final ctl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await ctl.initialize();
      ctl.setLooping(true);
      if (!mounted) {
        ctl.dispose();
        return;
      }
      setState(() {
        _ctl = ctl;
        _ready = true;
      });
      ctl.play();
    } catch (_) {
      if (mounted) setState(() => _err = true);
    }
  }

  @override
  void dispose() {
    _ctl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AspectRatio(
      aspectRatio: 9 / 14,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: c.surface2,
          child: _err
              ? Center(child: Icon(Icons.videocam_off_rounded, size: 40, color: c.muted))
              : !_ready
                  ? Center(child: CircularProgressIndicator(color: c.primary, strokeWidth: 2.5))
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _ctl!.value.size.width,
                            height: _ctl!.value.size.height,
                            child: VideoPlayer(_ctl!),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          right: 10,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_ctl!.value.isPlaying) {
                                  _ctl!.pause();
                                } else {
                                  _ctl!.play();
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Icon(
                                _ctl!.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class FadeSlide extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const FadeSlide({super.key, required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) => child
      .animate(delay: delayMs.ms)
      .fadeIn(duration: 320.ms, curve: Curves.easeOut)
      .slideY(begin: 0.06, end: 0, duration: 380.ms, curve: Curves.easeOutCubic);
}
