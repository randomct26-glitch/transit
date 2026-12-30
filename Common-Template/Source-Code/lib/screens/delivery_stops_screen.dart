import 'package:material_ui/material_ui.dart';

class DeliveryStopsScreen extends StatelessWidget {
  const DeliveryStopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Today’s stops')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '4 stops in Central Market',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const _StopCard(
            number: 1,
            address: 'Shop 18, Market Lane',
            parcel: '#1024',
            next: true,
          ),
          const _StopCard(
            number: 2,
            address: 'House 42, Central Road',
            parcel: '#1028',
          ),
          const _StopCard(
            number: 3,
            address: 'Tower B, Market Square',
            parcel: '#1031',
          ),
          const _StopCard(
            number: 4,
            address: 'Shop 7, Bazaar Street',
            parcel: '#1034',
          ),
          const SizedBox(height: 8),
          Text(
            'Stops are grouped so you do not repeat the area.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.number,
    required this.address,
    required this.parcel,
    this.next = false,
  });

  final int number;
  final String address;
  final String parcel;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: next ? colors.primary : colors.surfaceContainerHighest,
          foregroundColor: next ? colors.onPrimary : colors.onSurfaceVariant,
          child: Text('$number'),
        ),
        title: Text(address),
        subtitle: Text('Parcel $parcel'),
        trailing: next
            ? FilledButton(
                onPressed: () {},
                child: const Text('Start'),
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}
