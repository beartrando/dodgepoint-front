import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';

import 'remy_client.dart';

final remyClientProvider = Provider<RemyClient>((ref) {
  return RemyClient(ref.watch(authorizedHttpClientProvider));
});
