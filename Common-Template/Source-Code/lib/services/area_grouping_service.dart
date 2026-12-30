import 'dart:math';

class DeliveryForGrouping {
  const DeliveryForGrouping({
    required this.id,
    required this.area,
    required this.postalCode,
    this.customerName,
    this.address,
    this.latitude,
    this.longitude,
    this.completed = false,
    this.next = false,
  });

  final String id;
  final String area;
  final String postalCode;
  final String? customerName;
  final String? address;
  final double? latitude;
  final double? longitude;
  final bool completed;
  final bool next;
}

class DeliveryAreaGroup {
  const DeliveryAreaGroup({
    required this.area,
    required this.postalCodes,
    required this.deliveries,
  });

  final String area;
  final List<String> postalCodes;
  final List<DeliveryForGrouping> deliveries;

  int get count => deliveries.length;
}

abstract final class AreaGroupingService {
  static const proximityRadiusKm = 3.0;

  static List<DeliveryAreaGroup> group(
    List<DeliveryForGrouping> deliveries,
  ) {
    final remaining = [...deliveries];
    final groups = <DeliveryAreaGroup>[];

    while (remaining.isNotEmpty) {
      final seed = remaining.removeAt(0);
      final members = <DeliveryForGrouping>[seed];

      remaining.removeWhere((delivery) {
        if (!_sameAreaOrPostal(seed, delivery)) return false;
        if (seed.latitude == null ||
            seed.longitude == null ||
            delivery.latitude == null ||
            delivery.longitude == null) {
          return false;
        }
        final seedLatitude = seed.latitude!;
        final seedLongitude = seed.longitude!;
        final deliveryLatitude = delivery.latitude!;
        final deliveryLongitude = delivery.longitude!;
        final distance = haversineKm(
          seedLatitude,
          seedLongitude,
          deliveryLatitude,
          deliveryLongitude,
        );
        if (distance <= proximityRadiusKm) {
          members.add(delivery);
          return true;
        }
        return false;
      });

      groups.add(
        DeliveryAreaGroup(
          area: seed.area,
          postalCodes: {
            for (final member in members)
              if (member.postalCode.trim().isNotEmpty)
                member.postalCode.trim(),
          }.toList(),
          deliveries: members,
        ),
      );
    }

    groups.sort((a, b) => b.count.compareTo(a.count));
    return groups;
  }

  static bool _sameAreaOrPostal(
    DeliveryForGrouping first,
    DeliveryForGrouping second,
  ) {
    final firstArea = first.area.trim().toLowerCase();
    final secondArea = second.area.trim().toLowerCase();
    final firstPostal = first.postalCode.trim();
    final secondPostal = second.postalCode.trim();

    if (firstArea.isNotEmpty &&
        firstArea == secondArea &&
        firstPostal.isNotEmpty &&
        secondPostal.isNotEmpty &&
        firstPostal.substring(0, min(3, firstPostal.length)) ==
            secondPostal.substring(0, min(3, secondPostal.length))) {
      return true;
    }

    return firstArea.isNotEmpty && firstArea == secondArea;
  }

  static double haversineKm(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    const earthRadiusKm = 6371.0;
    final latitudeDelta =
        _degreesToRadians(endLatitude - startLatitude);
    final longitudeDelta =
        _degreesToRadians(endLongitude - startLongitude);
    final startLat = _degreesToRadians(startLatitude);
    final endLat = _degreesToRadians(endLatitude);

    final haversine = sin(latitudeDelta / 2) * sin(latitudeDelta / 2) +
        sin(longitudeDelta / 2) *
            sin(longitudeDelta / 2) *
            cos(startLat) *
            cos(endLat);

    return earthRadiusKm *
        2 *
        atan2(sqrt(haversine), sqrt(1 - haversine));
  }

  static double _degreesToRadians(double degrees) => degrees * pi / 180;
}
