import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';

import 'product_client.dart';

final productClientProvider = Provider<ProductClient>((ref) {
  return ProductClient(ref.watch(authorizedHttpClientProvider));
});
