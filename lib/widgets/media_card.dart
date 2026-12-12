import 'package:flutter/material.dart';

import '../models/media_item.dart';
import 'poster_image.dart';

// One poster inside the home grid.
class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: PosterImage(posterUrl: item.posterUrl, borderRadius: 12),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Row(
            children: <Widget>[
              Icon(Icons.star, size: 14, color: theme.colorScheme.tertiary),
              const SizedBox(width: 4),
              Text(item.voteAverage.toStringAsFixed(1), style: theme.textTheme.bodySmall),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.releaseYear,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
