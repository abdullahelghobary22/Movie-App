import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_screen.dart';
import '../cubits/movie_cubits.dart';
import '../models/movie.dart';
import '../theme.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSearchTap});
  final VoidCallback onSearchTap;

  void _open(BuildContext context, Movie m) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailsScreen(movie: m)));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const Center(child: CircularProgressIndicator(color: kAccent));
        }
        if (state.status == Status.error) {
          return MessageView(
            icon: Icons.cloud_off,
            title: 'Something went wrong',
            message: state.error,
            buttonText: 'Try again',
            onPressed: context.read<HomeCubit>().load,
          );
        }
        final featured = state.featured!;
        return RefreshIndicator(
          color: kAccent,
          onRefresh: context.read<HomeCubit>().load,
          child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
            _header(context),
            _searchBar(),
            const SizedBox(height: 12),
            _featured(context, featured),
            const SizedBox(height: 20),
            _rail(context, 'Popular movies', state.popular),
            _rail(context, 'Top rated', state.topRated),
          ]),
        );
      },
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(children: [
          const Icon(Icons.movie_filter, color: kAccent, size: 26),
          const SizedBox(width: 9),
          const Text('CineScope', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: kCard,
              child: Icon(Icons.person_outline, color: kMuted),
            ),
          ),
        ]),
      );

  Widget _searchBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTap: onSearchTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12)),
            child: const Row(children: [
              Icon(Icons.search, color: kMuted),
              SizedBox(width: 12),
              Text('Search movies', style: TextStyle(color: kMuted, fontSize: 14)),
            ]),
          ),
        ),
      );

  Widget _featured(BuildContext context, Movie m) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 130,
            child: Stack(children: [
              Positioned.fill(child: PosterImage(movie: m, radius: 12, backdrop: true)),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
                  child: const Text('FEATURED',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .5)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Text(m.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text.rich(TextSpan(style: const TextStyle(fontSize: 12), children: [
            TextSpan(text: '★ ${m.rating}', style: const TextStyle(color: kAccent, fontWeight: FontWeight.w600)),
            TextSpan(text: '   ${m.year}  ·  ${m.genres}', style: const TextStyle(color: kMuted)),
          ])),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: () => _open(context, m),
              style: FilledButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: kBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('View movie', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      );

  Widget _rail(BuildContext context, String title, List<Movie> movies) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const Text('See all', style: TextStyle(fontSize: 12, color: kAccent)),
          ]),
        ),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(
              width: 96,
              child: MovieCard(movie: movies[i], onTap: () => _open(context, movies[i])),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ]);
}