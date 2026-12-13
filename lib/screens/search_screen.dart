import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/movie_cubits.dart';
import '../models/movie.dart';
import '../theme.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_card.dart';
import 'details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Movie m) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailsScreen(movie: m)));

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Text('Search', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: _controller,
          onChanged: (v) {
            setState(() {}); // refresh the clear button
            cubit.onChanged(v);
          },
          decoration: InputDecoration(
            hintText: 'Search movies',
            hintStyle: const TextStyle(color: kMuted),
            prefixIcon: const Icon(Icons.search, color: kMuted),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18, color: kMuted),
                    onPressed: () {
                      _controller.clear();
                      setState(() {});
                      cubit.onChanged('');
                    },
                  ),
            filled: true,
            fillColor: kCard,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(
        child: BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) {
            switch (state.status) {
              case Status.initial:
                return const Center(
                    child: Text('Search for a movie title', style: TextStyle(color: kMuted)));
              case Status.loading:
                return const Center(child: CircularProgressIndicator(color: kAccent));
              case Status.error:
                return MessageView(
                  icon: Icons.cloud_off,
                  title: 'Something went wrong',
                  message: state.error,
                  buttonText: 'Try again',
                  onPressed: cubit.retry,
                );
              case Status.success:
                if (state.results.isEmpty) {
                  return const MessageView(
                    icon: Icons.search,
                    title: 'No movies found',
                    message: 'Try another title or check your spelling.',
                  );
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Movies', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('${state.results.length} results',
                          style: const TextStyle(fontSize: 12, color: kMuted)),
                    ]),
                  ),
                  Expanded(child: MovieGrid(movies: state.results, onTap: _open)),
                ]);
            }
          },
        ),
      ),
    ]);
  }
}
