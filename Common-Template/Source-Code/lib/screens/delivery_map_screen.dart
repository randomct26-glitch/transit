import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/area_grouping_service.dart';
import '../services/delivery_data.dart';

class DeliveryMapScreen extends StatefulWidget {
  const DeliveryMapScreen({
    super.key,
    required this.adminView,
  });

  final bool adminView;

  @override
  State<DeliveryMapScreen> createState() => _DeliveryMapScreenState();
}

class _DeliveryMapScreenState extends State<DeliveryMapScreen> {
  final MapController _mapController = MapController();
  DeliveryForGrouping? _selected;

  List<DeliveryForGrouping> get _deliveries => DeliveryData.deliveries;

  List<DeliveryForGrouping> get _located {
    return _deliveries
        .where((delivery) =>
            delivery.latitude != null && delivery.longitude != null)
        .toList();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMaps(DeliveryForGrouping delivery) async {
    final latitude = delivery.latitude;
    final longitude = delivery.longitude;
    if (latitude == null || longitude == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coordinates are missing for this stop')),
      );
      return;
    }

    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps')),
      );
    }
  }

  void _selectDelivery(DeliveryForGrouping delivery) {
    setState(() => _selected = delivery);
    final latitude = delivery.latitude;
    final longitude = delivery.longitude;
    if (latitude != null && longitude != null) {
      _mapController.move(LatLng(latitude, longitude), 15);
    }
  }

  List<LatLng> _routePoints() {
    final ordered = [..._located];
    if (ordered.length < 2) {
      return ordered.map((delivery) {
        return LatLng(delivery.latitude!, delivery.longitude!);
      }).toList();
    }

    final route = <DeliveryForGrouping>[ordered.removeAt(0)];
    while (ordered.isNotEmpty) {
      final current = route.last;
      ordered.sort((first, second) {
        final firstDistance = AreaGroupingService.haversineKm(
          current.latitude!,
          current.longitude!,
          first.latitude!,
          first.longitude!,
        );
        final secondDistance = AreaGroupingService.haversineKm(
          current.latitude!,
          current.longitude!,
          second.latitude!,
          second.longitude!,
        );
        return firstDistance.compareTo(secondDistance);
      });
      route.add(ordered.removeAt(0));
    }

    return route
        .map((delivery) => LatLng(delivery.latitude!, delivery.longitude!))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final routePoints = _routePoints();
    final initial = _located.isEmpty
        ? const LatLng(28.6139, 77.2090)
        : LatLng(_located.first.latitude!, _located.first.longitude!);
    final missingCount =
        _deliveries.length - _located.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.adminView ? 'All delivery map' : 'My delivery map'),
        actions: [
          IconButton(
            tooltip: 'Account',
            onPressed: () => context.go('/account'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initial,
              initialZoom: 12,
              onTap: (_, _) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.transitzone.app',
              ),
              if (routePoints.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 5,
                      color: colors.primary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (var index = 0; index < _located.length; index++)
                    _buildMarker(_located[index], index + 1, colors),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.route, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_located.length} mapped stops'
                        '${missingCount > 0 ? ' • $missingCount missing coordinates' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _DeliveryDetailsCard(
                delivery: _selected!,
                onNavigate: () => _openGoogleMaps(_selected!),
              ),
            ),
        ],
      ),
    );
  }

  Marker _buildMarker(
    DeliveryForGrouping delivery,
    int sequence,
    ColorScheme colors,
  ) {
    final isCompleted = delivery.completed;
    final isNext = delivery.next && !isCompleted;
    final color =
        isCompleted ? colors.tertiary : (isNext ? colors.error : colors.primary);

    return Marker(
      point: LatLng(delivery.latitude!, delivery.longitude!),
      width: isNext ? 48 : 42,
      height: isNext ? 48 : 42,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        key: ValueKey('delivery-marker-${delivery.id}'),
        onTap: () => _selectDelivery(delivery),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: isNext ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isNext ? null : BorderRadius.circular(10),
            border: Border.all(
              color: isCompleted
                  ? colors.onTertiary
                  : Colors.white,
              width: isNext ? 4 : 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: isCompleted
              ? const Icon(Icons.check, color: Colors.white, size: 22)
              : Text(
                  '$sequence',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
  }
}

class _DeliveryDetailsCard extends StatelessWidget {
  const _DeliveryDetailsCard({
    required this.delivery,
    required this.onNavigate,
  });

  final DeliveryForGrouping delivery;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasCoordinates =
        delivery.latitude != null && delivery.longitude != null;

    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    delivery.customerName ?? 'Customer',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  delivery.id,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(delivery.address ?? 'Address unavailable'),
            Text(
              '${delivery.area} • ${delivery.postalCode}',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: hasCoordinates ? onNavigate : null,
                icon: const Icon(Icons.navigation_outlined),
                label: Text(
                  hasCoordinates
                      ? 'Open in Google Maps'
                      : 'Navigation unavailable',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
