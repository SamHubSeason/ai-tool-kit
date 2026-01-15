// Tool detail screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/loading_widget.dart';
import './providers/tool_providers.dart';
import './widgets/dynamic_form.dart';
import './audio_recorder_screen.dart';

class ToolDetailScreen extends ConsumerWidget {
  final String toolId;

  const ToolDetailScreen({super.key, required this.toolId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toolAsync = ref.watch(toolDetailProvider(toolId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Terug naar home',
          onPressed: () => context.go('/tools'),
        ),
        title: const Text('Tool Details'),
      ),
      body: toolAsync.when(
        data: (tool) {
          // Default form view
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tool.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  tool.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                DynamicForm(
                  tool: tool,
                  onSubmit: (input) {
                    // Navigate to run result screen
                    context.go('/run-result', extra: {'toolId': toolId, 'input': input});
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Tool laden...'),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Fout bij laden van tool',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/tools'),
                child: const Text('Terug'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

