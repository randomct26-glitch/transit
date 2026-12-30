import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../services/area_grouping_service.dart';
import '../services/delivery_data.dart';

class AdminDeliveriesScreen extends StatelessWidget {
  const AdminDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final deliveries = DeliveryData.deliveries;
    final groups = AreaGroupingService.group(deliveries);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All deliveries'),
        actions: [
          IconButton(
            tooltip: 'Open delivery map',
            onPressed: () => context.go('/admin/map'),
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Today',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ...groups.map(
            (group) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    '${group.count}',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  group.area,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${group.postalCodes.join(', ')} • ${group.count} deliveries',
                ),
                children: group.deliveries
                    .map(
                      (delivery) => ListTile(
                        title: Text(delivery.id),
                        subtitle: Text(delivery.postalCode),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '24 deliveries in the current route',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

