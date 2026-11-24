import 'package:flutter/material.dart';

import '../state/game_controller.dart';

/// Makes the [GameController] available to the whole tree.
class GameScope extends InheritedNotifier<GameController> {
  const GameScope({super.key, required GameController controller, required super.child})
    : super(notifier: controller);

  /// Rebuilds the caller when the game changes.
  static GameController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameScope>()!.notifier!;

  static GameController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<GameScope>()!.notifier!;
}

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        duration: const Duration(milliseconds: 2500),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 84),
        backgroundColor: const Color(0xFF1A1208),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFB8860B)),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
}
