import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/remote_logo.dart';

/// Chargement : l'écusson **pulse**, sans rien autour.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, this.label = 'CHARGEMENT'});

  final String label;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  static const double _crest = 78;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _c,
              builder: (context, child) {
                final t = _c.value;

                // Respiration : un aller-retour complet par cycle.
                final breath = Curves.easeInOut.transform(
                  t < 0.5 ? t * 2 : (1 - t) * 2,
                );
                final scale = 0.92 + 0.10 * breath;

                return Transform.scale(scale: scale, child: child);
              },
              child: const RemoteLogo(
                url: 'https://a.espncdn.com/i/teamlogos/soccer/500/86.png',
                size: _crest,
              ),
            ),
            const SizedBox(height: 18),
            Text(widget.label, style: AppTheme.label),
          ],
        ),
      ),
    );
  }
}
