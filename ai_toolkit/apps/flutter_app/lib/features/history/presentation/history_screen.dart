// History screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import './providers/history_providers.dart';
import '../data/models/run_record.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(runHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Terug naar home',
          onPressed: () => context.go('/tools'),
        ),
        title: const Text('Geschiedenis'),
      ),
      body: historyAsync.when(
        data: (runs) {
          if (runs.isEmpty) {
            return const EmptyStateWidget(
              message: 'Geen runs gevonden',
              icon: Icons.history,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: runs.length,
            itemBuilder: (context, index) {
              final run = runs[index];
              return _RunCard(run: run);
            },
          );
        },
        loading: () => const LoadingWidget(message: 'Geschiedenis laden...'),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Fout bij laden van geschiedenis',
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
                onPressed: () => ref.refresh(runHistoryProvider),
                child: const Text('Opnieuw proberen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RunCard extends StatelessWidget {
  final RunRecord run;

  const _RunCard({required this.run});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          run.status == 'completed' ? Icons.check_circle : Icons.error,
          color: run.status == 'completed' ? Colors.green : Colors.red,
        ),
        title: Text(run.toolName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateFormat.format(run.createdAt)),
            if (run.meta != null && run.meta!.durationMs != null)
              Text(
                'Duur: ${(run.meta!.durationMs! / 1000).toStringAsFixed(2)}s',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          context.go('/result/${run.id}');
        },
      ),
    );
  }
}

