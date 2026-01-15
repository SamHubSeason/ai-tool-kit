// History providers.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/http/api_client.dart';
import '../../../../features/tools/presentation/providers/tool_providers.dart';
import '../../data/models/run_record.dart';
import '../../data/repositories/history_repository.dart';

// Repository provider
final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return HistoryRepository(apiClient);
});

// History provider
final runHistoryProvider = FutureProvider<List<RunRecord>>((ref) async {
  final repository = ref.watch(historyRepositoryProvider);
  return await repository.getRuns();
});

// Single run provider
final runDetailProvider = FutureProvider.family<RunRecord, String>(
  (ref, runId) async {
    final repository = ref.watch(historyRepositoryProvider);
    return await repository.getRunById(runId);
  },
);

