import 'package:flutter/material.dart';

/// Panneau dont le bord supérieur est une **arche** large et basse. Le côté
/// droit remonte plus haut que le gauche : c'est cette asymétrie qui évite
/// l'effet « rectangle arrondi par défaut ».
class ArchPanel extends StatelessWidget {
  const ArchPanel({
    super.key,
    required this.gradient,
    required this.echoColor,
    required this.child,
  });

  final Gradient gradient;
  final Color echoColor;
  final Widget child;

  static const double dipLeft = 78;
  static const double dipRight = 34;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // L'écho, décalé vers le haut, double la silhouette.
        Positioned.fill(child: CustomPaint(painter: _ArchEcho(echoColor))),
        Positioned.fill(
          child: ClipPath(
            clipper: const ArchClipper(),
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: gradient),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tracé de l'arche, partagé entre la découpe et l'écho.
Path archPath(Size size, {double lift = 0}) {
  final w = size.width;
  final h = size.height;
  final left = ArchPanel.dipLeft - lift;
  final right = ArchPanel.dipRight - lift;

  return Path()
    ..moveTo(0, left)
    ..quadraticBezierTo(w * 0.56, -((left + right) / 2), w, right)
    ..lineTo(w, h)
    ..lineTo(0, h)
    ..close();
}

class ArchClipper extends CustomClipper<Path> {
  const ArchClipper();

  @override
  Path getClip(Size size) => archPath(size);

  @override
  bool shouldReclip(covariant ArchClipper oldClipper) => false;
}

class _ArchEcho extends CustomPainter {
  const _ArchEcho(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      archPath(size, lift: 16),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchEcho old) => old.color != color;
}
