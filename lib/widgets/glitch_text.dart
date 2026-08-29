import 'dart:math';

import 'package:flutter/material.dart';

/// Texte qui « déraille » brièvement à intervalle régulier : dédoublement
/// chromatique et tranches horizontales décalées, comme un signal abîmé.
class GlitchText extends StatefulWidget {
  const GlitchText({
    super.key,
    required this.text,
    required this.style,
    this.fringeA = const Color(0xFFFCBF00),
    this.fringeB = const Color(0xFF4FC3F7),
    this.burst = const Duration(milliseconds: 620),
    this.delay = Duration.zero,
    this.textAlign,
    this.maxLines,
  });

  final String text;
  final TextStyle style;
  final Color fringeA;
  final Color fringeB;

  /// Durée de la secousse. Elle n'a lieu **qu'une fois**, à l'apparition :
  /// une boucle permanente fatigue l'œil et rend le texte illisible.
  final Duration burst;

  /// Retard avant la secousse, pour décaler plusieurs textes entre eux.
  final Duration delay;

  final TextAlign? textAlign;
  final int? maxLines;

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.burst,
  );

  final _rng = Random();
  late final List<double> _slices =
      List.generate(3, (_) => (_rng.nextDouble() * 2 - 1) * 16);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      setState(() => _started = true);
      _c.forward();
    });
  }

  /// Tant que la secousse n'a pas démarré, aucun effet : sans ce garde le
  /// texte resterait déformé pendant tout le retard.
  bool _started = false;

  /// 1 au tout début de la secousse, 0 une fois retombée.
  double get _phase => _started ? 1 - _c.value : 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _layer(Color? color, Offset offset) => Transform.translate(
        offset: offset,
        child: Text(
          widget.text,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
          overflow: TextOverflow.ellipsis,
          style: color == null ? widget.style : widget.style.copyWith(color: color),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final p = _phase;
        if (p == 0) return _layer(null, Offset.zero);

        final dx = 5.0 * p;
        return Stack(
          children: [
            Opacity(opacity: 0.75, child: _layer(widget.fringeA, Offset(-dx, 0))),
            Opacity(opacity: 0.75, child: _layer(widget.fringeB, Offset(dx, 0))),
            _layer(null, Offset.zero),
            // Tranches horizontales arrachées.
            for (var i = 0; i < _slices.length; i++)
              ClipRect(
                clipper: _Slice(i / _slices.length, 1 / _slices.length),
                child: _layer(null, Offset(_slices[i] * p, 0)),
              ),
          ],
        );
      },
    );
  }
}

class _Slice extends CustomClipper<Rect> {
  const _Slice(this.start, this.height);

  final double start;
  final double height;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
        0,
        size.height * start,
        size.width,
        size.height * height,
      );

  @override
  bool shouldReclip(covariant _Slice old) =>
      old.start != start || old.height != height;
}
