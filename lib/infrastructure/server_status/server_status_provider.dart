import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/providers/http_config_provider.dart';
import 'package:front/infrastructure/server_status/server_status.dart';

final serverStatusProvider = StateNotifierProvider<ServerStatus, ServerState>((ref) => ServerStatus(
  probe: () async {
    // Свой клиент: неудача проверки новую проверку не запускает.
    final response = await HttpClient(ref.read(httpConfigProvider), timeout: const Duration(seconds: 5)).get('/gateway/livez');
    return response.statusCode < 500;
  },
  hasNetwork: () async {
    try {
      final networks = await Connectivity().checkConnectivity();
      return networks.any((n) => n != ConnectivityResult.none);
    } catch (_) {
      return true; // Не узнать — считаем, что дело в сервере.
    }
  },
));
