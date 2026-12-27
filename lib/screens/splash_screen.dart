import 'dart:math' show pi;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/poke_api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.apiService});

  final PokeApiService? apiService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    _playWelcomeSound();
    Future<void>.delayed(const Duration(milliseconds: 1250), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) =>
              MainNavigation(apiService: widget.apiService),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 350),
        ),
      );
    });
  }

  Future<void> _playWelcomeSound() async {
    try {
      await _audioPlayer.play(AssetSource('audio/pikachu_mad.mp3'));
    } catch (_) {
      // Abaikan error platform channel saat pengujian (widget test).
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOutCubic.transform(_controller.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(0, -28 * t),
                  child: Transform.rotate(
                    angle: 2 * pi * t,
                    child: Transform.scale(
                      scale: 1 - 0.36 * t,
                      child: const _LaunchMark(),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, 65 - 12 * t),
                  child: Opacity(
                    opacity: Curves.easeOut.transform(
                      const Interval(0.58, 1).transform(_controller.value),
                    ),
                    child: const Text(
                      'MonDéx',
                      style: TextStyle(
                        fontFamily: 'Wix Madefor Display',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172554),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ukuran dan warna awal mengikuti drawable Android mondex_mark.
class _LaunchMark extends StatelessWidget {
  const _LaunchMark();

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF172554);
    return Container(
      width: 172,
      height: 172,
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(color: navy, shape: BoxShape.circle),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const ClipOval(
            child: Column(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: Color(0xFFB91A24),
                    child: SizedBox.expand(),
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: ColoredBox(
                    color: Color(0xFFF8FAFC),
                    child: SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          const CircleAvatar(
            radius: 45,
            backgroundColor: navy,
            child: Text(
              'M',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 62,
                height: 1,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
