// Tools catalog screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import './providers/tool_providers.dart';

class ToolsCatalogScreen extends ConsumerWidget {
  const ToolsCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toolsAsync = ref.watch(toolCatalogProvider);

    return Scaffold(
      // Geen standaard AppBar; we bouwen een custom header zoals in het ontwerp.
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HomeHeader(
              onHistoryTap: () => context.go('/history'),
              onAccountTap: () => context.go('/account'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: toolsAsync.when(
        data: (tools) {
          if (tools.isEmpty) {
            return const EmptyStateWidget(
              message: 'Geen tools beschikbaar',
              icon: Icons.inbox,
            );
          }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: tools.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final tool = tools[index];
                      return _GradientToolCard(
                        index: index,
                        title: tool.name,
                        description: tool.description,
                onTap: () {
                  // Check if this tool has a custom screen and navigate directly
                  final customScreen = tool.uiHints?['custom_screen'] as String?;
                  if (customScreen == 'audio_recorder') {
                    context.go('/tools/${tool.id}/record');
                  } else {
                    context.go('/tools/${tool.id}');
                  }
                },
              );
            },
          );
        },
        loading: () => const LoadingWidget(message: 'Tools laden...'),
        error: (error, stack) {
          final errorMessage = error.toString();
          final isConnectionError = errorMessage.toLowerCase().contains('kan niet verbinden') ||
              errorMessage.toLowerCase().contains('connection refused') ||
              errorMessage.toLowerCase().contains('verbinding geweigerd');
          
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Fout bij laden van tools',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    errorMessage,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  if (isConnectionError) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, 
                                color: Colors.orange.shade700, 
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Mogelijke oplossing:',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Zorg ervoor dat de API server draait:\n'
                            'cd services/api\n'
                            'uvicorn app.main:app --reload',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => ref.refresh(toolCatalogProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Opnieuw proberen'),
                  ),
                ],
              ),
            ),
          );
        },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bovenste kaart met titel, subtitel en profiel-icoon – matcht het aangeleverde ontwerp.
class _HomeHeader extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final VoidCallback onAccountTap;

  const _HomeHeader({
    required this.onHistoryTap,
    required this.onAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Toolkit',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose a tool to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onAccountTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE5E7EB),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onHistoryTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE5E7EB),
                ),
                child: const Icon(
                  Icons.history,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grote gekleurde gradient-kaarten voor de tools, geïnspireerd op het ontwerp.
class _GradientToolCard extends StatelessWidget {
  final int index;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _GradientToolCard({
    required this.index,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _cardColors[index % _cardColors.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                title.toLowerCase().contains('audio') || title.toLowerCase().contains('notities')
                    ? Icons.mic
                    : Icons.description_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kleuren per kaart, gebaseerd op de aangeleverde hex-codes.
const List<List<Color>> _cardColors = [
  // Make a Summary – #6366f1
  [
    Color(0xFF6366F1),
    Color(0xFF4F46E5),
  ],
  // Make Notes – #8b5cf6
  [
    Color(0xFF8B5CF6),
    Color(0xFF7C3AED),
  ],
  // End of Day Report – #ec4899
  [
    Color(0xFFEC4899),
    Color(0xFFDB2777),
  ],
  // Get Motivation – #f59e0b
  [
    Color(0xFFF59E0B),
    Color(0xFFEA580C),
  ],
  // Audio Notes – #10b981 (green)
  [
    Color(0xFF10B981),
    Color(0xFF059669),
  ],
];

