// Dynamic form widget for tool input.
import 'package:flutter/material.dart';

import '../../data/models/tool_definition.dart';

class DynamicForm extends StatefulWidget {
  final ToolDefinition tool;
  final Function(Map<String, dynamic>) onSubmit;

  const DynamicForm({
    super.key,
    required this.tool,
    required this.onSubmit,
  });

  @override
  State<DynamicForm> createState() => _DynamicFormState();
}

class _DynamicFormState extends State<DynamicForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};

  @override
  void initState() {
    super.initState();
    // Initialize with default values
    for (final field in widget.tool.fields) {
      if (field.defaultValue != null) {
        _formData[field.key] = field.defaultValue;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...widget.tool.fields.map((field) => _buildField(field)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Uitvoeren'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(ToolField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _buildFieldByType(field),
    );
  }

  Widget _buildFieldByType(ToolField field) {
    switch (field.type) {
      case 'textarea':
        return TextFormField(
          key: ValueKey(field.key),
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.placeholder,
            helperText: field.ui?.helperText,
            border: const OutlineInputBorder(),
          ),
          maxLines: field.ui?.multiline == true ? 5 : 3,
          initialValue: _formData[field.key]?.toString() ?? '',
          onSaved: (value) => _formData[field.key] = value ?? '',
          validator: (value) => _validateField(field, value),
        );

      case 'dropdown':
        return DropdownButtonFormField<String>(
          key: ValueKey(field.key),
          decoration: InputDecoration(
            labelText: field.label,
            border: const OutlineInputBorder(),
          ),
          value: _formData[field.key]?.toString() ?? field.defaultValue?.toString(),
          items: field.options
              ?.map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  ))
              .toList(),
          onChanged: (value) {
            setState(() {
              _formData[field.key] = value;
            });
          },
          validator: (value) => _validateField(field, value),
        );

      case 'toggle':
        return SwitchListTile(
          key: ValueKey(field.key),
          title: Text(field.label),
          subtitle: field.placeholder != null ? Text(field.placeholder!) : null,
          value: _formData[field.key] as bool? ?? field.defaultValue as bool? ?? false,
          onChanged: (value) {
            setState(() {
              _formData[field.key] = value;
            });
          },
        );

      default: // text, file, slider
        return TextFormField(
          key: ValueKey(field.key),
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.placeholder,
            helperText: field.ui?.helperText,
            border: const OutlineInputBorder(),
          ),
          initialValue: _formData[field.key]?.toString() ?? '',
          onSaved: (value) => _formData[field.key] = value ?? '',
          validator: (value) => _validateField(field, value),
        );
    }
  }

  String? _validateField(ToolField field, String? value) {
    if (field.required && (value == null || value.isEmpty)) {
      return '${field.label} is verplicht';
    }

    if (value == null || value.isEmpty) {
      return null;
    }

    if (field.validation != null) {
      if (field.validation!.minLen != null && value.length < field.validation!.minLen!) {
        return 'Minimaal ${field.validation!.minLen} tekens';
      }
      if (field.validation!.maxLen != null && value.length > field.validation!.maxLen!) {
        return 'Maximaal ${field.validation!.maxLen} tekens';
      }
    }

    return null;
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      widget.onSubmit(_formData);
    }
  }
}

