import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water guide')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _GuideTile(
            icon: Icons.inventory_2_outlined,
            title: 'Prepare your parcel',
            description:
                'Use a secure, properly sized package and add clear labels.',
          ),
          _GuideTile(
            icon: Icons.location_on_outlined,
            title: 'Choose the right area',
            description: 'Enter complete pickup and destination addresses.',
          ),
          _GuideTile(
            icon: Icons.track_changes_outlined,
            title: 'Track progress',
            description: 'Follow accepted, in-transit, and delivered statuses.',
          ),
        ],
      ),
    );
  }
}

class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(icon, color: colors.primary),
        ),
        title: Text(title),
        subtitle: Text(description),
        contentPadding: const EdgeInsets.all(12),
      ),
    );
  }
}
