import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../game/flappycraft_game.dart';

/// In-game score display overlay
class ScoreDisplay extends StatelessWidget {
  final FlappyCraftGame game;
  
  const ScoreDisplay({super.key, required this.game});
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.topLeft,
          child: _ScoreWidget(game: game),
        ),
      ),
    );
  }
}

class _ScoreWidget extends StatefulWidget {
  final FlappyCraftGame game;
  
  const _ScoreWidget({required this.game});
  
  @override
  State<_ScoreWidget> createState() => _ScoreWidgetState();
}

class _ScoreWidgetState extends State<_ScoreWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  int _displayedScore = 0;
  
  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
    
    // Listen for score updates
    widget.game.onScoreUpdate = _onScoreUpdate;
  }
  
  void _onScoreUpdate() {
    if (mounted) {
      setState(() {
        _displayedScore = widget.game.scoreManager.score;
      });
      
      // Trigger pulse animation
      _pulseController.forward().then((_) {
        _pulseController.reverse();
      });
    }
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFFF6600).withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Text(
              '$_displayedScore',
              style: GoogleFonts.medievalSharp(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFFD700),
                shadows: [
                  const Shadow(
                    color: Color(0xFF000000),
                    offset: Offset(3, 3),
                    blurRadius: 6,
                  ),
                  const Shadow(
                    color: Color(0xFFFF6600),
                    blurRadius: 15,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
