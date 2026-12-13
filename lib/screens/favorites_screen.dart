import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/movie_cubits.dart';
import '../models/movie.dart';
import '../theme.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_card.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.onDiscover});
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text('Favorites', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
      ),
      Expanded(
        child: BlocBuilder<FavoritesCubit, List<Movie>>(
          builder: (context, movies) {
            if (movies.isEmpty) {
              return MessageView(
                icon: Icons.favorite_border,
                title: 'Your next favorites live here',
                message: 'Save movies you want to come back to.\nTap the heart on any movie to add it.',
                buttonText: 'Discover movies',
                onPressed: onDiscover,
              );
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text('${movies.length} movies saved',
                    style: const TextStyle(fontSize: 13, color: kMuted)),
              ),
              Expanded(
                child: MovieGrid(
                  movies: movies,
                  onHeartTap: context.read<FavoritesCubit>().toggle,
                  onTap: (m) => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => DetailsScreen(movie: m))),
                ),
              ),
            ]);
          },
        ),
      ),
    ]);
  }
}
