import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/food_log/providers/food_log_provider.dart';
import 'package:front/features/food_log/repositories/food_log_repository_provider.dart';
import 'package:front/features/products/infrastructure/api/product_client_provider.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(_productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Продукты')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Поиск',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                final filtered = products
                    .where((p) => (p['name'] as String).toLowerCase().contains(_query))
                    .toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('Нет продуктов'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final p = filtered[index];
                    return ListTile(
                      title: Text(p['name'] as String),
                      subtitle: Text(
                        '${(p['calories'] as num).toStringAsFixed(0)} ккал | '
                        'Б ${(p['protein'] as num).toStringAsFixed(1)} '
                        'Ж ${(p['fat'] as num).toStringAsFixed(1)} '
                        'У ${(p['carbs'] as num).toStringAsFixed(1)}',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductCardScreen(product: p),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Ошибка: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

final _productsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final client = ref.watch(productClientProvider);
  return client.getProducts(profile.id.value);
});

class ProductCardScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> product;

  const ProductCardScreen({super.key, required this.product});

  @override
  ConsumerState<ProductCardScreen> createState() => _ProductCardScreenState();
}

class _ProductCardScreenState extends ConsumerState<ProductCardScreen> {
  double _weight = 100;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final calories = (p['calories'] as num).toDouble();
    final protein = (p['protein'] as num).toDouble();
    final fat = (p['fat'] as num).toDouble();
    final carbs = (p['carbs'] as num).toDouble();
    final factor = _weight / 100.0;

    return Scaffold(
      appBar: AppBar(title: Text(p['name'] as String)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ккал на 100г: ${calories.toStringAsFixed(0)}'),
            const SizedBox(height: 8),
            Text('Б: ${protein.toStringAsFixed(1)}  Ж: ${fat.toStringAsFixed(1)}  У: ${carbs.toStringAsFixed(1)}'),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _weight = (_weight - 10).clamp(1, 10000)),
                  icon: const Icon(Icons.remove),
                ),
                Text('${_weight.toStringAsFixed(0)} г', style: const TextStyle(fontSize: 18)),
                IconButton(
                  onPressed: () => setState(() => _weight = (_weight + 10).clamp(1, 10000)),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Итого: ${(calories * factor).toStringAsFixed(0)} ккал'),
            Text('Б: ${(protein * factor).toStringAsFixed(1)}  Ж: ${(fat * factor).toStringAsFixed(1)}  У: ${(carbs * factor).toStringAsFixed(1)}'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final profile = await ref.read(myProfileProvider.future);
                  // Need food log repository; reuse via provider
                  await ref.read(foodLogRepositoryProvider).create(
                        profileId: profile.id.value,
                        productName: p['name'] as String,
                        weight: _weight,
                        calories: calories * factor,
                        protein: protein * factor,
                        fat: fat * factor,
                        carbs: carbs * factor,
                      );
                  ref.invalidate(foodLogProvider);
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Добавить в дневник'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
