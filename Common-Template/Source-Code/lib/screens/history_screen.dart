import 'package:material_ui/material_ui.dart';

import '../widgets/app_empty_view.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: const AppEmptyView(
        icon: Icons.history_outlined,
        title: 'No deliveries yet',
        message: 'Your active and completed deliveries will appear here.',
      ),
    );
  }
}
