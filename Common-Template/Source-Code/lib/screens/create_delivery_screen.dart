import 'package:material_ui/material_ui.dart';

class CreateDeliveryScreen extends StatelessWidget {
  const CreateDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New delivery')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Create a delivery',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter pickup and destination details.',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Pickup address',
              prefixIcon: Icon(Icons.my_location),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: 'Central Market',
            decoration: const InputDecoration(
              labelText: 'Delivery area',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Central Market',
                child: Text('Central Market'),
              ),
              DropdownMenuItem(
                value: 'Station Road',
                child: Text('Station Road'),
              ),
              DropdownMenuItem(value: 'Old Town', child: Text('Old Town')),
            ],
            onChanged: (_) {},
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Delivery address',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Parcel size',
              prefixIcon: Icon(Icons.inventory_2_outlined),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.local_shipping_outlined),
            label: const Text('Estimate delivery'),
          ),
        ],
      ),
    );
  }
}
