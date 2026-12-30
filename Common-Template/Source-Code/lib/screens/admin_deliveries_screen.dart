import 'package:material_ui/material_ui.dart';

class AdminDeliveriesScreen extends StatelessWidget {
  const AdminDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('All deliveries')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Today',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          const _DeliveryRow(
            id: '#1024',
            area: 'Central Market',
            status: 'In transit',
            statusColor: 0,
          ),
          const _DeliveryRow(
            id: '#1028',
            area: 'Central Market',
            status: 'Pending',
            statusColor: 1,
          ),
          const _DeliveryRow(
            id: '#1031',
            area: 'Station Road',
            status: 'Completed',
            statusColor: 2,
          ),
          const _DeliveryRow(
            id: '#1034',
            area: 'Old Town',
            status: 'Pending',
            statusColor: 1,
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

class _DeliveryRow extends StatelessWidget {
  const _DeliveryRow({
    required this.id,
    required this.area,
    required this.status,
    required this.statusColor,
  });

  final String id;
  final String area;
  final String status;
  final int statusColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (statusColor) {
      0 => colors.primary,
      1 => colors.error,
      _ => colors.tertiary,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(Icons.inventory_2_outlined, color: color),
        ),
        title: Text(id),
        subtitle: Text(area),
        trailing: Text(
          status,
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
