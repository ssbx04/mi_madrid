import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class NavItem {
  const NavItem({required this.label, required this.asset});
  final String label;

  /// Icône SVG dans `assets/icons`.
  final String asset;
}

/// Barre de navigation : les onglets inactifs se réduisent à leur icône,
/// l'onglet actif s'étire en pastille jaune avec son libellé. Le mouvement
/// remplace l'indicateur figé de la barre Material.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelect,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.stroke)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom,
      ),
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < items.length; i++)
              _Pill(
                item: items[i],
                active: i == index,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.item, required this.active, required this.onTap});

  final NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: 42,
        padding: EdgeInsets.symmetric(horizontal: active ? 16 : 12),
        decoration: BoxDecoration(
          color: active ? AppColors.yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(21),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pas de teinte uniforme : plusieurs icônes ont des détails
            // blancs (les faces du ballon) qu'un `srcIn` écraserait en aplat.
            // L'opacité suffit à distinguer l'état inactif.
            Opacity(
              opacity: active ? 1 : 0.38,
              child: SvgPicture.asset(item.asset, width: 23, height: 23),
            ),
            // Le libellé n'apparaît que sur l'onglet actif : quatre libellés
            // permanents encombraient la barre.
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: active
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        item.label.toUpperCase(),
                        style: AppTheme.labelOn(AppColors.textPrimary),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
