import 'package:flutter/material.dart';

// Shows the poster from TMDB, or our local image when there is none.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, required this.posterUrl, this.borderRadius = 0});

  final String posterUrl;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox.expand(
        child: posterUrl.isEmpty
            ? Image.asset('assets/images/poster_placeholder.png', fit: BoxFit.cover)
            : Image.network(
                posterUrl,
                fit: BoxFit.cover,
                loadingBuilder: (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? progress,
                ) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return Image.asset(
                    'assets/images/poster_placeholder.png',
                    fit: BoxFit.cover,
                  );
                },
              ),
      ),
    );
  }
}
