import 'package:material_ui/material_ui.dart';

import '../widgets/app_status_pill.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onCreateDelivery});

  final VoidCallback onCreateDelivery;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good morning',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    Text(
                      'Transitzone',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(Icons.person_outline, color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Local delivery, made simple',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.tertiary],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [AppStatusPill(label: 'READY', isActive: false)],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a delivery request',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCreateDelivery,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                  ),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Create delivery'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
