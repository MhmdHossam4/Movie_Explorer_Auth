import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/media_detail.dart';
import '../models/media_item.dart';
import 'app_providers.dart';

class MediaDetailArgs {
  const MediaDetailArgs({required this.type, required this.id});

  final MediaType type;
  final int id;

  @override
  bool operator ==(Object other) {
    return other is MediaDetailArgs && other.type == type && other.id == id;
  }

  @override
  int get hashCode => Object.hash(type, id);
}

// One request per movie / series, cached while the screen is open.
final mediaDetailProvider =
    FutureProvider.autoDispose.family<MediaDetail, MediaDetailArgs>(
  (Ref ref, MediaDetailArgs args) {
    final service = ref.watch(tmdbServiceProvider);
    return service.fetchDetails(args.type, args.id);
  },
);
