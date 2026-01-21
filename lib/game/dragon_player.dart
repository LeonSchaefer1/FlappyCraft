import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'flappycraft_game.dart';
import 'hell_gate.dart';

/// The player-controlled dragon character
class DragonPlayer extends PositionComponent
    with HasGameReference<FlappyCraftGame>, CollisionCallbacks {
  // Physics
  double velocityY = 0;
  
  // Animation
  double _wingAngle = 0;
  double _wingDirection = 1;
  
  // Size
  static const double dragonSize = 50;
  
  DragonPlayer() : super(
    size: Vector2(dragonSize, dragonSize),
    anchor: Anchor.center,
  );
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Add hitbox for collision detection
    add(CircleHitbox(
      radius: dragonSize * 0.35,
      position: Vector2(dragonSize * 0.5, dragonSize * 0.5),
      anchor: Anchor.center,
    ));
    
    reset();
  }
  
  /// Reset player to starting position
  void reset() {
    // Position player at left-center of screen
    position = Vector2(
      game.size.x * 0.25,
      game.size.y * 0.5,
    );
    velocityY = 0;
    _wingAngle = 0;
  }
  
  /// Make the dragon jump/flap
  void jump() {
    velocityY = FlappyCraftGame.jumpForce;
    _wingAngle = -0.3; // Wings up during jump
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.state != GameState.playing) return;
    
    // Apply gravity
    velocityY += FlappyCraftGame.gravity * dt;
    
    // Update position
    position.y += velocityY * dt;
    
    // Wing animation
    _wingAngle += _wingDirection * dt * 8;
    if (_wingAngle > 0.3) {
      _wingDirection = -1;
    } else if (_wingAngle < -0.3) {
      _wingDirection = 1;
    }
    
    // Check bounds (top and bottom of screen)
    if (position.y < 0 || position.y > game.size.y) {
      game.gameOver();
    }
    
    // Rotate based on velocity
    angle = (velocityY / 800).clamp(-0.5, 0.5);
  }
  
  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    
    if (other is HellGate) {
      game.gameOver();
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Draw the dragon programmatically
    _drawDragon(canvas);
  }
  
  /// Draw the dragon sprite using Canvas
  void _drawDragon(Canvas canvas) {
    final centerX = size.x / 2;
    final centerY = size.y / 2;
    
    // Colors
    const bodyColor = Color(0xFF8B0000);
    const darkBodyColor = Color(0xFF4A0000);
    const wingColor = Color(0xFF6B0000);
    const eyeColor = Color(0xFFFF6600);
    const eyeGlowColor = Color(0xFFFFFF00);
    
    // Body paint
    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    
    final darkPaint = Paint()
      ..color = darkBodyColor
      ..style = PaintingStyle.fill;
    
    final wingPaint = Paint()
      ..color = wingColor
      ..style = PaintingStyle.fill;
    
    final outlinePaint = Paint()
      ..color = const Color(0xFF1A0000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    // Save canvas state for wing rotation
    canvas.save();
    
    // Draw wing (behind body)
    canvas.save();
    canvas.translate(centerX - 5, centerY - 10);
    canvas.rotate(_wingAngle);
    
    final wingPath = Path()
      ..moveTo(0, 0)
      ..lineTo(-15, -20)
      ..lineTo(-8, -12)
      ..lineTo(-5, -18)
      ..lineTo(0, -10)
      ..lineTo(5, -15)
      ..lineTo(5, 0)
      ..close();
    
    canvas.drawPath(wingPath, wingPaint);
    canvas.drawPath(wingPath, outlinePaint);
    canvas.restore();
    
    // Draw tail
    final tailPath = Path()
      ..moveTo(centerX - 20, centerY)
      ..quadraticBezierTo(
        centerX - 30, centerY + 5,
        centerX - 35, centerY,
      )
      ..quadraticBezierTo(
        centerX - 30, centerY - 3,
        centerX - 20, centerY - 2,
      )
      ..close();
    
    canvas.drawPath(tailPath, bodyPaint);
    canvas.drawPath(tailPath, outlinePaint);
    
    // Draw body (ellipse)
    final bodyRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: 30,
      height: 20,
    );
    canvas.drawOval(bodyRect, bodyPaint);
    canvas.drawOval(bodyRect, outlinePaint);
    
    // Draw belly
    final bellyPaint = Paint()
      ..color = const Color(0xFF600000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    final bellyPath = Path()
      ..moveTo(centerX - 10, centerY + 3)
      ..quadraticBezierTo(centerX, centerY + 8, centerX + 10, centerY + 3);
    canvas.drawPath(bellyPath, bellyPaint);
    
    // Draw legs
    final legPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    
    // Back leg
    final backLegPath = Path()
      ..moveTo(centerX - 8, centerY + 8)
      ..lineTo(centerX - 10, centerY + 18)
      ..lineTo(centerX - 6, centerY + 18)
      ..lineTo(centerX - 4, centerY + 8)
      ..close();
    canvas.drawPath(backLegPath, legPaint);
    
    // Front leg
    final frontLegPath = Path()
      ..moveTo(centerX + 6, centerY + 6)
      ..lineTo(centerX + 8, centerY + 16)
      ..lineTo(centerX + 12, centerY + 16)
      ..lineTo(centerX + 10, centerY + 6)
      ..close();
    canvas.drawPath(frontLegPath, legPaint);
    
    // Draw neck
    final neckPath = Path()
      ..moveTo(centerX + 12, centerY - 3)
      ..quadraticBezierTo(centerX + 18, centerY - 8, centerX + 22, centerY - 10);
    
    canvas.drawPath(
      neckPath,
      Paint()
        ..color = bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    
    // Draw head
    final headRect = Rect.fromCenter(
      center: Offset(centerX + 22, centerY - 12),
      width: 16,
      height: 12,
    );
    canvas.drawOval(headRect, bodyPaint);
    canvas.drawOval(headRect, outlinePaint);
    
    // Draw snout
    final snoutPath = Path()
      ..moveTo(centerX + 28, centerY - 12)
      ..lineTo(centerX + 35, centerY - 14)
      ..lineTo(centerX + 35, centerY - 10)
      ..lineTo(centerX + 30, centerY - 8)
      ..close();
    canvas.drawPath(snoutPath, bodyPaint);
    canvas.drawPath(snoutPath, outlinePaint);
    
    // Draw nostril with glow
    final nostrilPaint = Paint()
      ..color = const Color(0xFFFF4400)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(centerX + 33, centerY - 13), 2, nostrilPaint);
    
    // Draw horns
    final hornPath1 = Path()
      ..moveTo(centerX + 18, centerY - 16)
      ..lineTo(centerX + 16, centerY - 24)
      ..lineTo(centerX + 20, centerY - 18);
    canvas.drawPath(hornPath1, darkPaint);
    
    final hornPath2 = Path()
      ..moveTo(centerX + 22, centerY - 16)
      ..lineTo(centerX + 22, centerY - 26)
      ..lineTo(centerX + 26, centerY - 18);
    canvas.drawPath(hornPath2, darkPaint);
    
    // Draw eye (glowing)
    final eyeGlowPaint = Paint()
      ..color = eyeColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + 24, centerY - 13),
        width: 5,
        height: 4,
      ),
      eyeGlowPaint,
    );
    
    // Eye base
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + 24, centerY - 13),
        width: 5,
        height: 4,
      ),
      Paint()..color = const Color(0xFF1A0000),
    );
    
    // Eye iris
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + 24, centerY - 13),
        width: 3,
        height: 2.5,
      ),
      Paint()..color = eyeColor,
    );
    
    // Eye highlight
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + 25, centerY - 13.5),
        width: 1.5,
        height: 1,
      ),
      Paint()..color = eyeGlowColor,
    );
    
    // Draw spikes on back
    for (int i = 0; i < 3; i++) {
      final spikeX = centerX - 5 + i * 8;
      final spikePath = Path()
        ..moveTo(spikeX - 3, centerY - 8)
        ..lineTo(spikeX, centerY - 16 - i * 2)
        ..lineTo(spikeX + 3, centerY - 8)
        ..close();
      canvas.drawPath(spikePath, darkPaint);
    }
    
    canvas.restore();
  }
}
