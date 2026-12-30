import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My area route'),
        actions: [
          IconButton(
            tooltip: 'Account',
            onPressed: () => context.go('/account'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colors.primary,
                  child: const Icon(Icons.near_me, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Central Market',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Text('Next area • 4 deliveries'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Stop sequence',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          const _RouteStop(
            number: 1,
            name: 'Shop 18, Market Lane',
            parcel: 'Parcel #1024',
            status: 'Next',
          ),
          const _RouteStop(
            number: 2,
            name: 'House 42, Central Road',
            parcel: 'Parcel #1028',
            status: 'Grouped',
          ),
          const _RouteStop(
            number: 3,
            name: 'Tower B, Market Square',
            parcel: 'Parcel #1031',
            status: 'Grouped',
          ),
          const _RouteStop(
            number: 4,
            name: 'Shop 7, Bazaar Street',
            parcel: 'Parcel #1034',
            status: 'Grouped',
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => context.go('/route/map'),
            icon: const Icon(Icons.navigation_outlined),
            label: const Text('Open route map'),
          ),
        ],
      ),
    );
  }
}

class _RouteStop extends StatelessWidget {
  const _RouteStop({
    required this.number,
    required this.name,
    required this.parcel,
    required this.status,
  });

  final int number;
  final String name;
  final String parcel;
  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: number == 1
              ? colors.primary
              : colors.surfaceContainerHighest,
          foregroundColor: number == 1
              ? colors.onPrimary
              : colors.onSurfaceVariant,
          child: Text('$number'),
        ),
        title: Text(name),
        subtitle: Text('$parcel • $status'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
