import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A simple amplitude-driven bar visualizer. Not a real waveform render of
/// the audio buffer (that needs raw PCM access) — it's a live level meter,
/// which is what "smooth waveform animation" means for most recording UIs.
class WaveformBars extends StatelessWidget {
  const WaveformBars({super.key, required this.amplitude, this.barCount = 24});

  final double amplitude; // 0..1
  final int barCount;

  @override
  Widget build(BuildContext context) {
    final random = Random(42);
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(barCount, (i) {
          // Slight per-bar jitter so the bars don't move in lockstep, giving
          // a more organic look than a single shared height.
          final jitter = 0.6 + random.nextDouble() * 0.4;
          final heightFactor = (amplitude * jitter).clamp(0.05, 1.0);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 4,
            height: 8 + 56 * heightFactor,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}
