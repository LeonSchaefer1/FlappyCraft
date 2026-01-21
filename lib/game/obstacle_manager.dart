import 'dart:math';
import 'package:flame/components.dart';

import 'flappycraft_game.dart';
import 'hell_gate.dart';

/// Manages spawning and removal of obstacles
class ObstacleManager extends Component with HasGameReference<FlappyCraftGame> {
  final Random _random = Random();
  
  double _spawnTimer = 0;
  static const double spawnInterval = 2.0; // Seconds between spawns
  
  bool _isSpawning = true;
  
  final List<HellGatePair> _gates = [];
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.state != GameState.playing || !_isSpawning) return;
    
    _spawnTimer += dt;
    
    if (_spawnTimer >= spawnInterval) {
      _spawnTimer = 0;
      _spawnGate();
    }
    
    // Clean up removed gates
    _gates.removeWhere((gate) => !gate.isMounted);
  }
  
  /// Spawn a new gate pair at the right edge of screen
  void _spawnGate() {
    final screenHeight = game.size.y;
    final screenWidth = game.size.x;
    
    // Calculate random gap position
    final minGapY = screenHeight * 0.2;
    final maxGapY = screenHeight * 0.8;
    final gapCenterY = minGapY + _random.nextDouble() * (maxGapY - minGapY);
    
    final gate = HellGatePair(
      gapCenterY: gapCenterY,
      gapSize: FlappyCraftGame.gapSize,
      position: Vector2(screenWidth + 50, 0),
    );
    
    _gates.add(gate);
    game.add(gate);
  }
  
  /// Reset the obstacle manager
  void reset() {
    _spawnTimer = 0;
    _isSpawning = true;
    removeAllObstacles();
  }
  
  /// Stop spawning new obstacles
  void stopSpawning() {
    _isSpawning = false;
  }
  
  /// Remove all obstacles from the game
  void removeAllObstacles() {
    for (final gate in _gates) {
      if (gate.isMounted) {
        gate.removeFromParent();
      }
    }
    _gates.clear();
  }
}
