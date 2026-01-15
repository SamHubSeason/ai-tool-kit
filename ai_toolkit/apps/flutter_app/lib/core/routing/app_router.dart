// Application routing configuration.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/account_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/runner/presentation/result_screen.dart';
import '../../features/tools/presentation/audio_recorder_screen.dart';
import '../../features/tools/presentation/tool_detail_screen.dart';
import '../../features/tools/presentation/tools_catalog_screen.dart';
import '../../shared/widgets/error_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/tools',
    routes: [
      GoRoute(
        path: '/tools',
        name: 'tools',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ToolsCatalogScreen(),
        ),
      ),
      GoRoute(
        path: '/tools/:id',
        name: 'tool-detail',
        pageBuilder: (context, state) {
          final toolId = state.pathParameters['id']!;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: ToolDetailScreen(toolId: toolId),
          );
        },
        routes: [
          GoRoute(
            path: 'record',
            name: 'audio-recorder',
            pageBuilder: (context, state) {
              final toolId = state.pathParameters['id']!;
              return _buildPageWithTransition(
                context: context,
                state: state,
                child: AudioRecorderScreen(toolId: toolId),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/run-result',
        name: 'run-result',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final toolId = extra?['toolId'] as String? ?? '';
          final input = extra?['input'] as Map<String, dynamic>? ?? {};
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: RunResultScreen(toolId: toolId, input: input),
          );
        },
      ),
      GoRoute(
        path: '/result/:runId',
        name: 'result',
        pageBuilder: (context, state) {
          final runId = state.pathParameters['runId']!;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: ResultScreen(runId: runId),
          );
        },
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const HistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/account',
        name: 'account',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AccountScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );

  /// Builds a page with custom slide transition.
  /// When going back, the current screen slides from left to right (exiting).
  /// When going forward, the new screen slides from right to left (entering).
  static CustomTransitionPage _buildPageWithTransition({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
  }) {
    // Determine if we're going back: if navigating to /tools (home), it's back navigation
    final newLocation = state.uri.path;
    final isNavigatingToHome = newLocation == '/tools';
    
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // When navigating to /tools, we're going back (screen slides from left to right)
        // Otherwise, we're going forward (screen slides from right to left)
        final isGoingBack = isNavigatingToHome;
        
        // When going back: new page (where we're returning to) slides in from left
        // When going forward: new page slides in from right
        final beginOffset = isGoingBack 
            ? const Offset(-1.0, 0.0)  // Coming from left when going back
            : const Offset(1.0, 0.0);   // Coming from right when going forward
        
        return SlideTransition(
          position: Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
    );
  }
}

