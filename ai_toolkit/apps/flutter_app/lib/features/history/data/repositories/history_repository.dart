// History repository.
import '../../../../core/http/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/run_record.dart';

class HistoryRepository {
  final ApiClient _apiClient;

  HistoryRepository(this._apiClient);

  Future<List<RunRecord>> getRuns({int limit = 50, int offset = 0}) async {
    final response = await _apiClient.get<List<dynamic>>(
      AppConstants.runsEndpoint,
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return (response.data as List)
        .map((json) => RunRecord.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<RunRecord> getRunById(String runId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${AppConstants.runsEndpoint}/$runId',
    );
    return RunRecord.fromJson(response.data!);
  }
}

