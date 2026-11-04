import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/food_log/providers/food_log_provider.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/remy/infrastructure/api/remy_client_provider.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/voice/voice_service.dart';
import 'package:front/infrastructure/websocket/config/streaming_config.dart';

class FoodLogScreen extends ConsumerStatefulWidget {
  const FoodLogScreen({super.key});

  @override
  ConsumerState<FoodLogScreen> createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends ConsumerState<FoodLogScreen> {
  final VoiceService _voiceService = VoiceService();
  bool _isRecording = false;
  String? _voiceResult;

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final text = await _voiceService.stop();
      setState(() => _isRecording = false);

      if (text == null || text.trim().isEmpty) {
        return;
      }

      setState(() => _voiceResult = text);

      final remyClient = ref.read(remyClientProvider);
      try {
        final response = await remyClient.process(text);
        if (mounted) {
          setState(() => _voiceResult = response);
        }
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

  @override
  Widget build(BuildContext context) {
    final foodLogsAsync = ref.watch(foodLogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Food log today')),
      body: foodLogsAsync.when(
        data: (logs) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Product')),
              DataColumn(label: Text('Weight')),
              DataColumn(label: Text('Kcal')),
              DataColumn(label: Text('P')),
              DataColumn(label: Text('F')),
              DataColumn(label: Text('C')),
              DataColumn(label: Text('Planned')),
            ],
            rows: logs
                .map(
                  (log) => DataRow(
                    cells: [
                      DataCell(Text(log.productName)),
                      DataCell(Text(log.weight.toStringAsFixed(0))),
                      DataCell(Text(log.calories.toStringAsFixed(0))),
                      DataCell(Text(log.protein.toStringAsFixed(1))),
                      DataCell(Text(log.fat.toStringAsFixed(1))),
                      DataCell(Text(log.carbs.toStringAsFixed(1))),
                      DataCell(Text(log.planned ? 'Yes' : 'No')),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleRecording,
        backgroundColor: _isRecording ? Colors.red : null,
        child: Icon(_isRecording ? Icons.stop : Icons.mic),
      ),
      bottomNavigationBar: _voiceResult == null
          ? null
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Remy: $_voiceResult'),
            ),
    );
  }
}
