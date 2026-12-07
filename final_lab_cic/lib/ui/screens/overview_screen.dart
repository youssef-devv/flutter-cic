import 'package:flutter/material.dart';

import '../../logic/event_controller.dart';
import '../widgets/state_views.dart';

class OverviewScreen extends StatelessWidget {
  final EventController controller;
  final ValueChanged<int> onSelectTab;

  const OverviewScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Overview'),
        actions: [
          IconButton(
            onPressed: () => controller.loadAll(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          if (controller.isLoading && controller.summaryCounts.values.every((v) => v == 0)) {
            return const LoadingStateView(message: 'Loading summary...');
          }
          if (controller.errorMessage != null && controller.summaryCounts.values.every((v) => v == 0)) {
            return ErrorStateView(
              message: controller.errorMessage!,
              onRetry: () => controller.loadAll(),
            );
          }

          final counts = controller.summaryCounts;

          return RefreshIndicator(
            onRefresh: () => controller.loadAll(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber_rounded),
                        title: Text(controller.errorMessage!),
                      ),
                    ),
                  ),
                _SummaryTile(
                  title: 'Events',
                  count: counts['events'] ?? 0,
                  icon: Icons.event,
                  onTap: () => onSelectTab(1),
                ),
                const SizedBox(height: 12),
                _SummaryTile(
                  title: 'Sessions',
                  count: counts['sessions'] ?? 0,
                  icon: Icons.schedule,
                  onTap: () => onSelectTab(2),
                ),
                const SizedBox(height: 12),
                _SummaryTile(
                  title: 'Bookings',
                  count: counts['bookings'] ?? 0,
                  icon: Icons.confirmation_number,
                  onTap: () => onSelectTab(3),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final VoidCallback onTap;

  const _SummaryTile({
    required this.title,
    required this.count,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 28),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}