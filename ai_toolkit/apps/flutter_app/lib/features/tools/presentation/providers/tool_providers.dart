// Tool providers.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/http/api_client.dart';
import '../../data/models/tool_definition.dart';
import '../../data/repositories/tool_repository.dart';

// API Client provider
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

// Repository provider
final toolRepositoryProvider = Provider<ToolRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ToolRepository(apiClient);
});

// Tools catalog provider
final toolCatalogProvider = FutureProvider<List<ToolDefinition>>((ref) async {
  final repository = ref.watch(toolRepositoryProvider);
  return await repository.getTools();
});

// Tool detail provider
final toolDetailProvider = FutureProvider.family<ToolDefinition, String>(
  (ref, toolId) async {
    final repository = ref.watch(toolRepositoryProvider);
    return await repository.getToolById(toolId);
  },
);

