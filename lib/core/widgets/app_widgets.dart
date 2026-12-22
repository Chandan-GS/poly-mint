import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/polymer_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';

/// Matte obsidian / alabaster card surface with 1px hairline border.
/// Zero gradients, zero drop-shadow clutter.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? background;
  final Color? border;
  final double radius;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.background,
    this.border,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? scheme.surface,
        border: Border.all(color: border ?? scheme.outlineVariant),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

/// 1px hairline divider between rows inside a [Panel].
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);
}

/// Tracked 10px mono uppercase section header.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppType.monoSmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.4,
                color: faint,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Alias for [SectionLabel] using a `title` named parameter.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) =>
      SectionLabel(title, trailing: trailing);
}

/// Restrained mono metric readout.
class Metric extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final TextStyle? valueStyle;
  final Color? valueColor;
  final CrossAxisAlignment align;

  const Metric({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.valueStyle,
    this.valueColor,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    final vStyle = (valueStyle ?? AppType.metricM)
        .copyWith(color: valueColor ?? scheme.onSurface);
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: AppType.monoSmall.copyWith(
            fontSize: 11.5,
            letterSpacing: 1.2,
            color: faint,
          ),
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            text: value,
            style: vStyle,
            children: unit == null
                ? null
                : [
                    TextSpan(
                      text: ' $unit',
                      style: AppType.monoSmall.copyWith(
                        fontSize: 12.5,
                        color: faint,
                      ),
                    ),
                  ],
          ),
        ),
      ],
    );
  }
}

/// Compact hairline metric cell kept for API compatibility.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accent;
  final String? sublabel;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
    this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    return Panel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: faint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.monoSmall.copyWith(
                    fontSize: 9.5,
                    letterSpacing: 1.2,
                    color: faint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppType.metricM.copyWith(color: scheme.onSurface),
          ),
          if (sublabel != null) ...[
            const SizedBox(height: 3),
            Text(
              sublabel!,
              style: AppType.monoSmall.copyWith(
                color: accent ?? AppColors.sageOf(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Minimal hairline resin code badge (`01·PET`) with muted mineral tone.
class PolymerBadge extends StatelessWidget {
  final PolymerInfo polymer;
  final double fontSize;
  const PolymerBadge({super.key, required this.polymer, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.recessOf(context),
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${polymer.resinNumber.toString().padLeft(2, '0')}·${polymer.shortName}',
        style: AppType.monoSmall.copyWith(
          color: polymer.color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Quiet dot + tracked mono status label (no loud pill fill).
class StatusTag extends StatelessWidget {
  final String label;
  final Color color;
  const StatusTag({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: AppType.monoSmall.copyWith(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

/// Smooth sliding pill segmented toggle on a recessed matte track.
class SegmentedToggle<T> extends StatelessWidget {
  final List<(T value, String label)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  const SegmentedToggle({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? const Color(0xFF1D2128) : Colors.white;
    final selectedIndex = math.max(
      0,
      options.indexWhere((o) => o.$1 == selected),
    );

    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.recessOf(context),
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(11),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segW = constraints.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: selectedIndex * segW,
                top: 0,
                bottom: 0,
                width: segW,
                child: Container(
                  decoration: BoxDecoration(
                    color: activeBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final opt in options)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(opt.$1),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            style: TextStyle(
                              fontFamily: AppType.sans,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: opt.$1 == selected
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                            child: Text(opt.$2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Hairline key/value row for grouped profile/settings panels.
class KeyValueRow extends StatelessWidget {
  final String label;
  final Widget value;
  final VoidCallback? onTap;
  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppType.body.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            value,
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 22,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Restrained empty / error placeholder.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.recessOf(context),
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Icon(icon, size: 30, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppType.heading.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppType.body.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (action != null) ...[const SizedBox(height: 22), action!],
          ],
        ),
      ),
    );
  }
}

/// Subtle staggered fade + upward settle for calm Oura/Whoop screen entry.
class StaggerReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;
  final double offsetY;

  const StaggerReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 10,
  });

  @override
  State<StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<StaggerReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    if (widget.delayMs == 0) {
      _ctrl.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _curve.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Solid-stroke circular arc ring (no gradients) with animated sweep.
class RecoveryRing extends StatelessWidget {
  final double progress; // 0..1
  final double size;
  final double strokeWidth;
  final Color color;
  final double sweepDegrees;
  final Widget center;
  final Duration duration;

  const RecoveryRing({
    super.key,
    required this.progress,
    required this.color,
    required this.center,
    this.size = 200,
    this.strokeWidth = 5.5,
    this.sweepDegrees = 270,
    this.duration = const Duration(milliseconds: 850),
  });

  @override
  Widget build(BuildContext context) {
    final track = AppColors.trackOf(context);
    final target = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(
            progress: value,
            color: color,
            trackColor: track,
            strokeWidth: strokeWidth,
            sweepDegrees: sweepDegrees,
          ),
          child: Center(child: child),
        ),
        child: center,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final double sweepDegrees;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.sweepDegrees,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final sweepRad = sweepDegrees * math.pi / 180;
    final startRad = sweepDegrees >= 359
        ? -math.pi / 2
        : (math.pi / 2) + ((2 * math.pi - sweepRad) / 2);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    canvas.drawArc(rect, startRad, sweepRad, false, trackPaint);

    if (progress > 0.001) {
      final fgPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color;
      canvas.drawArc(rect, startRad, sweepRad * progress, false, fgPaint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

/// Smooth left-to-right animated 7-day sparkline using a solid curve (no gradient fill).
class RecoverySparkline extends StatelessWidget {
  final List<double> values;
  final int peakIndex;
  final Color color;
  final double height;

  const RecoverySparkline({
    super.key,
    required this.values,
    required this.peakIndex,
    required this.color,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final track = AppColors.trackOf(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          painter: _SparklinePainter(
            values: values,
            peakIndex: peakIndex,
            progress: t,
            color: color,
            surfaceColor: surface,
            baselineColor: track,
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final int peakIndex;
  final double progress;
  final Color color;
  final Color surfaceColor;
  final Color baselineColor;

  _SparklinePainter({
    required this.values,
    required this.peakIndex,
    required this.progress,
    required this.color,
    required this.surfaceColor,
    required this.baselineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    // Subtle solid baseline
    canvas.drawLine(
      Offset(0, size.height - 4),
      Offset(size.width, size.height - 4),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    final maxV = values.reduce(math.max);
    final safeMax = maxV <= 0 ? 1.0 : maxV;
    const topPad = 8.0;
    const botPad = 6.0;
    final usableH = size.height - topPad - botPad;
    final stepX = values.length == 1
        ? 0.0
        : size.width / (values.length - 1);

    final pts = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(i * stepX, topPad + usableH * (1 - (values[i] / safeMax))),
    ];

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, size.width * progress + 6, size.height),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.restore();

    if (maxV > 0 && peakIndex >= 0 && peakIndex < pts.length) {
      final peak = pts[peakIndex];
      final revealAt = values.length == 1
          ? 0.0
          : peakIndex / (values.length - 1);
      if (progress >= revealAt) {
        canvas.drawCircle(peak, 4.0, Paint()..color = surfaceColor);
        canvas.drawCircle(
          peak,
          4.0,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.values != values ||
      old.peakIndex != peakIndex;
}
