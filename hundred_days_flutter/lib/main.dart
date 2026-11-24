import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/game_data.dart';
import 'engine/save_engine.dart';
import 'state/game_controller.dart';
import 'ui/scope.dart';
import 'ui/screens/game_shell.dart';
import 'ui/screens/title_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await GameData.load(rootBundle.loadString);
  final saves = SaveEngine(await SharedPreferences.getInstance());
  runApp(HundredDaysApp(controller: GameController(saves)));
}

class HundredDaysApp extends StatefulWidget {
  const HundredDaysApp({super.key, required this.controller});
  final GameController controller;

  @override
  State<HundredDaysApp> createState() => _HundredDaysAppState();
}

class _HundredDaysAppState extends State<HundredDaysApp> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) => GameScope(
    controller: widget.controller,
    child: MaterialApp(
      title: '100 Days to Save the World',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _playing
          ? GameShell(
              onExit: () async {
                await widget.controller.quitRun();
                if (mounted) setState(() => _playing = false);
              },
            )
          : TitleScreen(onPlay: () => setState(() => _playing = true)),
    ),
  );
}
