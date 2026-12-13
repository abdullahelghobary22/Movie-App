import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/movie_cubits.dart';
import '../models/movie.dart';
import '../theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBg,
        title: const Text('Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: kCard,
              child: Icon(Icons.person, size: 48, color: kMuted),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text('Movie lover', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text('Guest', style: TextStyle(fontSize: 14, color: kMuted)),
          ),
          const SizedBox(height: 28),
          BlocBuilder<FavoritesCubit, List<Movie>>(
            builder: (context, favorites) => _InfoTile(
              icon: Icons.favorite,
              label: 'Saved favorites',
              value: '${favorites.length}',
            ),
          ),
          const SizedBox(height: 12),
          const _InfoTile(icon: Icons.info_outline, label: 'Version', value: '1.0.0'),
          const SizedBox(height: 24),
          const Text(
            'This product uses the TMDB API but is not endorsed or certified by TMDB.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: kMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, color: kAccent, size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 14, color: kMuted)),
      ]),
    );
  }
}