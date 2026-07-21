import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/constants.dart';

class AnimatedAddCaseFab extends StatefulWidget {
  const AnimatedAddCaseFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<AnimatedAddCaseFab> createState() => _AnimatedAddCaseFabState();
}

class _AnimatedAddCaseFabState extends State<AnimatedAddCaseFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: AdvocatoAnimations.fast,
          curve: AdvocatoAnimations.pressCurve,
          child: FloatingActionButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              setState(() => _pressed = true);
              widget.onPressed();
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted) setState(() => _pressed = false);
              });
            },
            child: const Icon(Icons.add),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .scale(
          begin: const Offset(0.85, 0.85),
          duration: 400.ms,
          curve: Curves.easeOutBack,
        );
  }
}
