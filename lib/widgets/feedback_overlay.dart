import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

void showSuccessFeedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeOutBack,
              begin: const Offset(0, 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
              ).animate().fadeIn(duration: 400.ms, delay: 50.ms),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF3D7A4A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
}

void showErrorFeedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_rounded,
              color: Colors.white,
              size: 20,
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeOutBack,
              begin: const Offset(0, 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
              ).animate().fadeIn(duration: 400.ms, delay: 50.ms),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFA04040),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
}

void showInfoFeedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.info_rounded,
              color: Colors.white,
              size: 20,
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeOutBack,
              begin: const Offset(0, 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
              ).animate().fadeIn(duration: 400.ms, delay: 50.ms),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2C3E50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
}

Future<bool> showUndoFeedback(BuildContext context, String message) async {
  if (!context.mounted) return false;
  bool undone = false;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.delete_outline,
              color: Colors.white,
              size: 20,
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeOutBack,
              begin: const Offset(0, 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
              ).animate().fadeIn(duration: 400.ms, delay: 50.ms),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: const Color(0xFFD4C4A8),
          onPressed: () => undone = true,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2C3E50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 4),
      ),
    );
  await Future.delayed(const Duration(seconds: 4, milliseconds: 200));
  return undone;
}
