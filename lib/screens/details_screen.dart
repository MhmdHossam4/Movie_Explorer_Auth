import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_exception.dart';
import '../models/media_detail.dart';
import '../models/media_item.dart';
import '../providers/favorites_provider.dart';
import '../providers/media_detail_provider.dart';
import '../widgets/poster_image.dart';
import '../widgets/state_views.dart';

class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({
    super.key,
    required this.type,
    required this.id,
    this.preview,
  });

  final MediaType type;
  final int id;
  final MediaItem? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MediaDetailArgs args = MediaDetailArgs(type: type, id: id);
    final AsyncValue<MediaDetail> detailState = ref.watch(mediaDetailProvider(args));
    final MediaItem? item = preview;

    return Scaffold(
      appBar: AppBar(
        title: Text(item?.title ?? 'التفاصيل'),
        actions: <Widget>[
          if (item != null) _FavoriteButton(item: item),
        ],
      ),
      body: detailState.when(
        data: (MediaDetail detail) => _DetailsBody(detail: detail),
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stack) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'حصل خطأ غير متوقع، جرب تاني',
          onRetry: () => ref.invalidate(mediaDetailProvider(args)),
        ),
      ),
    );
  }
}

class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isFavorite = ref.watch(
      favoritesProvider.select(
        (List<MediaItem> items) => items.any(
          (MediaItem saved) => saved.id == item.id && saved.type == item.type,
        ),
      ),
    );

    return IconButton(
      tooltip: isFavorite ? 'شيل من المفضلة' : 'أضف للمفضلة',
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      onPressed: () => ref.read(favoritesProvider.notifier).toggle(item),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.detail});

  final MediaDetail detail;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: SizedBox(
              width: 200,
              height: 300,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PosterImage(posterUrl: detail.posterUrl, borderRadius: 16),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Chip(
                      label: Text(detail.typeLabel),
                      backgroundColor: theme.colorScheme.surface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(detail.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.star, size: 18, color: theme.colorScheme.tertiary),
                  const SizedBox(width: 4),
                  Text('${detail.voteAverage.toStringAsFixed(1)} (${detail.voteCount})'),
                ],
              ),
              Text(detail.releaseYear),
              Text(detail.runtimeText),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: detail.genres
                .map((String genre) => Chip(label: Text(genre)))
                .toList(),
          ),
          if (detail.tagline.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              '"${detail.tagline}"',
              textAlign: TextAlign.start,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('القصة', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          // TMDB sends the overview in English, so we draw it left to right.
          Text(
            detail.overview.isEmpty
                ? 'مفيش وصف متاح للعمل ده.'
                : detail.overview,
            textAlign: TextAlign.start,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
