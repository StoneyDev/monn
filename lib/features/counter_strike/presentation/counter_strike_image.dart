import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;

class CounterStrikeImage extends StatelessWidget {
  const CounterStrikeImage(this.id, {super.key});

  /// Identifier of the image on Steam's servers.
  final String id;

  static const _baseUrl =
      'https://community.akamai.steamstatic.com/economy/image';

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: '$_baseUrl/$id/360fx270f',
    fit: .contain,
    fadeInDuration: Durations.short3,
    errorWidget: (context, _, _) => iconoir.MediaImage(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
