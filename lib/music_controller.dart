import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class MusicController {
  static final MusicController _instance = MusicController._internal();
  factory MusicController() => _instance;
  MusicController._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _isInitialized = false;

  bool get isPlaying => _isPlaying;

  Future<void> _initializePlayer() async {
    if (!_isInitialized) {
      try {
        debugPrint('Initializing audio player...');
        // Set web-specific options
        if (kIsWeb) {
          await _player.setReleaseMode(ReleaseMode.loop);
          await _player.setVolume(1.0);
          // Pre-load the audio for web
          await _player.setSource(AssetSource('audio/relaxing.mp3'));
        }
        _isInitialized = true;
        debugPrint('Audio player initialized successfully');
      } catch (e) {
        debugPrint('Error initializing audio player: $e');
      }
    }
  }

  Future<void> play() async {
    try {
      debugPrint('Attempting to play music...');
      await _initializePlayer();
      
      if (kIsWeb) {
        // For web, we need to resume instead of play
        await _player.resume();
      } else {
        await _player.play(AssetSource('audio/relaxing.mp3'));
      }
      
      _isPlaying = true;
      debugPrint('Music started playing successfully');
    } catch (e) {
      debugPrint('Error playing music: $e');
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    try {
      debugPrint('Stopping music...');
      if (kIsWeb) {
        await _player.pause();
      } else {
        await _player.stop();
      }
      _isPlaying = false;
      debugPrint('Music stopped successfully');
    } catch (e) {
      debugPrint('Error stopping music: $e');
    }
  }

  Future<void> toggle() async {
    debugPrint('Toggling music. Current state: ${_isPlaying ? 'playing' : 'stopped'}');
    if (_isPlaying) {
      await stop();
    } else {
      await play();
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
      _isInitialized = false;
    } catch (e) {
      debugPrint('Error disposing audio player: $e');
    }
  }
}
