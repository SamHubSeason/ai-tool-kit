// Tool repository.
import '../../../../core/http/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/tool_definition.dart';

class ToolRepository {
  final ApiClient _apiClient;

  ToolRepository(this._apiClient);

  Future<List<ToolDefinition>> getTools() async {
    final response = await _apiClient.get<List<dynamic>>(AppConstants.toolsEndpoint);
    return (response.data as List)
        .map((json) => ToolDefinition.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ToolDefinition> getToolById(String toolId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${AppConstants.toolsEndpoint}/$toolId',
    );
    return ToolDefinition.fromJson(response.data!);
  }
}

