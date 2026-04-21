import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../app/theme.dart';
import 'models/parcel_location.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../orders/models/active_order.dart';
import '../orders/bloc/order_cubit.dart';

enum _Phase { searching, results }

class FindingRiderScreen extends StatefulWidget {
  final ParcelRouteData? routeData;
  const FindingRiderScreen({super.key, this.routeData});

  @override
  State<FindingRiderScreen> createState() => _FindingRiderScreenState();
}

class _FindingRiderScreenState extends State<FindingRiderScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;
  _Phase _phase = _Phase.searching;
  Timer? _searchTimer;

  static const _riders = [
    _Rider(name: 'Chukwuemeka O.', rating: 4.9, trips: 1240, distance: '0.8 km', vehicleNo: 'KJA-342HB'),
    _Rider(name: 'Babatunde A.', rating: 4.7, trips: 876, distance: '1.2 km', vehicleNo: 'LND-891CA'),
    _Rider(name: 'Emeka S.', rating: 4.8, trips: 2103, distance: '1.5 km', vehicleNo: 'ABC-123DE'),
  ];

  static const _vehicleLabels = ['Bike delivery', 'Mini Van delivery', 'Pickup Truck delivery'];
  static const _vehicleTypes = ['Bike', 'Mini Van', 'Pickup Truck'];
  static const _vehiclePrices = ['₦1,450', '₦4,800', '₦8,200'];

  ParcelLocation get _pickup =>
      widget.routeData?.pickup ??
      const ParcelLocation(lat: 6.4524, lng: 3.4754, name: 'Lekki Phase 1');

  ParcelLocation get _dropoff =>
      widget.routeData?.dropoff ??
      const ParcelLocation(lat: 6.4281, lng: 3.4219, name: 'Victoria Island');

  int get _vehicleIndex => widget.routeData?.vehicleIndex ?? 0;

  double get _distanceKm {
    const r = 6371.0;
    final dLat = (_dropoff.lat - _pickup.lat) * pi / 180;
    final dLng = (_dropoff.lng - _pickup.lng) * pi / 180;
    final sinDLat = sin(dLat / 2);
    final sinDLng = sin(dLng / 2);
    final a = sinDLat * sinDLat +
        cos(_pickup.lat * pi / 180) *
            cos(_dropoff.lat * pi / 180) *
            sinDLng *
            sinDLng;
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(_pickup.lat, _pickup.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        ),
        Marker(
          markerId: const MarkerId('dropoff'),
          position: LatLng(_dropoff.lat, _dropoff.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      };

  Set<Polyline> get _polylines => {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [
            LatLng(_pickup.lat, _pickup.lng),
            LatLng(_dropoff.lat, _dropoff.lng),
          ],
          color: GodropColors.blue,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };

  void _onMapCreated(GoogleMapController ctrl) {
    final minLat = min(_pickup.lat, _dropoff.lat);
    final maxLat = max(_pickup.lat, _dropoff.lat);
    final minLng = min(_pickup.lng, _dropoff.lng);
    final maxLng = max(_pickup.lng, _dropoff.lng);
    ctrl.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        80,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _searchTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _phase = _Phase.results);
    });
  }

  @override
  void dispose() {
    _shimmer.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: GodropColors.background,
      body: Stack(
        children: [
          // Full-screen map
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  (_pickup.lat + _dropoff.lat) / 2,
                  (_pickup.lng + _dropoff.lng) / 2,
                ),
                zoom: 12,
              ),
              onMapCreated: _onMapCreated,
              markers: _markers,
              polylines: _polylines,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),
          // Top status card
          Positioned(
            top: topPad + 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _shimmer,
                    builder: (_, __) => Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _phase == _Phase.searching
                            ? Color.lerp(
                                GodropColors.blue,
                                GodropColors.orange,
                                _shimmer.value,
                              )!
                            : GodropColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _phase == _Phase.searching
                              ? 'Finding the nearest rider...'
                              : '${_riders.length} riders found nearby',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: GodropColors.ink,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          _phase == _Phase.searching
                              ? '${_riders.length} riders checked · Usually under 30s'
                              : 'Select a rider to confirm your booking',
                          style: const TextStyle(fontSize: 12, color: GodropColors.slate),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 20, 20, bottomPad + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order summary row
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: GodropColors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_vehicleLabels[_vehicleIndex]} · ${_vehiclePrices[_vehicleIndex]}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: GodropColors.ink,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${_pickup.name.split(',').first} → ${_dropoff.name.split(',').first} · ${_distanceKm.toStringAsFixed(1)} km',
                              style: const TextStyle(fontSize: 12, color: GodropColors.slate),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_phase == _Phase.searching) ...[
                    AnimatedBuilder(
                      animation: _shimmer,
                      builder: (_, __) => ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: const LinearProgressIndicator(
                          value: null,
                          backgroundColor: GodropColors.border,
                          color: GodropColors.orange,
                          minHeight: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Searching riders within 3 km...',
                      style: TextStyle(fontSize: 12, color: GodropColors.slate),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () => context.go('/home'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: GodropColors.border, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Cancel request',
                          style: TextStyle(
                            color: GodropColors.orange,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    const Divider(height: 1, color: GodropColors.divider),
                    const SizedBox(height: 8),
                    ..._riders.map(
                      (r) => _RiderCard(
                        rider: r,
                        vehicleType: _vehicleTypes[_vehicleIndex],
                        onSelect: () {
                          context.read<OrderCubit>().placeOrder(
                                ActiveOrderData(
                                  riderName: r.name,
                                  riderRating: r.rating,
                                  riderTrips: r.trips,
                                  riderVehicleNo: r.vehicleNo,
                                  riderDistance: r.distance,
                                  pickup: _pickup,
                                  dropoff: _dropoff,
                                  vehicleIndex: _vehicleIndex,
                                ),
                              );
                          context.go('/orders');
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rider {
  final String name;
  final double rating;
  final int trips;
  final String distance;
  final String vehicleNo;

  const _Rider({
    required this.name,
    required this.rating,
    required this.trips,
    required this.distance,
    required this.vehicleNo,
  });
}

class _RiderCard extends StatelessWidget {
  final _Rider rider;
  final String vehicleType;
  final VoidCallback onSelect;

  const _RiderCard({required this.rider, required this.vehicleType, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: GestureDetector(
        onTap: onSelect,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: GodropColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: GodropColors.border),
          ),
          child: Row(
            children: [
              // Avatar circle
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: GodropColors.ink,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    rider.name[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rider.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: GodropColors.ink,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 12, color: GodropColors.orange),
                        const SizedBox(width: 3),
                        Text(
                          '${rider.rating}  ·  ${rider.trips} trips',
                          style: const TextStyle(fontSize: 12, color: GodropColors.slate),
                        ),
                      ],
                    ),
                    Text(
                      '$vehicleType · ${rider.vehicleNo}',
                      style: const TextStyle(fontSize: 11, color: GodropColors.mute),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    rider.distance,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GodropColors.ink,
                    ),
                  ),
                  const Text(
                    'away',
                    style: TextStyle(fontSize: 11, color: GodropColors.mute),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
