import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../game/flappycraft_game.dart';

/// Start screen overlay with animated dragon
class StartScreen extends StatefulWidget {
  final FlappyCraftGame game;
  
  const StartScreen({super.key, required this.game});
  
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with TickerProviderStateMixin {
  late AnimationController _dragonController;
  late AnimationController _textController;
  late Animation<double> _dragonBob;
  late Animation<double> _textOpacity;
  
  @override
  void initState() {
    super.initState();
    
    // Dragon bobbing animation
    _dragonController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _dragonBob = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _dragonController, curve: Curves.easeInOut),
    );
    
    // Text pulsing animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _textOpacity = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _dragonController.dispose();
    _textController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0505),
              Color(0xFF1A0A0A),
              Color(0xFF2D1515),
            ],
          ),
        ),
        child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 1),
            
            // Title
            _buildTitle(),
            
            const SizedBox(height: 20),
            
            // Subtitle
            Text(
              'A Dark Fantasy Adventure',
              style: GoogleFonts.medievalSharp(
                fontSize: 16,
                color: const Color(0xFF8B4513),
                letterSpacing: 2,
              ),
            ),
            
            const Spacer(flex: 1),
            
            // Animated Dragon
            AnimatedBuilder(
              animation: _dragonBob,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _dragonBob.value),
                  child: _buildDragonPreview(),
                );
              },
            ),
            
            const Spacer(flex: 1),
            
            // Tap to Start
            AnimatedBuilder(
              animation: _textOpacity,
              builder: (context, child) {
                return Opacity(
                  opacity: _textOpacity.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6600).withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      'TAP TO START',
                      style: GoogleFonts.medievalSharp(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFFD700),
                        letterSpacing: 3,
                        shadows: [
                          const Shadow(
                            color: Color(0xFFFF6600),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            
            const Spacer(flex: 2),
            
            // Instructions
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Tap to fly • Avoid the gates • Survive!',
                style: GoogleFonts.medievalSharp(
                  fontSize: 14,
                  color: const Color(0xFF666666),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
  
  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFFFFD700),
          Color(0xFFFF8C00),
          Color(0xFFFF6600),
          Color(0xFFFF8C00),
          Color(0xFFFFD700),
        ],
        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(bounds),
      child: Text(
        'FLAPPYCRAFT',
        style: GoogleFonts.medievalSharp(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 4,
          shadows: [
            const Shadow(
              color: Color(0xFF000000),
              offset: Offset(3, 3),
              blurRadius: 6,
            ),
            const Shadow(
              color: Color(0xFFFF4400),
              blurRadius: 20,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDragonPreview() {
    return CustomPaint(
      size: const Size(120, 120),
      painter: _DragonPainter(),
    );
  }
}

/// Custom painter for the dragon preview
class _DragonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scale = 2.0;
    
    // Colors
    const bodyColor = Color(0xFF8B0000);
    const darkBodyColor = Color(0xFF4A0000);
    const wingColor = Color(0xFF6B0000);
    const eyeColor = Color(0xFFFF6600);
    
    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    
    final darkPaint = Paint()
      ..color = darkBodyColor
      ..style = PaintingStyle.fill;
    
    final wingPaint = Paint()
      ..color = wingColor
      ..style = PaintingStyle.fill;
    
    // Scale canvas
    canvas.save();
    canvas.translate(centerX - 25 * scale, centerY - 15 * scale);
    canvas.scale(scale);
    
    // Wing
    final wingPath = Path()
      ..moveTo(20, 15)
      ..lineTo(5, -5)
      ..lineTo(12, 3)
      ..lineTo(15, -2)
      ..lineTo(20, 5)
      ..lineTo(25, 0)
      ..lineTo(25, 15)
      ..close();
    canvas.drawPath(wingPath, wingPaint);
    
    // Tail
    final tailPath = Path()
      ..moveTo(5, 20)
      ..quadraticBezierTo(-5, 25, -10, 20)
      ..quadraticBezierTo(-5, 17, 5, 18)
      ..close();
    canvas.drawPath(tailPath, bodyPaint);
    
    // Body
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(25, 20), width: 30, height: 20),
      bodyPaint,
    );
    
    // Neck & Head
    final neckPath = Path()
      ..moveTo(37, 15)
      ..quadraticBezierTo(43, 10, 47, 8);
    canvas.drawPath(
      neckPath,
      Paint()
        ..color = bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 6), width: 16, height: 12),
      bodyPaint,
    );
    
    // Snout
    final snoutPath = Path()
      ..moveTo(55, 6)
      ..lineTo(62, 4)
      ..lineTo(62, 8)
      ..lineTo(57, 10)
      ..close();
    canvas.drawPath(snoutPath, bodyPaint);
    
    // Horns
    canvas.drawPath(
      Path()
        ..moveTo(46, 0)
        ..lineTo(44, -8)
        ..lineTo(48, -2),
      darkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 0)
        ..lineTo(50, -10)
        ..lineTo(54, -2),
      darkPaint,
    );
    
    // Eye (glowing)
    final eyeGlowPaint = Paint()
      ..color = eyeColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(const Offset(52, 5), 4, eyeGlowPaint);
    canvas.drawCircle(const Offset(52, 5), 2, Paint()..color = const Color(0xFFFFFF00));
    
    // Spikes
    for (int i = 0; i < 3; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(20 + i * 8 - 3, 10)
          ..lineTo(20 + i * 8, 0 - i * 2)
          ..lineTo(20 + i * 8 + 3, 10),
        darkPaint,
      );
    }
    
    canvas.restore();
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
