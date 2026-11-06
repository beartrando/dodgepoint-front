import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class VoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  WebSocketChannel? _channel;
  Completer<String?>? _completer;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  String get _mimeType => kIsWeb ? 'audio/webm' : 'audio/wav';

  RecordConfig get _config => kIsWeb
      ? const RecordConfig(encoder: AudioEncoder.opus)
      : const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        );

  Future<void> start({
    required String accessToken,
    required String profileId,
    required String host,
    required int port,
  }) async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      throw Exception('Microphone permission denied');
    }

    final uri = Uri.parse(
      'ws://$host:$port/speech-to-text?token=$accessToken&profileId=$profileId&debug=1',
    );

    _channel = WebSocketChannel.connect(uri);
    _completer = Completer<String?>();

    _channel!.stream.listen(
      (message) {
        if (_completer == null || _completer!.isCompleted) {
          return;
        }
        try {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          final remyResult = decoded['remyResult'] as Map<String, dynamic>?;
          if (remyResult != null) {
            _completer!.complete(remyResult['text'] as String?);
            return;
          }
          final error = decoded['error'] as Map<String, dynamic>?;
          if (error != null) {
            _completer!.completeError(Exception(error['details']));
            return;
          }
          final transcription = decoded['transcription'] as Map<String, dynamic>?;
          if (transcription != null) {
            // Intermediate transcription; final result arrives as remyResult.
          }
        } catch (e) {
          if (_completer != null && !_completer!.isCompleted) {
            _completer!.completeError(e);
          }
        }
      },
      onError: (error) {
        if (_completer != null && !_completer!.isCompleted) {
          _completer!.completeError(error);
        }
      },
    );

    _channel!.sink.add(
      jsonEncode({
        'audioStart': {
          'profileId': '',
          'mimeType': _mimeType,
          'languageCode': 'ru',
        },
      }),
    );

    await Future.delayed(const Duration(milliseconds: 300));

    await _recorder.start(_config, path: 'recording.wav');
    _isRecording = true;
  }

  Future<String?> stop() async {
    if (!_isRecording) {
      return null;
    }

    final path = await _recorder.stop();
    _isRecording = false;

    Uint8List bytes = Uint8List(0);
    if (path != null && path.isNotEmpty) {
      if (kIsWeb) {
        final response = await http.get(Uri.parse(path));
        bytes = response.bodyBytes;
      } else {
        bytes = await File(path).readAsBytes();
      }
    }

    if (bytes.isNotEmpty) {
      _channel?.sink.add(
        jsonEncode({
          'audioChunk': {'data': base64Encode(bytes)},
        }),
      );
    }

    _channel?.sink.add(jsonEncode({'audioStop': {}}));

    final result = await _completer?.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => null,
    );

    await _channel?.sink.close();
    _channel = null;
    _completer = null;

    return result;
  }

  Future<void> dispose() async {
    if (_isRecording) {
      await stop();
    }
    await _recorder.dispose();
  }
}
