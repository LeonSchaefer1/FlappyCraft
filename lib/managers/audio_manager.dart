import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

/// Manages all audio for the game
class GameAudioManager {
  bool _initialized = false;
  
  /// Initialize and preload all sound effects
  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      // Preload all sounds for quick playback
      // Use individual loads with timeout to prevent blocking
      await Future.wait([
        _loadSoundSafely('flap.mp3'),
        _loadSoundSafely('point.mp3'),
        _loadSoundSafely('gameover.mp3'),
      ]).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('Audio loading timeout - continuing without preload');
          return [];
        },
      );
      
      _initialized = true;
      debugPrint('Audio initialized successfully');
    } catch (e) {
      debugPrint('Error initializing audio: $e');
      _initialized = true; // Still mark as initialized to allow game to play
    }
  }
  
  Future<void> _loadSoundSafely(String filename) async {
    try {
      await FlameAudio.audioCache.load(filename);
    } catch (e) {
      debugPrint('Failed to load $filename: $e');
    }
  }
  
  /// Play the wing flap sound
  void playFlap() {
    if (!_initialized) return;
    
    try {
      FlameAudio.play('flap.mp3', volume: 0.5);
    } catch (e) {
      debugPrint('Error playing flap sound: $e');
    }
  }
  
  /// Play the point scoring sound
  void playPoint() {
    if (!_initialized) return;
    
    try {
      FlameAudio.play('point.mp3', volume: 0.6);
    } catch (e) {
      debugPrint('Error playing point sound: $e');
    }
  }
  
  /// Play the game over sound
  void playGameOver() {
    if (!_initialized) return;
    
    try {
      FlameAudio.play('gameover.mp3', volume: 0.7);
    } catch (e) {
      debugPrint('Error playing game over sound: $e');
    }
  }
  
  /// Dispose of audio resources
  void dispose() {
    FlameAudio.audioCache.clearAll();
    _initialized = false;
  }
}
