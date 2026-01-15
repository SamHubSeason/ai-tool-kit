// Result screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../history/presentation/providers/history_providers.dart';
import './providers/run_providers.dart';
import './widgets/result_renderer.dart';
import '../../history/data/models/run_record.dart';

class ResultScreen extends ConsumerWidget {
  final String runId;

  const ResultScreen({super.key, required this.runId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For MVP, fetch from history
    final runAsync = ref.watch(runDetailProvider(runId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Terug naar home',
          onPressed: () => context.go('/tools'),
        ),
        title: const Text('Resultaat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share
            },
          ),
        ],
      ),
      body: runAsync.when(
        data: (run) {
          // TODO: Fetch actual output from run
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Run: ${run.toolName}'),
                Text('Status: ${run.status}'),
                Text('Created: ${run.createdAt}'),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Resultaat laden...'),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Fout bij laden van resultaat',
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

// Alternative: Show result directly from run response
class RunResultScreen extends ConsumerWidget {
  final String toolId;
  final Map<String, dynamic> input;

  const RunResultScreen({
    super.key,
    required this.toolId,
    required this.input,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runAsync = ref.watch(runToolProvider);

    // Auto-run on mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (runAsync.isLoading) {
        ref.read(runToolProvider.notifier).runTool(toolId, input);
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Terug naar home',
          onPressed: () => context.go('/tools'),
        ),
        title: const Text('Resultaat'),
      ),
      body: runAsync.when(
        data: (response) {
          if (response.status == 'completed' && response.output != null) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResultRenderer(output: response.output!),
                  if (response.meta != null) ...[
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildMeta(context, response.meta!),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/tools'),
                    child: const Text('Terug naar tools'),
                  ),
                ],
              ),
            );
          } else if (response.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Fout',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(response.error!.message),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/tools'),
                    child: const Text('Terug'),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('Onbekende status'));
        },
        loading: () => const LoadingWidget(message: 'Tool uitvoeren...'),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Fout bij uitvoeren',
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

  Widget _buildMeta(BuildContext context, meta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Details',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (meta.model != null)
          Text('Model: ${meta.model}'),
        if (meta.tokensIn != null)
          Text('Input tokens: ${meta.tokensIn}'),
        if (meta.tokensOut != null)
          Text('Output tokens: ${meta.tokensOut}'),
        if (meta.durationMs != null)
          Text('Duur: ${(meta.durationMs! / 1000).toStringAsFixed(2)}s'),
      ],
    );
  }
}
