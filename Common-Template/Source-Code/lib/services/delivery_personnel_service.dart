import 'package:supabase_flutter/supabase_flutter.dart';

class DeliveryPersonnelRecord {
  const DeliveryPersonnelRecord({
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

  factory DeliveryPersonnelRecord.fromMap(Map<String, dynamic> map) {
    return DeliveryPersonnelRecord(
      id: map['id'].toString(),
      name: map['name'] as String,
      phone: map['phone'] as String,
      area: map['area'] as String,
      postalCode: (map['postal_code'] as String?) ?? '',
      active: map['active'] as bool,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'area': area,
    'postal_code': postalCode,
    'active': active,
  };
}

class DeliveryPersonnelService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<DeliveryPersonnelRecord>> list() async {
    final rows = await _client
        .from('delivery_personnel')
        .select('id,name,phone,area,postal_code,active')
        .order('name');

    return (rows as List<dynamic>)
        .map((row) =>
            DeliveryPersonnelRecord.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> create(DeliveryPersonnelRecord person) async {
    await _client.from('delivery_personnel').insert(person.toMap());
  }

  Future<void> update(DeliveryPersonnelRecord person) async {
    await _client
        .from('delivery_personnel')
        .update(person.toMap())
        .eq('id', person.id);
  }

  Future<void> deactivate(String id) async {
    await _client
        .from('delivery_personnel')
        .update({'active': false})
        .eq('id', id);
  }

  Future<void> remove(String id) async {
    await _client
        .from('delivery_personnel')
        .delete()
        .eq('id', id);
  }
}
