// Result renderer widget.
import 'package:flutter/material.dart';

import '../../data/models/run_response.dart';

class ResultRenderer extends StatelessWidget {
  final RunOutput output;

  const ResultRenderer({super.key, required this.output});

  @override
  Widget build(BuildContext context) {
    switch (output.type) {
      case 'text':
        return _renderText(context, output.value as String);
      case 'list':
        return _renderList(context, output.value as List);
      case 'json':
        return _renderJson(context, output.value);
      case 'file':
        return _renderFile(context, output.value);
      default:
        return Text('Onbekend output type: ${output.type}');
    }
  }

  Widget _renderText(BuildContext context, String text) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          text,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _renderList(BuildContext context, List list) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...list.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(item.toString())),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _renderJson(BuildContext context, dynamic json) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          json.toString(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
              ),
        ),
      ),
    );
  }

  Widget _renderFile(BuildContext context, dynamic file) {
    // TODO: Implement file rendering
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('File output: ${file.toString()}'),
      ),
    );
  }
}

