import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../config/app_config.dart';
import '../services/delivery_personnel_service.dart';

class AdminPersonnelScreen extends StatefulWidget {
  const AdminPersonnelScreen({super.key});

  @override
  State<AdminPersonnelScreen> createState() => _AdminPersonnelScreenState();
}

class _AdminPersonnelScreenState extends State<AdminPersonnelScreen> {
  final List<_DeliveryPerson> _people = [
    const _DeliveryPerson(
      id: '',
      name: 'Rohit Kumar',
      phone: '+91 98765 43210',
      area: 'Central Market',
      postalCode: '110001',
      active: true,
    ),
    const _DeliveryPerson(
      id: '',
      name: 'Priya Shah',
      phone: '+91 98765 43211',
      area: 'Station Road',
      postalCode: '110002',
      active: true,
    ),
    const _DeliveryPerson(
      id: '',
      name: 'Arjun Mehta',
      phone: '+91 98765 43212',
      area: 'Old Town',
      postalCode: '110006',
      active: false,
    ),
  ];

  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadSupabasePersonnel();
  }

  Future<void> _loadSupabasePersonnel() async {
    if (!AppConfig.isSupabaseConfigured) return;

    try {
      final records = await DeliveryPersonnelService().list();
      if (!mounted) return;
      setState(() {
        _people
          ..clear()
          ..addAll(records.map(_deliveryPersonFromRecord));
      });
    } catch (_) {
      // Keep the local preview dataset if Supabase is unreachable.
    }
  }

  List<_DeliveryPerson> get _filteredPeople => _people.where((person) {
    final query = _search.trim().toLowerCase();
    return query.isEmpty ||
        person.name.toLowerCase().contains(query) ||
        person.area.toLowerCase().contains(query) ||
        person.phone.contains(query);
  }).toList();

  _DeliveryPerson _deliveryPersonFromRecord(DeliveryPersonnelRecord record) {
    return _DeliveryPerson(
      id: record.id,
      name: record.name,
      phone: record.phone,
      area: record.area,
      postalCode: record.postalCode,
      active: record.active,
    );
  }

  DeliveryPersonnelRecord _recordFromDeliveryPerson({
    required String id,
    required _DeliveryPerson person,
  }) {
    return DeliveryPersonnelRecord(
      id: id,
      name: person.name,
      phone: person.phone,
      area: person.area,
      postalCode: person.postalCode,
      active: person.active,
    );
  }

  Future<void> _openPersonForm({int? index}) async {
    final person = index == null ? null : _people[index];
    final result = await showDialog<_DeliveryPerson>(
      context: context,
      builder: (context) => _PersonnelFormDialog(person: person),
    );

    if (result == null) return;

    setState(() {
      if (index == null) {
        _people.insert(0, result);
      } else {
        _people[index] = result;
      }
    });

    if (AppConfig.isSupabaseConfigured) {
      try {
        final record = _recordFromDeliveryPerson(
          id: index == null ? '' : result.id,
          person: result,
        );
        if (index == null) {
          await DeliveryPersonnelService().create(record);
        } else {
          await DeliveryPersonnelService().update(record);
        }
        await _loadSupabasePersonnel();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved locally, but Supabase could not be updated'),
          ),
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          index == null ? 'Delivery person added' : 'Changes saved',
        ),
      ),
    );
  }

  void _setActive(int index, bool active) {
    final person = _people[index];
    setState(() => _people[index] = person.copyWith(active: active));
    if (AppConfig.isSupabaseConfigured && person.id.isNotEmpty) {
      unawaited(
        active
            ? DeliveryPersonnelService().update(
                _recordFromDeliveryPerson(
                  id: person.id,
                  person: person.copyWith(active: true),
                ),
              )
            : DeliveryPersonnelService().deactivate(person.id),
      );
    }
  }

  Future<void> _removePerson(int index) async {
    final person = _people[index];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove delivery person?'),
        content: Text('${person.name} will no longer receive assignments.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _people.removeAt(index));
    if (AppConfig.isSupabaseConfigured && person.id.isNotEmpty) {
      unawaited(DeliveryPersonnelService().remove(person.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeCount = _people.where((person) => person.active).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery personnel'),
        actions: [
          IconButton(
            tooltip: 'Add delivery person',
            onPressed: () => _openPersonForm(),
            icon: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$activeCount active',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    '${_people.length} total',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _search = value),
            decoration: const InputDecoration(
              labelText: 'Search personnel',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          ..._filteredPeople.map((person) {
            final index = _people.indexOf(person);
            return _PersonnelRow(
              person: person,
              onEdit: () => _openPersonForm(index: index),
              onToggle: (active) => _setActive(index, active),
              onRemove: () => _removePerson(index),
            );
          }),
          if (_filteredPeople.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No delivery personnel found',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _openPersonForm(),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add delivery person'),
          ),
        ],
      ),
    );
  }
}

class _PersonnelRow extends StatelessWidget {
  const _PersonnelRow({
    required this.person,
    required this.onEdit,
    required this.onToggle,
    required this.onRemove,
  });

  final _DeliveryPerson person;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;
  final VoidCallback onRemove;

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
        title: Text(person.name),
        subtitle: Text('${person.area} • ${person.phone}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(value: person.active, onChanged: onToggle),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'activate') onToggle(true);
                if (value == 'deactivate') onToggle(false);
                if (value == 'remove') onRemove();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: person.active ? 'deactivate' : 'activate',
                  child: Text(person.active ? 'Deactivate' : 'Activate'),
                ),
                const PopupMenuItem(value: 'remove', child: Text('Remove')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryPerson {
  const _DeliveryPerson({
    required this.id,
    required this.name,
    required this.phone,
    required this.area,
    required this.postalCode,
    required this.active,
  });

  final String id;
  final String name;
  final String phone;
  final String area;
  final String postalCode;
  final bool active;

  _DeliveryPerson copyWith({
    String? name,
    String? phone,
    String? area,
    String? postalCode,
    bool? active,
  }) {
    return _DeliveryPerson(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      area: area ?? this.area,
      postalCode: postalCode ?? this.postalCode,
      active: active ?? this.active,
    );
  }
}

class _PersonnelFormDialog extends StatefulWidget {
  const _PersonnelFormDialog({this.person});

  final _DeliveryPerson? person;

  @override
  State<_PersonnelFormDialog> createState() => _PersonnelFormDialogState();
}

class _PersonnelFormDialogState extends State<_PersonnelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late String _area;
  late bool _active;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.person?.name);
    _phone = TextEditingController(text: widget.person?.phone);
    _area = widget.person?.area ?? 'Central Market';
    _active = widget.person?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.person == null ? 'Add delivery person' : 'Edit delivery person',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final phone = (value ?? '').trim();
                  if (phone.isEmpty) return 'Phone number is required';
                  if (phone.replaceAll(RegExp(r'[^0-9]'), '').length < 10) {
                    return 'Enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _area,
                decoration: const InputDecoration(
                  labelText: 'Assigned area',
                  prefixIcon: Icon(Icons.location_on_outlined),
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
                onChanged: (value) {
                  if (value != null) setState(() => _area = value);
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                subtitle: const Text('Available for delivery assignments'),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(
              context,
              _DeliveryPerson(
                id: widget.person?.id ?? '',
                name: _name.text.trim(),
                phone: _phone.text.trim(),
                area: _area,
                postalCode: switch (_area) {
                  'Central Market' => '110001',
                  'Station Road' => '110002',
                  'Old Town' => '110006',
                  _ => '',
                },
                active: _active,
              ),
            );
          },
          child: Text(widget.person == null ? 'Add person' : 'Save changes'),
        ),
      ],
    );
  }
}
