import 'package:material_ui/material_ui.dart';

class DeliveryEarningsScreen extends StatelessWidget {
  const DeliveryEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹1,240',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('12 completed deliveries'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'This week',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.calendar_month_outlined),
              title: Text('₹7,860'),
              subtitle: Text('68 deliveries'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.account_balance_outlined),
              title: Text('₹31,420'),
              subtitle: Text('Paid this month'),
            ),
          ),
        ],
      ),
    );
  }
}
