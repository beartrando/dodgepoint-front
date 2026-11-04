import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:record/record.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class VoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  WebSocketChannel? _channel;
  StreamSubscription<Uint8List>? _subscription;
  Completer<String?>? _completer;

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

    _channel!.stream.listen(
      (message) {
        try {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          final transcription = decoded['transcription'] as Map<String, dynamic>?;
          if (transcription != null) {
            _completer?.complete(transcription['text'] as String?);
          }
          final error = decoded['error'] as Map<String, dynamic>?;
          if (error != null) {
            _completer?.completeError(Exception(error['details']));
          }
        } catch (e) {
          _completer?.completeError(e);
        }
      },
      onError: (error) {
        _completer?.completeError(error);
      },
    );

    _completer = Completer<String?>();

    _channel!.sink.add(
      jsonEncode({
        'audioStart': {
          'profileId': '',
          'mimeType': 'audio/wav',
          'languageCode': 'ru',
        },
      }),
    );

    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );

    _subscription = stream.listen((chunk) {
      _channel?.sink.add(
        jsonEncode({
          'audioChunk': {'data': base64Encode(chunk)},
        }),
      );
    });
  }

  Future<String?> stop() async {
    await _subscription?.cancel();
    _subscription = null;

    await _recorder.stop();

    _channel?.sink.add(jsonEncode({'audioStop': {}}));

    final result = await _completer?.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => null,
    );

    await _channel?.sink.close();
    _channel = null;
    _completer = null;

    return result;
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
  }
}
