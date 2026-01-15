// Tool definition model.
class ToolField {
  final String key;
  final String label;
  final String type;
  final bool required;
  final dynamic defaultValue;
  final String? placeholder;
  final List<String>? options;
  final ToolFieldValidation? validation;
  final ToolFieldUI? ui;

  ToolField({
    required this.key,
    required this.label,
    required this.type,
    this.required = true,
    this.defaultValue,
    this.placeholder,
    this.options,
    this.validation,
    this.ui,
  });

  factory ToolField.fromJson(Map<String, dynamic> json) {
    return ToolField(
      key: json['key'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
      required: json['required'] as bool? ?? true,
      defaultValue: json['default'],
      placeholder: json['placeholder'] as String?,
      options: json['options'] != null
          ? List<String>.from(json['options'] as List)
          : null,
      validation: json['validation'] != null
          ? ToolFieldValidation.fromJson(json['validation'] as Map<String, dynamic>)
          : null,
      ui: json['ui'] != null
          ? ToolFieldUI.fromJson(json['ui'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'label': label,
      'type': type,
      'required': required,
      if (defaultValue != null) 'default': defaultValue,
      if (placeholder != null) 'placeholder': placeholder,
      if (options != null) 'options': options,
      if (validation != null) 'validation': validation!.toJson(),
      if (ui != null) 'ui': ui!.toJson(),
    };
  }
}

class ToolFieldValidation {
  final int? minLen;
  final int? maxLen;
  final double? min;
  final double? max;
  final String? regex;

  ToolFieldValidation({
    this.minLen,
    this.maxLen,
    this.min,
    this.max,
    this.regex,
  });

  factory ToolFieldValidation.fromJson(Map<String, dynamic> json) {
    return ToolFieldValidation(
      minLen: json['min_len'] as int?,
      maxLen: json['max_len'] as int?,
      min: json['min'] as double?,
      max: json['max'] as double?,
      regex: json['regex'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (minLen != null) 'min_len': minLen,
      if (maxLen != null) 'max_len': maxLen,
      if (min != null) 'min': min,
      if (max != null) 'max': max,
      if (regex != null) 'regex': regex,
    };
  }
}

class ToolFieldUI {
  final double? step;
  final bool? multiline;
  final String? helperText;

  ToolFieldUI({
    this.step,
    this.multiline,
    this.helperText,
  });

  factory ToolFieldUI.fromJson(Map<String, dynamic> json) {
    return ToolFieldUI(
      step: json['step'] as double?,
      multiline: json['multiline'] as bool?,
      helperText: json['helper_text'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (step != null) 'step': step,
      if (multiline != null) 'multiline': multiline,
      if (helperText != null) 'helper_text': helperText,
    };
  }
}

class ToolDefinition {
  final String id;
  final String name;
  final String description;
  final String category;
  final String icon;
  final List<ToolField> fields;
  final String outputType;
  final Map<String, dynamic>? uiHints;

  ToolDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.fields,
    required this.outputType,
    this.uiHints,
  });

  factory ToolDefinition.fromJson(Map<String, dynamic> json) {
    return ToolDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      fields: (json['fields'] as List)
          .map((f) => ToolField.fromJson(f as Map<String, dynamic>))
          .toList(),
      outputType: json['output_type'] as String,
      uiHints: json['ui_hints'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'icon': icon,
      'fields': fields.map((f) => f.toJson()).toList(),
      'output_type': outputType,
      if (uiHints != null) 'ui_hints': uiHints,
    };
  }
}

