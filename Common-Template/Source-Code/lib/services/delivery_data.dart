import 'area_grouping_service.dart';

abstract final class DeliveryData {
  static const deliveries = <DeliveryForGrouping>[
    DeliveryForGrouping(
      id: '#1024',
      customerName: 'Aarav Mehta',
      address: '18 Market Lane, Central Market',
      area: 'Central Market',
      postalCode: '110001',
      latitude: 28.6328,
      longitude: 77.2197,
      next: true,
    ),
    DeliveryForGrouping(
      id: '#1028',
      customerName: 'Meera Sharma',
      address: '42 Central Road',
      area: 'Central Market',
      postalCode: '110001',
      latitude: 28.6350,
      longitude: 77.2210,
    ),
    DeliveryForGrouping(
      id: '#1031',
      customerName: 'Nikhil Singh',
      address: 'Tower B, Market Square',
      area: 'Station Road',
      postalCode: '110002',
      latitude: 28.6450,
      longitude: 77.2150,
      completed: true,
    ),
    DeliveryForGrouping(
      id: '#1034',
      customerName: 'Pooja Kapoor',
      address: '7 Bazaar Street',
      area: 'Old Town',
      postalCode: '110006',
      latitude: 28.6507,
      longitude: 77.2334,
    ),
    DeliveryForGrouping(
      id: '#1042',
      customerName: 'Karan Verma',
      address: 'Address pending',
      area: 'Station Road',
      postalCode: '110002',
    ),
  ];
}
