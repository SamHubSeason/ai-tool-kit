// Run record model for history.
class RunRecord {
  final String id;
  final String toolId;
  final String toolName;
  final String status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final RunMeta? meta;

  RunRecord({
    required this.id,
    required this.toolId,
    required this.toolName,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.meta,
  });

  factory RunRecord.fromJson(Map<String, dynamic> json) {
    return RunRecord(
      id: json['id'] as String,
      toolId: json['tool_id'] as String,
      toolName: json['tool_name'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      meta: json['meta'] != null
          ? RunMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tool_id': toolId,
      'tool_name': toolName,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      if (completedAt != null) 'completed_at': completedAt!.toIso8601String(),
      if (meta != null) 'meta': meta!.toJson(),
    };
  }
}

class RunMeta {
  final String? model;
  final int? tokensIn;
  final int? tokensOut;
  final int? durationMs;

  RunMeta({
    this.model,
    this.tokensIn,
    this.tokensOut,
    this.durationMs,
  });

  factory RunMeta.fromJson(Map<String, dynamic> json) {
    return RunMeta(
      model: json['model'] as String?,
      tokensIn: json['tokens_in'] as int?,
      tokensOut: json['tokens_out'] as int?,
      durationMs: json['duration_ms'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (model != null) 'model': model,
      if (tokensIn != null) 'tokens_in': tokensIn,
      if (tokensOut != null) 'tokens_out': tokensOut,
      if (durationMs != null) 'duration_ms': durationMs,
    };
  }
}

