import 'package:flutter/material.dart';

import '../data/player_photos.dart';
import '../models/player.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'cut_corner.dart';
import 'dashed_crest.dart';
import 'remote_logo.dart';

/// Carte de joueur : écusson du club, nom sur deux lignes, numéro en géant
/// atténué, et la photo détourée qui occupe la moitié droite.
class PlayerCard extends StatelessWidget {
  const PlayerCard({
    super.key,
    required this.player,
    this.accent = AppColors.yellowSoft,
    this.onTap,
  });

  final Player player;

  /// Teinte du bas de la carte : le dégradé évite l'aplat mort derrière
  /// une photo détourée.
  final Color accent;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (first, last) = _splitName(player.name);

    return ClipPath(
      clipper: const CutCornerClipper(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Le haut n'est pas blanc pur : sinon le biseau du coin
                // disparaîtrait sur une page blanche.
                stops: const [0, 0.55, 1],
                colors: [
                  Color.lerp(AppColors.background, accent, 0.35)!,
                  Color.lerp(AppColors.background, accent, 0.55)!,
                  accent,
                ],
              ),
            ),
            child: Stack(
              children: [
                // La photo déborde vers la droite et sous le bord bas.
                Positioned(
                  right: -18,
                  bottom: 0,
                  top: 12,
                  child: Image.asset(
                    PlayerPhotos.forAthlete(player.id),
                    fit: BoxFit.fitHeight,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                // Drapeau de nationalité plutôt qu'écusson : dans un écran
                // qui ne parle que du Real, répéter son blason 30 fois
                // n'apprend rien.
                Positioned(
                  // Sous le biseau du coin, côté gauche : la moitié droite
                  // appartient à la photo.
                  top: 46,
                  left: 14,
                  child: DashedBadge(
                    size: 40,
                    borderColor: AppColors.textPrimary.withValues(alpha: 0.25),
                    child: RemoteLogo(url: player.flagUrl, size: 22),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        player.positionLabel.toUpperCase(),
                        style: AppTheme.labelOn(AppColors.textFaint),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.display(20),
                      ),
                      if (last.isNotEmpty)
                        Text(
                          last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.display(20),
                        ),
                      if (player.jersey != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          player.jersey!.toString().padLeft(2, '0'),
                          style: AppTheme.display(
                            30,
                            color: AppColors.textPrimary.withValues(alpha: 0.18),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Nom coupé en deux lignes, comme sur la référence : prénom au-dessus,
  /// nom de famille en dessous.
  static (String, String) _splitName(String name) {
    final upper = name.toUpperCase();
    final cut = upper.indexOf(' ');
    return cut < 0
        ? (upper, '')
        : (upper.substring(0, cut), upper.substring(cut + 1));
  }
}
