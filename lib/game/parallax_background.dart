import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'flappycraft_game.dart';

/// Hell-themed parallax background with painted layers
class HellParallaxBackground extends Component with HasGameReference<FlappyCraftGame> {
  // Fallback gradient background
  late final Paint _gradientPaint;
  
  // Scroll positions for parallax effect
  double _scrollX1 = 0; // Slowest (back)
  double _scrollX2 = 0; // Medium
  double _scrollX3 = 0; // Fastest (front)
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Create gradient for base background
    _gradientPaint = Paint();
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.state == GameState.playing) {
      // Update scroll positions with different speeds for parallax effect
      _scrollX1 += 20 * dt;  // Slowest - distant volcanoes
      _scrollX2 += 40 * dt;  // Medium - mid-ground rocks
      _scrollX3 += 60 * dt;  // Fastest - foreground lava
      
      // Reset scroll when it exceeds screen width
      final screenWidth = game.size.x;
      if (_scrollX1 >= screenWidth) _scrollX1 -= screenWidth;
      if (_scrollX2 >= screenWidth) _scrollX2 -= screenWidth;
      if (_scrollX3 >= screenWidth) _scrollX3 -= screenWidth;
    }
  }
  
  @override
  void render(Canvas canvas) {
    final screenWidth = game.size.x;
    final screenHeight = game.size.y;
    
    // Draw base gradient background
    final rect = Rect.fromLTWH(0, 0, screenWidth, screenHeight);
    
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFF0A0505), // Dark top
        Color(0xFF1A0A0A), // Dark red
        Color(0xFF2D1515), // Medium red
        Color(0xFF4A2020), // Lighter red bottom
      ],
      stops: const [0.0, 0.4, 0.7, 1.0],
    );
    
    _gradientPaint.shader = gradient.createShader(rect);
    canvas.drawRect(rect, _gradientPaint);
    
    // Draw parallax layers
    _drawLayer1(canvas, screenWidth, screenHeight); // Distant volcanoes
    _drawLayer2(canvas, screenWidth, screenHeight); // Mid-ground rocks
    _drawLayer3(canvas, screenWidth, screenHeight); // Foreground lava
  }
  
  /// Layer 1: Distant volcanoes (slowest parallax)
  void _drawLayer1(Canvas canvas, double screenWidth, double screenHeight) {
    final volcanoPaint = Paint()..color = const Color(0xFF1A0A0A);
    final glowPaint = Paint()
      ..color = const Color(0xFFFF4400).withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    
    // Draw volcanoes twice for seamless scrolling
    for (int i = 0; i < 2; i++) {
      final offsetX = -_scrollX1 + (i * screenWidth);
      
      // Volcano 1
      _drawVolcano(canvas, offsetX + screenWidth * 0.15, screenHeight * 0.6, 
                   screenWidth * 0.15, screenHeight, volcanoPaint, glowPaint, 30);
      
      // Volcano 2
      _drawVolcano(canvas, offsetX + screenWidth * 0.55, screenHeight * 0.5, 
                   screenWidth * 0.15, screenHeight, volcanoPaint, glowPaint, 40);
      
      // Volcano 3
      _drawVolcano(canvas, offsetX + screenWidth * 0.9, screenHeight * 0.55, 
                   screenWidth * 0.12, screenHeight, volcanoPaint, glowPaint, 35);
    }
  }
  
  void _drawVolcano(Canvas canvas, double peakX, double peakY, 
                    double halfWidth, double screenHeight, 
                    Paint volcanoPaint, Paint glowPaint, double glowRadius) {
    final volcanoPath = Path()
      ..moveTo(peakX - halfWidth, screenHeight)
      ..lineTo(peakX, peakY)
      ..lineTo(peakX + halfWidth, screenHeight)
      ..close();
    canvas.drawPath(volcanoPath, volcanoPaint);
    
    // Glow at top
    canvas.drawCircle(Offset(peakX, peakY), glowRadius, glowPaint);
  }
  
  /// Layer 2: Mid-ground rock formations (medium parallax)
  void _drawLayer2(Canvas canvas, double screenWidth, double screenHeight) {
    final rockPaint = Paint()..color = const Color(0xFF2D1A1A);
    final crackPaint = Paint()
      ..color = const Color(0xFFFF4400).withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    for (int i = 0; i < 2; i++) {
      final offsetX = -_scrollX2 + (i * screenWidth);
      
      // Rock formation 1
      final rock1 = Path()
        ..moveTo(offsetX + screenWidth * 0.1, screenHeight)
        ..lineTo(offsetX + screenWidth * 0.15, screenHeight * 0.75)
        ..lineTo(offsetX + screenWidth * 0.2, screenHeight * 0.8)
        ..lineTo(offsetX + screenWidth * 0.25, screenHeight * 0.7)
        ..lineTo(offsetX + screenWidth * 0.3, screenHeight)
        ..close();
      canvas.drawPath(rock1, rockPaint);
      
      // Glowing crack
      canvas.drawLine(
        Offset(offsetX + screenWidth * 0.18, screenHeight * 0.78),
        Offset(offsetX + screenWidth * 0.2, screenHeight * 0.9),
        crackPaint,
      );
      
      // Rock formation 2
      final rock2 = Path()
        ..moveTo(offsetX + screenWidth * 0.5, screenHeight)
        ..lineTo(offsetX + screenWidth * 0.55, screenHeight * 0.65)
        ..lineTo(offsetX + screenWidth * 0.6, screenHeight * 0.7)
        ..lineTo(offsetX + screenWidth * 0.65, screenHeight)
        ..close();
      canvas.drawPath(rock2, rockPaint);
      
      // Rock formation 3
      final rock3 = Path()
        ..moveTo(offsetX + screenWidth * 0.8, screenHeight)
        ..lineTo(offsetX + screenWidth * 0.85, screenHeight * 0.72)
        ..lineTo(offsetX + screenWidth * 0.9, screenHeight * 0.78)
        ..lineTo(offsetX + screenWidth * 0.95, screenHeight)
        ..close();
      canvas.drawPath(rock3, rockPaint);
    }
  }
  
  /// Layer 3: Foreground lava rivers (fastest parallax)
  void _drawLayer3(Canvas canvas, double screenWidth, double screenHeight) {
    final lavaPaint = Paint()
      ..color = const Color(0xFFFF6600)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final lavaCenterPaint = Paint()
      ..color = const Color(0xFFFFCC00).withValues(alpha: 0.6)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final glowPaint = Paint()
      ..color = const Color(0xFFFF4400).withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    
    for (int i = 0; i < 2; i++) {
      final offsetX = -_scrollX3 + (i * screenWidth);
      
      // Lava river
      final lavaPath = Path()
        ..moveTo(offsetX, screenHeight * 0.95)
        ..quadraticBezierTo(
          offsetX + screenWidth * 0.25, screenHeight * 0.88,
          offsetX + screenWidth * 0.5, screenHeight * 0.95,
        )
        ..quadraticBezierTo(
          offsetX + screenWidth * 0.75, screenHeight * 1.02,
          offsetX + screenWidth, screenHeight * 0.92,
        );
      
      // Glow under lava
      canvas.drawPath(lavaPath, glowPaint);
      
      // Main lava
      canvas.drawPath(lavaPath, lavaPaint);
      
      // Bright center
      canvas.drawPath(lavaPath, lavaCenterPaint);
      
      // Embers
      _drawEmbers(canvas, offsetX, screenWidth, screenHeight);
    }
  }
  
  void _drawEmbers(Canvas canvas, double offsetX, double screenWidth, double screenHeight) {
    final emberPaint = Paint()
      ..color = const Color(0xFFFF8800).withValues(alpha: 0.7);
    
    // A few floating embers
    canvas.drawCircle(Offset(offsetX + screenWidth * 0.15, screenHeight * 0.7), 3, emberPaint);
    canvas.drawCircle(Offset(offsetX + screenWidth * 0.35, screenHeight * 0.6), 2.5, emberPaint);
    canvas.drawCircle(Offset(offsetX + screenWidth * 0.6, screenHeight * 0.65), 3.5, emberPaint);
    canvas.drawCircle(Offset(offsetX + screenWidth * 0.8, screenHeight * 0.55), 2.8, emberPaint);
  }
}
