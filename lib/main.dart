import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/flappycraft_game.dart';
import 'ui/start_screen.dart';
import 'ui/game_over_screen.dart';
import 'ui/score_display.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock to portrait mode for mobile game
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Hide status bar for immersive gameplay
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );
  
  runApp(const FlappyCraftApp());
}

class FlappyCraftApp extends StatelessWidget {
  const FlappyCraftApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlappyCraft',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0505),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late FlappyCraftGame _game;
  
  @override
  void initState() {
    super.initState();
    _game = FlappyCraftGame();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<FlappyCraftGame>(
        game: _game,
        overlayBuilderMap: {
          'start': (context, game) => StartScreen(game: game),
          'gameOver': (context, game) => GameOverScreen(game: game),
          'score': (context, game) => ScoreDisplay(game: game),
        },
        initialActiveOverlays: const ['start'],
        loadingBuilder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFF6600),
          ),
        ),
        errorBuilder: (context, error) => Center(
          child: Text(
            'Error: $error',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
