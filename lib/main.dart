import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/movie_cubits.dart';
import 'screens/splash_screen.dart';
import 'services/movie_service.dart';
import 'theme.dart';

void main() => runApp(const CineScopeApp());

class CineScopeApp extends StatefulWidget {
  const CineScopeApp({super.key});

  @override
  State<CineScopeApp> createState() => _CineScopeAppState();
}

class _CineScopeAppState extends State<CineScopeApp> {
  final _service = MovieService();

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: _service,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeCubit(_service)..load()),
          BlocProvider(create: (_) => SearchCubit(_service)),
          BlocProvider(create: (_) => FavoritesCubit(_service)..load()),
        ],
        child: MaterialApp(
          title: 'CineScope',
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
