import 'package:flutter/material.dart';

/// Carte à angles arrondis dont le coin supérieur droit est **replié**, comme
/// une page cornée. Le pli est discret : une entaille franche donnerait
/// l'impression d'une icône de document.
class FoldedCard extends StatelessWidget {
  const FoldedCard({
    super.key,
    required this.color,
    required this.child,
    this.fold = 34,
    this.radius = 20,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 18),
  });

  final Color color;
  final Widget child;
  final double fold;
  final double radius;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _FoldClipper(fold: fold, radius: radius),
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(padding: padding, child: child),
              // Dessous du pli : un voile clair sous la diagonale.
              Positioned(
                top: 0,
                right: 0,
                child: CustomPaint(
                  size: Size(fold, fold),
                  painter: const _FoldShade(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoldClipper extends CustomClipper<Path> {
  const _FoldClipper({required this.fold, required this.radius});

  final double fold;
  final double radius;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final r = radius;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();
  }

  @override
  bool shouldReclip(covariant _FoldClipper old) =>
      old.fold != fold || old.radius != radius;
}

class _FoldShade extends CustomPainter {
  const _FoldShade();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FoldShade oldDelegate) => false;
}
