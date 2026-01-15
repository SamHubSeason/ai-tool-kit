// Run response model.
class RunResponse {
  final String runId;
  final String status;
  final RunOutput? output;
  final RunError? error;
  final RunMeta? meta;

  RunResponse({
    required this.runId,
    required this.status,
    this.output,
    this.error,
    this.meta,
  });

  factory RunResponse.fromJson(Map<String, dynamic> json) {
    return RunResponse(
      runId: json['run_id'] as String,
      status: json['status'] as String,
      output: json['output'] != null
          ? RunOutput.fromJson(json['output'] as Map<String, dynamic>)
          : null,
      error: json['error'] != null
          ? RunError.fromJson(json['error'] as Map<String, dynamic>)
          : null,
      meta: json['meta'] != null
          ? RunMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'run_id': runId,
      'status': status,
      if (output != null) 'output': output!.toJson(),
      if (error != null) 'error': error!.toJson(),
      if (meta != null) 'meta': meta!.toJson(),
    };
  }
}

class RunOutput {
  final String type;
  final dynamic value;

  RunOutput({
    required this.type,
    required this.value,
  });

  factory RunOutput.fromJson(Map<String, dynamic> json) {
    return RunOutput(
      type: json['type'] as String,
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'value': value,
    };
  }
}

class RunError {
  final String code;
  final String message;

  RunError({
    required this.code,
    required this.message,
  });

  factory RunError.fromJson(Map<String, dynamic> json) {
    return RunError(
      code: json['code'] as String,
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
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

