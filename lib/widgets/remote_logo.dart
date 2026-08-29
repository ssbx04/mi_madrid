import 'package:flutter/material.dart';

/// Logo distant (écusson de club, logo de compétition) avec un repli
/// silencieux : une image manquante ne doit jamais trouer la mise en page.
class RemoteLogo extends StatelessWidget {
  const RemoteLogo({super.key, required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = SizedBox(width: size, height: size);
    if (url == null || url!.isEmpty) return placeholder;

    return Image.network(
      url!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}
