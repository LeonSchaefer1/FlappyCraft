import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'flappycraft_game.dart';

/// A pair of hell gates (top and bottom) with a gap for the player
class HellGatePair extends PositionComponent with HasGameReference<FlappyCraftGame> {
  final double gapCenterY;
  final double gapSize;
  
  late HellGate topGate;
  late HellGate bottomGate;
  late ScoreTrigger scoreTrigger;
  
  bool _scored = false;
  
  HellGatePair({
    required this.gapCenterY,
    required this.gapSize,
    required Vector2 position,
  }) : super(position: position);
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    const gateWidth = 80.0;
    
    // Calculate gate heights
    final topGateHeight = gapCenterY - gapSize / 2;
    final bottomGateY = gapCenterY + gapSize / 2;
    final bottomGateHeight = game.size.y - bottomGateY;
    
    // Create top gate (pointing down)
    topGate = HellGate(
      size: Vector2(gateWidth, topGateHeight),
      position: Vector2(0, 0),
      isFlipped: true,
    );
    add(topGate);
    
    // Create bottom gate (pointing up)
    bottomGate = HellGate(
      size: Vector2(gateWidth, bottomGateHeight),
      position: Vector2(0, bottomGateY),
      isFlipped: false,
    );
    add(bottomGate);
    
    // Create score trigger in the gap
    scoreTrigger = ScoreTrigger(
      size: Vector2(10, gapSize),
      position: Vector2(gateWidth / 2 - 5, gapCenterY - gapSize / 2),
      onScore: () {
        if (!_scored) {
          _scored = true;
          game.addScore();
        }
      },
    );
    add(scoreTrigger);
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.state != GameState.playing) return;
    
    // Move left
    position.x -= FlappyCraftGame.obstacleSpeed * dt;
    
    // Remove when off screen
    if (position.x < -100) {
      removeFromParent();
    }
  }
}

/// A single hell gate obstacle
class HellGate extends PositionComponent with CollisionCallbacks {
  final bool isFlipped;
  
