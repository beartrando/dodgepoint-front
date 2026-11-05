import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/food_log/providers/food_log_provider.dart';
import 'package:front/features/food_log/repositories/food_log_repository_provider.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/remy/infrastructure/api/remy_client_provider.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/voice/voice_service.dart';
import 'package:front/infrastructure/websocket/config/streaming_config.dart';

class DayScreen extends ConsumerStatefulWidget {
  const DayScreen({super.key});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  final VoiceService _voiceService = VoiceService();
  bool _isRecording = false;
  String? _voiceResult;

  static const double _dailyTarget = 2000;

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final text = await _voiceService.stop();
      setState(() => _isRecording = false);
      if (text == null || text.trim().isEmpty) return;
      setState(() => _voiceResult = text);
      final remyClient = ref.read(remyClientProvider);
      final profile = await ref.read(myProfileProvider.future);
      try {
        final response = await remyClient.process(text, profileId: profile.id.value);
        if (mounted) setState(() => _voiceResult = response);
        ref.invalidate(foodLogProvider);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Remy error: $e')),
          );
        }
      }
    } else {
      final authService = ref.read(authServiceProvider);
      final token = await authService.ensureAccessToken();
      final profile = await ref.read(myProfileProvider.future);
      final streamingConfig = StreamingConfig.fromEnv();
      try {
        await _voiceService.start(
          accessToken: token.value,
          profileId: profile.id.value,
          host: streamingConfig.host,
          port: streamingConfig.port,
        );
        setState(() => _isRecording = true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Recording error: $e')),
          );
        }
      }
    }
  }

  Future<void> _manualAdd() async {
    final controllerName = TextEditingController();
    final controllerWeight = TextEditingController(text: '100');
    final controllerCalories = TextEditingController(text: '0');
    final controllerProtein = TextEditingController(text: '0');
    final controllerFat = TextEditingController(text: '0');
    final controllerCarbs = TextEditingController(text: '0');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить продукт'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: controllerName, decoration: const InputDecoration(labelText: 'Название')),
              TextField(controller: controllerWeight, decoration: const InputDecoration(labelText: 'Вес, г'), keyboardType: TextInputType.number),
              TextField(controller: controllerCalories, decoration: const InputDecoration(labelText: 'Ккал'), keyboardType: TextInputType.number),
              TextField(controller: controllerProtein, decoration: const InputDecoration(labelText: 'Белки'), keyboardType: TextInputType.number),
              TextField(controller: controllerFat, decoration: const InputDecoration(labelText: 'Жиры'), keyboardType: TextInputType.number),
              TextField(controller: controllerCarbs, decoration: const InputDecoration(labelText: 'Углеводы'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Добавить')),
        ],
      ),
    );

    if (result == true) {
      final profile = await ref.read(myProfileProvider.future);
      final repo = ref.read(foodLogRepositoryProvider);
      await repo.create(
        profileId: profile.id.value,
        productName: controllerName.text,
        weight: double.tryParse(controllerWeight.text) ?? 0,
        calories: double.tryParse(controllerCalories.text) ?? 0,
        protein: double.tryParse(controllerProtein.text) ?? 0,
        fat: double.tryParse(controllerFat.text) ?? 0,
        carbs: double.tryParse(controllerCarbs.text) ?? 0,
      );
      ref.invalidate(foodLogProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foodLogsAsync = ref.watch(foodLogProvider);

    final logs = foodLogsAsync.valueOrNull ?? [];
    final consumed = logs.fold<double>(0, (sum, l) => sum + l.calories);
    final protein = logs.fold<double>(0, (sum, l) => sum + l.protein);
    final fat = logs.fold<double>(0, (sum, l) => sum + l.fat);
    final carbs = logs.fold<double>(0, (sum, l) => sum + l.carbs);
    final remaining = _dailyTarget - consumed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lenvora'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Сегодня: ${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: (consumed / _dailyTarget).clamp(0.0, 1.0),
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation(Colors.green),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          consumed.toStringAsFixed(0),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'из ${_dailyTarget.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MacroCard(label: 'Белки', value: protein, color: Colors.green),
                _MacroCard(label: 'Жиры', value: fat, color: Colors.orange),
                _MacroCard(label: 'Углеводы', value: carbs, color: Colors.blue),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Осталось: ${remaining.toStringAsFixed(0)} ккал',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Питание за сегодня',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (logs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Нет записей'),
              )
            else
              ...logs.map(
                (log) => Card(
                  child: ListTile(
                    title: Text(log.productName),
                    subtitle: Text('${log.weight.toStringAsFixed(0)} г'),
                    trailing: Text('${log.calories.toStringAsFixed(0)} ккал'),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleRecording,
                    icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                    label: Text(_isRecording ? 'Стоп' : 'Голосом'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording ? Colors.red : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _manualAdd,
                    icon: const Icon(Icons.edit),
                    label: const Text('Вручную'),
                  ),
                ),
              ],
            ),
            if (_voiceResult != null) ...[
              const SizedBox(height: 12),
              Text('Remy: $_voiceResult'),
            ],
          ],
        ),
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _MacroCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
