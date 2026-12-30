import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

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
                child: IconButton(
                  tooltip: 'Account',
                  onPressed: () => context.go('/account'),
                  icon: Icon(Icons.person_outline, color: colors.primary),
                ),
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
          const SizedBox(height: 18),
          Text(
            'Today’s area route',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _AreaRouteRow(
                    area: 'Central Market',
                    stops: '4 stops',
                    distance: '2.8 km',
                    color: colors.primary,
                  ),
                  const Divider(height: 24),
                  _AreaRouteRow(
                    area: 'Station Road',
                    stops: '3 stops',
                    distance: '4.1 km',
                    color: colors.tertiary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Why grouped delivery?',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.near_me_outlined),
              title: Text('Complete one area at a time'),
              subtitle: Text(
                'Stops in the same location are grouped to avoid repeat trips.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaRouteRow extends StatelessWidget {
  const _AreaRouteRow({
    required this.area,
    required this.stops,
    required this.distance,
    required this.color,
  });

  final String area;
  final String stops;
  final String distance;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.location_on_outlined, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(area, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                '$stops • $distance',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}
