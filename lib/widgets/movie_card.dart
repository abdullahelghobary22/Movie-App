import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../theme.dart';

/// Network image with a titled placeholder for loading / missing / failed.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, required this.movie, this.radius = 8, this.backdrop = false});
  final Movie movie;
  final double radius;
  final bool backdrop;

  Widget _placeholder() => Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        color: kCard,
        child: Text(movie.title,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: kMuted)),
      );

  @override
  Widget build(BuildContext context) {
    final url = backdrop ? (movie.backdropUrl ?? movie.posterUrl) : movie.posterUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? _placeholder()
          : Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              loadingBuilder: (_, child, p) => p == null ? child : _placeholder(),
              errorBuilder: (_, __, ___) => _placeholder(),
            ),
    );
  }
}

/// Poster + title + rating. Used in rails and grids.
class MovieCard extends StatelessWidget {
  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.onHeartTap,
    this.large = false,
  });
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback? onHeartTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          AspectRatio(
            aspectRatio: large ? 174 / 261 : 96 / 144,
            child: PosterImage(movie: movie),
          ),
          if (onHeartTap != null)
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onHeartTap,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.favorite, color: kAccent, size: 20),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        Text(movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: large ? 14 : 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text('★ ${movie.rating}  ·  ${movie.year}',
            style: const TextStyle(fontSize: 11, color: kMuted)),
      ]),
    );
  }
}

/// Two-column grid of movies (search results & favorites).
class MovieGrid extends StatelessWidget {
  const MovieGrid({super.key, required this.movies, required this.onTap, this.onHeartTap});
  final List<Movie> movies;
  final void Function(Movie) onTap;
  final void Function(Movie)? onHeartTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 13,
        childAspectRatio: 174 / 330,
      ),
      itemCount: movies.length,
      itemBuilder: (_, i) => MovieCard(
        movie: movies[i],
        large: true,
        onTap: () => onTap(movies[i]),
        onHeartTap: onHeartTap == null ? null : () => onHeartTap!(movies[i]),
      ),
    );
  }
}
