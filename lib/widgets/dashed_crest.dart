import 'package:flutter/material.dart';

import '../models/team.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Carré arrondi à bordure pointillée, autour de n'importe quel contenu.
class DashedBadge extends StatelessWidget {
  const DashedBadge({
    super.key,
    required this.child,
    this.size = 44,
    this.borderColor,
  });

  final Widget child;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorder(
        color: borderColor ?? AppColors.textPrimary.withValues(alpha: 0.28),
        radius: size * 0.3,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: child),
      ),
    );
  }
}

/// Écusson enfermé dans un carré arrondi à bordure pointillée — le traitement
/// des logos dans la référence.
class DashedCrest extends StatelessWidget {
  const DashedCrest({
    super.key,
    required this.team,
    this.size = 52,
    this.borderColor,
  });

  final Team team;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorder(
        color: borderColor ?? AppColors.textPrimary.withValues(alpha: 0.28),
        radius: size * 0.3,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: _logo(size * 0.62),
        ),
      ),
    );
  }

  Widget _logo(double s) {
    final url = team.crestUrl;
    final fallback = Text(
      team.code.isNotEmpty ? team.code : '?',
      style: AppTheme.body(s * 0.34, color: AppColors.textSecondary),
    );
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      width: s,
      height: s,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Parcourt le contour et n'en trace qu'un segment sur deux.
    const dash = 4.0;
    const gap = 3.5;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder old) =>
      old.color != color || old.radius != radius;
}
