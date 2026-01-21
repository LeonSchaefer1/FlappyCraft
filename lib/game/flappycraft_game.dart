import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'dragon_player.dart';
import 'obstacle_manager.dart';
import 'parallax_background.dart';
import '../managers/audio_manager.dart';
import '../managers/score_manager.dart';

/// Game states for FlappyCraft
enum GameState {
  start,
  playing,
  gameOver,
}

/// Main game class for FlappyCraft
class FlappyCraftGame extends FlameGame
    with TapCallbacks, HasCollisionDetection {
  // Game state
  GameState _state = GameState.start;
  GameState get state => _state;

  // Components
  late DragonPlayer player;
  late ObstacleManager obstacleManager;
  late HellParallaxBackground background;

  // Managers
  late ScoreManager scoreManager;
  late GameAudioManager audioManager;

  // Game constants
  static const double gravity = 900.0;
  static const double jumpForce = -350.0;
  static const double obstacleSpeed = 200.0;
  static const double gapSize = 180.0;

  // Callbacks for UI overlays
  VoidCallback? onGameOver;
  VoidCallback? onScoreUpdate;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    try {
      // Initialize managers
      scoreManager = ScoreManager();
      await scoreManager.loadHighscore();

      audioManager = GameAudioManager();
      // Don't await audio - let it load in background
      audioManager.initialize();

      // Add parallax background
      background = HellParallaxBackground();
      await add(background);

      // Initialize player (but don't add yet)
      player = DragonPlayer();

      // Initialize obstacle manager (but don't add yet)
      obstacleManager = ObstacleManager();
    } catch (e) {
      debugPrint('Error during game initialization: $e');
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);

    switch (_state) {
      case GameState.start:
        startGame();
        break;
      case GameState.playing:
        player.jump();
        audioManager.playFlap();
        break;
      case GameState.gameOver:
        // Handled by overlay button
        break;
    }
  }

  /// Start a new game
  void startGame() {
    _state = GameState.playing;

    // Reset score
    scoreManager.resetScore();
    onScoreUpdate?.call();

    // Add player to game
    if (!player.isMounted) {
      add(player);
    }
    player.reset();

    // Add obstacle manager
    if (!obstacleManager.isMounted) {
      add(obstacleManager);
    }
    obstacleManager.reset();

    // Remove start overlay, show score
    overlays.remove('start');
    overlays.add('score');
  }

  /// Called when player collides with obstacle
  void gameOver() {
    if (_state != GameState.playing) return;

    _state = GameState.gameOver;
    audioManager.playGameOver();

    // Check for new highscore
    scoreManager.checkHighscore();

    // Stop obstacle spawning
    obstacleManager.stopSpawning();

    // Show game over overlay
    overlays.remove('score');
    overlays.add('gameOver');

    onGameOver?.call();
  }

  /// Restart the game from game over
  void restartGame() {
    // Remove all obstacles
    obstacleManager.removeAllObstacles();

    // Start fresh
    startGame();

    // Switch overlays
    overlays.remove('gameOver');
  }

  /// Add score when passing through gate
  void addScore() {
    if (_state != GameState.playing) return;

    scoreManager.addScore();
    audioManager.playPoint();
    onScoreUpdate?.call();
  }

  @override
  Color backgroundColor() => const Color(0xFF0A0505);
}
