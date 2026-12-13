import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 39,
            height: 33,
            decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(5)),
            child: const Icon(Icons.play_arrow_rounded, color: kBg, size: 22),
          ),
          const SizedBox(height: 16),
          const Text('CineScope', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text('Find your next favorite movie',
              style: TextStyle(fontSize: 14, color: kMuted)),
        ]),
      ),
    );
  }
}
