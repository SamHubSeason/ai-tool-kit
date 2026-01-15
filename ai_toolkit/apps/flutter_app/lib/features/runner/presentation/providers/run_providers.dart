// Run providers.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/http/api_client.dart';
import '../../../tools/presentation/providers/tool_providers.dart';
import '../../data/models/run_response.dart';
import '../../data/repositories/run_repository.dart';

// Repository provider
final runRepositoryProvider = Provider<RunRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RunRepository(apiClient);
});

// Run tool provider (async notifier)
class RunToolNotifier extends StateNotifier<AsyncValue<RunResponse>> {
  final RunRepository _repository;

  RunToolNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> runTool(String toolId, Map<String, dynamic> input) async {
    state = const AsyncValue.loading();
    try {
      final response = await _repository.runTool(toolId, input);
      state = AsyncValue.data(response);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.loading();
  }
}

final runToolProvider =
    StateNotifierProvider<RunToolNotifier, AsyncValue<RunResponse>>((ref) {
  final repository = ref.watch(runRepositoryProvider);
  return RunToolNotifier(repository);
});

