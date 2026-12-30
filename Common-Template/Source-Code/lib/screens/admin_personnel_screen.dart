import 'package:material_ui/material_ui.dart';

class AdminPersonnelScreen extends StatelessWidget {
  const AdminPersonnelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Delivery personnel')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _PersonnelRow(
            name: 'Rohit Kumar',
            area: 'Central Market',
            deliveries: '4 / 6 stops',
            available: true,
          ),
          const _PersonnelRow(
            name: 'Priya Shah',
            area: 'Station Road',
            deliveries: '3 / 5 stops',
            available: true,
          ),
          const _PersonnelRow(
            name: 'Arjun Mehta',
            area: 'Old Town',
            deliveries: 'Offline',
            available: false,
          ),
          const SizedBox(height: 8),
          Text(
            'Assign personnel from each area route',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PersonnelRow extends StatelessWidget {
  const _PersonnelRow({
    required this.name,
    required this.area,
    required this.deliveries,
    required this.available,
  });

  final String name;
  final String area;
  final String deliveries;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(Icons.person_outline, color: colors.primary),
        ),
        title: Text(name),
        subtitle: Text('$area • $deliveries'),
        trailing: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: available ? colors.tertiary : colors.outline,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
