import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/nutrition/infrastructure/api/nutrition_client_provider.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';

final nutritionProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final client = ref.watch(nutritionClientProvider);
  return client.get(profile.id.value);
});
