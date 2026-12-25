import 'dart:async';

import 'package:front/infrastructure/auth/value_objects/access_token.dart';
import 'package:front/infrastructure/websocket/config/websocket_config.dart';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

final logger = Logger();

abstract class WebsocketConnection<T> {
  final WebsocketConfig config;
  /// Свежий токен — в [reconnect].
  AccessToken accessToken;

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _heartbeat;

  void Function()? onConnectionLost;

  bool _closing = false;
  bool _connected = false;
  Future<void>? _closeFuture;

  String get pathname => '';

  final int heartbeatTimer = 10;

  /// Сколько сервер может молчать, прежде чем соединение считается потерянным (TASK-196); null — сколько угодно.
  Duration? get silenceLimit => null;

  /// Сколько ждать открытия соединения.
  static const Duration openTimeout = Duration(seconds: 10);

  DateTime _heardAt = DateTime.now();
  DateTime _beatAt = DateTime.now();
  final StreamController<T> _controller = StreamController<T>.broadcast();

  WebSocketChannel get channel {
    final value = _channel;
    if (value == null) {
      throw StateError('WebSocket channel has not been initialized');
    }
    return value;
  }

  bool get isConnected => _connected;

  void messageHandler(List<int> message) {
    logger.d('WebSocket message received: ${message.runtimeType}');

    try {
      // Restore protocol-specific parsing here if required.
      // final resp = T.fromBuffer(message);
      // safeAdd(resp.data);
    } catch (error, stackTrace) {
      logger.e(
        'Failed to parse WebSocket message',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void safeAdd(T data) {
    if (!_controller.isClosed) {
      _controller.add(data);
    }
  }

  Uri getWsUri() {
    final base = Uri.parse(config.origin);

    if (base.host.isEmpty ||
        (base.scheme != 'ws' &&
            base.scheme != 'wss' &&
            base.scheme != 'http' &&
            base.scheme != 'https')) {
      throw FormatException(
        'Invalid WebSocket origin: scheme=${base.scheme}, '
        'host=${base.host}',
      );
    }

    final scheme = switch (base.scheme) {
      'http' => 'ws',
      'https' => 'wss',
      _ => base.scheme,
    };

    final path = [
      base.path.replaceFirst(RegExp(r'/$'), ''),
      pathname.replaceFirst(RegExp(r'^/'), ''),
    ].where((part) => part.isNotEmpty).join('/');

    final uri = base.replace(
      scheme: scheme,
      path: '/$path',
      queryParameters: {...base.queryParameters, 'token': accessToken.value},
    );

    if (uri.host.isEmpty || uri.hasPort && uri.port == 0) {
      throw FormatException(
        'Invalid WebSocket URI: scheme=${uri.scheme}, '
        'host=${uri.host}, port=${uri.port}',
      );
    }

    // Never log the full URI: it contains the access token.
    logger.i(
      'Connecting WebSocket: scheme=${uri.scheme}, '
      'host=${uri.host}, port=${uri.hasPort ? uri.port : 'default'}, '
      'path=${uri.path}',
    );

    return uri;
  }

  Future<void> connect() async {
    if (_closing) {
      throw StateError('Cannot connect a closing WebSocket');
    }

    if (_channel != null) {
      throw StateError('WebSocket connection already initialized');
    }

    final uri = getWsUri();

    try {
      final newChannel = WebSocketChannel.connect(uri);
      _channel = newChannel;

      // A channel being created does not mean the handshake succeeded.
      await newChannel.ready.timeout(openTimeout);

      if (_closing) {
        await newChannel.sink.close(status.normalClosure);
        return;
      }

      _connected = true;
      _heardAt = _beatAt = DateTime.now();
      logger.i('WebSocket handshake completed');

      _subscription = newChannel.stream.listen(
        (message) {
          _heardAt = DateTime.now();
          if (message is List<int>) {
            messageHandler(message);
          } else {
            logger.e(
              'Unexpected WebSocket message type: '
              '${message.runtimeType}',
            );
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          _connected = false;
          logger.e(
            'WebSocket stream error',
            error: error,
            stackTrace: stackTrace,
          );
        },
        onDone: () {
          _connected = false;
          logger.w(
            'WebSocket closed; code=${newChannel.closeCode}, '
            'reason=${newChannel.closeReason}',
          );

          if (!_closing) {
            connectionLost();
            onConnectionLost?.call();
          }
        },
        cancelOnError: false,
      );

      _heartbeat = Timer.periodic(
        Duration(seconds: heartbeatTimer),
        (_) => _beat(),
      );
    } catch (error, stackTrace) {
      _connected = false;
      logger.e(
        'WebSocket connection failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  void _beat() {
    final now = DateTime.now();
    // Таймер стоял (приложение было свёрнуто): молчание считается заново, ответы ещё в пути.
    if (now.difference(_beatAt) > Duration(seconds: heartbeatTimer * 3)) _heardAt = now;
    _beatAt = now;

    final limit = silenceLimit;
    if (limit != null && _connected && now.difference(_heardAt) >= limit) {
      logger.w('WebSocket silent for $limit: connection is considered lost');
      unawaited(_drop());
      connectionLost();
      onConnectionLost?.call();
      return;
    }

    ping();
  }

  /// Закрыть текущее соединение, не закрывая [messages].
  Future<void> _drop() async {
    _connected = false;
    _heartbeat?.cancel();
    _heartbeat = null;

    final subscription = _subscription;
    final old = _channel;
    _subscription = null;
    _channel = null;

    await subscription?.cancel();
    // Ответа мёртвого соединения не ждём.
    if (old != null) unawaited(old.sink.close(status.normalClosure).catchError((Object _) {}));
  }

  /// Открыть соединение заново (TASK-196); [messages] те же. Не вышло — исключение, можно повторить.
  Future<void> reconnect() async {
    if (_closing) throw StateError('Cannot reconnect a closing WebSocket');

    await _drop();
    try {
      await connect();
    } catch (_) {
      await _drop();
      rethrow;
    }
  }

  /// Завершается, когда рукопожатие WebSocket прошло (или с ошибкой подключения).
  late final Future<void> ready;

  WebsocketConnection(this.config, this.accessToken) {
    ready = connect();
    // Ошибка подключения обрабатывается тем, кто ждёт [ready]; здесь — только
    // чтобы она не считалась необработанной.
    ready.catchError((Object _) {});
  }

  Stream<T> get messages => _controller.stream;

  /// Отправить бинарное сообщение. Возвращает false, если соединения нет.
  bool sendBytes(List<int> bytes) {
    if (!_connected || _closing) {
      return false;
    }

    _channel!.sink.add(bytes);
    return true;
  }

  void ping() {
    // Keep the existing protocol-specific ping implementation here.
  }

  /// Соединение оборвалось не по нашей инициативе (до [onConnectionLost]).
  void connectionLost() {}

  Future<void> close() {
    return _closeFuture ??= _close();
  }

  Future<void> _close() async {
    _closing = true;
    _connected = false;

    _heartbeat?.cancel();
    _heartbeat = null;

    await _subscription?.cancel();
    _subscription = null;

    final currentChannel = _channel;
    _channel = null;

    if (currentChannel != null) {
      await currentChannel.sink.close(status.normalClosure);
    }

    if (!_controller.isClosed) {
      await _controller.close();
    }

    logger.i('WebSocket connection closed');
  }
}
