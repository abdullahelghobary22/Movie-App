import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/movie_cubits.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../theme.dart';
import '../widgets/movie_card.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.movie});
  final Movie movie;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Movie movie = widget.movie;

  @override
  void initState() {
    super.initState();
    // Show what we have right away, then fill in runtime / director.
    context.read<MovieService>().details(movie.id).then((full) {
      if (mounted) setState(() => movie = full);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        _backdrop(context),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _header(),
            const SizedBox(height: 20),
            Text(movie.genres, style: const TextStyle(fontSize: 13, color: kMuted)),
            const SizedBox(height: 18),
            _favoriteButton(),
            const _Line(),
            const Text('Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(movie.overview,
                style: const TextStyle(fontSize: 14, height: 1.55, color: Color(0xFFDDDDDD))),
            const _Line(),
            Row(children: [
              Expanded(child: _fact('Runtime', movie.runtime)),
              Expanded(child: _fact('Release date', movie.releaseDate)),
            ]),
            const SizedBox(height: 20),
            _fact('Director', movie.director),
            const SizedBox(height: 32),
          ]),
        ),
      ]),
    );
  }

  Widget _backdrop(BuildContext context) => SizedBox(
        height: 245,
        child: Stack(fit: StackFit.expand, children: [
          PosterImage(movie: movie, radius: 0, backdrop: true),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, kBg],
                stops: [0.4, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );

  Widget _header() => Transform.translate(
        offset: const Offset(0, -27),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 102, height: 153, child: PosterImage(movie: movie)),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 43),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(movie.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (movie.year > 0)
                  Text('${movie.year}', style: const TextStyle(fontSize: 13, color: kMuted)),
                const SizedBox(height: 10),
                Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '★ ${movie.rating}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kAccent)),
                  const TextSpan(text: '  / 10', style: TextStyle(fontSize: 12, color: kMuted)),
                ])),
              ]),
            ),
          ),
        ]),
      );

  Widget _favoriteButton() => BlocBuilder<FavoritesCubit, List<Movie>>(
        builder: (context, favorites) {
          final isFav = favorites.any((m) => m.id == movie.id);
          return SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => context.read<FavoritesCubit>().toggle(movie),
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? kAccent : Colors.white),
              label: Text(isFav ? 'In favorites' : 'Add to favorites',
                  style: const TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF444444)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          );
        },
      );

  Widget _fact(String label, String value) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 14)),
      ]);
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Divider(height: 1, color: Color(0xFF2C2C2C)),
      );
}
