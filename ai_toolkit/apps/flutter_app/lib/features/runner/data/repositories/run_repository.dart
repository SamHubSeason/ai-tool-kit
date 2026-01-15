// Run repository.
import '../../../../core/http/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/run_response.dart';

class RunRepository {
  final ApiClient _apiClient;

  RunRepository(this._apiClient);

  Future<RunResponse> runTool(String toolId, Map<String, dynamic> input) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '${AppConstants.toolsEndpoint}/$toolId/run',
      data: {'input': input},
    );
    return RunResponse.fromJson(response.data!);
  }
}

