import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/food_log/entities/food_log.dart';
import 'package:front/features/food_log/repositories/food_log_repository_provider.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';

final foodLogProvider = FutureProvider<List<FoodLog>>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final repository = ref.watch(foodLogRepositoryProvider);

  return repository.getToday(profile.id.value);
});