  HellGate({
    required Vector2 size,
    required Vector2 position,
    required this.isFlipped,
  }) : super(size: size, position: position);
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Add hitbox
    add(RectangleHitbox());
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _drawGate(canvas);
  }
  
  void _drawGate(Canvas canvas) {
    final gateWidth = size.x;
    final gateHeight = size.y;
    
    // Stone gradient colors
    const stoneColor1 = Color(0xFF1a1a1a);
    const stoneColor2 = Color(0xFF2d2d2d);
    const stoneColor3 = Color(0xFF1f1f1f);
    
    // Rune glow colors
    const runeColor = Color(0xFFFF6600);
    const runeGlow = Color(0xFFFF3300);
    
    // Main stone body
    final stonePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const [stoneColor1, stoneColor2, stoneColor3, stoneColor2, stoneColor1],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, gateWidth, gateHeight));
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, gateWidth, gateHeight),
      stonePaint,
    );
    
    // Stone block pattern
    final blockPaint = Paint()
      ..color = const Color(0xFF0a0a0a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    // Horizontal lines
    final blockHeight = 50.0;
    for (double y = blockHeight; y < gateHeight; y += blockHeight) {
      canvas.drawLine(
        Offset(0, y),
        Offset(gateWidth, y),
        blockPaint,
      );
    }
    
    // Vertical lines (staggered)
    for (int row = 0; row * blockHeight < gateHeight; row++) {
      final offset = (row % 2 == 0) ? gateWidth / 2 : gateWidth / 4;
      final y = row * blockHeight;
      canvas.drawLine(
        Offset(offset, y),
        Offset(offset, min(y + blockHeight, gateHeight)),
        blockPaint,
      );
      
      if (row % 2 == 0 && offset != gateWidth * 0.75) {
        canvas.drawLine(
          Offset(gateWidth * 0.75, y),
          Offset(gateWidth * 0.75, min(y + blockHeight, gateHeight)),
          blockPaint,
        );
      }
    }
    
    // Glowing runes
    final runePaint = Paint()
      ..color = runeColor
      ..style = PaintingStyle.fill;
    
    final runeGlowPaint = Paint()
      ..color = runeGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    
    // Draw runes along the gate
    final runeSpacing = 80.0;
    final startY = isFlipped ? gateHeight - 30 : 30;
    final direction = isFlipped ? -1.0 : 1.0;
    
    for (int i = 0; i * runeSpacing < gateHeight - 60; i++) {
      final runeY = startY + (i * runeSpacing * direction);
      
      if (runeY < 0 || runeY > gateHeight) continue;
      
      // Different rune patterns
      switch (i % 4) {
        case 0:
          // Diamond rune
          _drawDiamondRune(canvas, gateWidth / 2, runeY, runePaint, runeGlowPaint);
          break;
        case 1:
          // Circle rune
          _drawCircleRune(canvas, gateWidth / 2, runeY, runePaint, runeGlowPaint);
          break;
        case 2:
          // Triangle rune
          _drawTriangleRune(canvas, gateWidth / 2, runeY, runePaint, runeGlowPaint, isFlipped);
          break;
        case 3:
          // Cross rune
          _drawCrossRune(canvas, gateWidth / 2, runeY, runePaint, runeGlowPaint);
          break;
      }
    }
    
    // Edge shadows for depth
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4);
    canvas.drawRect(Rect.fromLTWH(0, 0, 8, gateHeight), shadowPaint);
    canvas.drawRect(Rect.fromLTWH(gateWidth - 8, 0, 8, gateHeight), shadowPaint);
    
    // Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1);
    canvas.drawRect(Rect.fromLTWH(6, 0, 2, gateHeight), highlightPaint);
    
    // Pointed end decoration
    if (isFlipped) {
      // Point at bottom
      _drawGatePoint(canvas, gateWidth, gateHeight, true);
    } else {
      // Point at top
      _drawGatePoint(canvas, gateWidth, 0, false);
    }
  }
  
  void _drawGatePoint(Canvas canvas, double width, double baseY, bool pointDown) {
    // Direction is used implicitly through pointDown check
    
    final pointPaint = Paint()
      ..color = const Color(0xFF1a1a1a);
    
    // Spikes along the edge
    final spikeWidth = 20.0;
    final spikeHeight = 25.0;
    
    for (double x = spikeWidth / 2; x < width; x += spikeWidth) {
      final spikePath = Path();
      
      if (pointDown) {
        spikePath.moveTo(x - spikeWidth / 2, baseY);
        spikePath.lineTo(x, baseY + spikeHeight);
        spikePath.lineTo(x + spikeWidth / 2, baseY);
      } else {
        spikePath.moveTo(x - spikeWidth / 2, baseY);
        spikePath.lineTo(x, baseY - spikeHeight);
        spikePath.lineTo(x + spikeWidth / 2, baseY);
      }
      spikePath.close();
      
      canvas.drawPath(spikePath, pointPaint);
      
      // Glow on spike tips
      final glowPaint = Paint()
        ..color = const Color(0xFFFF4400).withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      
      canvas.drawCircle(
        Offset(x, baseY + (pointDown ? spikeHeight : -spikeHeight)),
        4,
        glowPaint,
      );
    }
  }
  
  void _drawDiamondRune(Canvas canvas, double x, double y, Paint fill, Paint glow) {
    final path = Path()
      ..moveTo(x, y - 12)
      ..lineTo(x + 10, y)
      ..lineTo(x, y + 12)
      ..lineTo(x - 10, y)
      ..close();
    
    canvas.drawPath(path, glow);
    canvas.drawPath(path, fill);
    canvas.drawCircle(Offset(x, y), 3, fill);
  }
  
  void _drawCircleRune(Canvas canvas, double x, double y, Paint fill, Paint glow) {
    canvas.drawCircle(Offset(x, y), 12, glow);
    canvas.drawCircle(Offset(x, y), 10, Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
    canvas.drawCircle(Offset(x, y), 4, fill);
  }
  
  void _drawTriangleRune(Canvas canvas, double x, double y, Paint fill, Paint glow, bool inverted) {
    final direction = inverted ? -1.0 : 1.0;
    
    final path = Path()
      ..moveTo(x - 12, y + 10 * direction)
      ..lineTo(x, y - 10 * direction)
      ..lineTo(x + 12, y + 10 * direction)
      ..close();
    
    canvas.drawPath(path, glow);
    canvas.drawPath(path, Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
    canvas.drawCircle(Offset(x, y), 3, fill);
  }
  
  void _drawCrossRune(Canvas canvas, double x, double y, Paint fill, Paint glow) {
    final crossPaint = Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    
    // Glow
    canvas.drawLine(Offset(x, y - 12), Offset(x, y + 12), glow);
    canvas.drawLine(Offset(x - 12, y), Offset(x + 12, y), glow);
    
    // Cross
    canvas.drawLine(Offset(x, y - 10), Offset(x, y + 10), crossPaint);
    canvas.drawLine(Offset(x - 10, y), Offset(x + 10, y), crossPaint);
    
    // Center circle
    canvas.drawCircle(Offset(x, y), 5, Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }
}

/// Invisible trigger to detect when player passes through gap
class ScoreTrigger extends PositionComponent with CollisionCallbacks {
  final VoidCallback onScore;
  
  ScoreTrigger({
    required Vector2 size,
    required Vector2 position,
    required this.onScore,
  }) : super(size: size, position: position);
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    add(RectangleHitbox(
      isSolid: false,
    ));
  }
  
  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    
    // Check if it's the player
    if (other.runtimeType.toString() == 'DragonPlayer') {
      onScore();
    }
  }
}
