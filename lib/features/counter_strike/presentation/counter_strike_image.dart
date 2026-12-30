import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;

class CounterStrikeImage extends StatelessWidget {
  const CounterStrikeImage(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: '$url/360fx270f',
    fit: .contain,
    fadeInDuration: Durations.short3,
    errorWidget: (context, _, _) => iconoir.MediaImage(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
