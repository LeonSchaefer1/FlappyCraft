import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../game/flappycraft_game.dart';

/// Game over screen overlay
class GameOverScreen extends StatelessWidget {
  final FlappyCraftGame game;
  
  const GameOverScreen({super.key, required this.game});
  
  @override
  Widget build(BuildContext context) {
    final score = game.scoreManager.score;
    final highscore = game.scoreManager.highscore;
    final isNewHighscore = game.scoreManager.isNewHighscore;
    
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Game Over Title
              _buildGameOverTitle(isNewHighscore),
              
              const SizedBox(height: 40),
              
              // Score Display
              _buildScoreCard(score, highscore, isNewHighscore),
              
              const SizedBox(height: 50),
              
              // Restart Button
              GestureDetector(
                onTap: () {
                  game.restartGame();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF8B0000),
                        Color(0xFFCC0000),
                        Color(0xFF8B0000),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFFFD700),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4400).withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Text(
                    'TAP TO RESTART',
                    style: GoogleFonts.medievalSharp(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFFD700),
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Tip
              Text(
                'Tap anywhere or the button to play again',
                style: GoogleFonts.medievalSharp(
                  fontSize: 12,
                  color: const Color(0xFF666666),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildGameOverTitle(bool isNewHighscore) {
    return Column(
      children: [
        if (isNewHighscore) ...[
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Color(0xFFFFD700),
                Color(0xFFFFFF00),
                Color(0xFFFFD700),
              ],
            ).createShader(bounds),
            child: Text(
              '★ NEW HIGHSCORE! ★',
              style: GoogleFonts.medievalSharp(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFFCC0000),
              Color(0xFFFF4400),
              Color(0xFFCC0000),
            ],
          ).createShader(bounds),
          child: Text(
            'GAME OVER',
            style: GoogleFonts.medievalSharp(
              fontSize: 52,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
              shadows: [
                const Shadow(
                  color: Color(0xFF000000),
                  offset: Offset(4, 4),
                  blurRadius: 8,
                ),
                const Shadow(
                  color: Color(0xFFFF0000),
                  blurRadius: 30,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildScoreCard(int score, int highscore, bool isNewHighscore) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF1A0A0A),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF4A2020),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF4400).withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Current Score
          Text(
            'SCORE',
            style: GoogleFonts.medievalSharp(
              fontSize: 18,
              color: const Color(0xFF8B4513),
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '$score',
            style: GoogleFonts.medievalSharp(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: isNewHighscore 
                ? const Color(0xFFFFD700)
                : const Color(0xFFFFFFFF),
              shadows: [
                Shadow(
                  color: isNewHighscore 
                    ? const Color(0xFFFFD700)
                    : const Color(0xFFFF6600),
                  blurRadius: 15,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Divider
          Container(
            width: 150,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFFF6600).withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Best Score
          Text(
            'BEST',
            style: GoogleFonts.medievalSharp(
              fontSize: 14,
              color: const Color(0xFF666666),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                color: Color(0xFFFFD700),
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                '$highscore',
                style: GoogleFonts.medievalSharp(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFFD700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
