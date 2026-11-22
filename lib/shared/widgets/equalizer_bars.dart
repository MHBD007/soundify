import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated equalizer bars for the full-screen player.
/// It is a visual effect that moves while music plays (it does not analyse
/// the real audio spectrum) and flattens when paused.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({super.key, required this.active, this.bars = 22, this.height = 56});

  final bool active;
  final int bars;
  final double height;

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(EqualizerBars old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.active && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < widget.bars; i++)
              Container(
                width: 6,
                height: widget.active
                    ? 8 +
                        (widget.height - 8) *
                            (0.5 + 0.5 * math.sin(2 * math.pi * (_c.value * (1 + i % 3) + i * 0.37)))
                    : 6,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
