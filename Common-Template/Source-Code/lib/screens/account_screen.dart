import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_controller.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final roleLabel = switch (auth.role) {
      'admin' => 'Admin',
      'delivery' => 'Delivery personnel',
      _ => 'Customer',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(Icons.person, color: colors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Transitzone account',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          roleLabel,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              subtitle: const Text('End this session'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await auth.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}
