import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/media_item.dart';
import '../providers/favorites_provider.dart';
import '../router/app_routes.dart';
import '../widgets/poster_image.dart';
import '../widgets/state_views.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<MediaItem> favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: favorites.isEmpty
          ? const EmptyView(
              message: 'مفيش حاجة في المفضلة',
              hint: 'افتح أي فيلم أو مسلسل واضغط على القلب',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (BuildContext context, int index) {
                final MediaItem item = favorites[index];
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: 48,
                      height: 72,
                      child: PosterImage(
                        posterUrl: item.posterUrl,
                        borderRadius: 8,
                      ),
                    ),
                    title: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${item.typeLabel} • ${item.releaseYear} • '
                      '${item.voteAverage.toStringAsFixed(1)}',
                    ),
                    trailing: IconButton(
                      tooltip: 'شيل من المفضلة',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          ref.read(favoritesProvider.notifier).toggle(item),
                    ),
                    onTap: () => context.pushNamed(
                      AppRoutes.detailsName,
                      pathParameters: <String, String>{
                        'type': item.type.name,
                        'id': '${item.id}',
                      },
                      extra: item,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
