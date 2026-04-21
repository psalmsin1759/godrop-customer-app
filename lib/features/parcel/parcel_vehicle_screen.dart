import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../app/theme.dart';
import '../../shared/widgets/godrop_button.dart';
import 'models/parcel_location.dart';

class ParcelVehicleScreen extends StatefulWidget {
  final ParcelRouteData? routeData;
  const ParcelVehicleScreen({super.key, this.routeData});

  @override
  State<ParcelVehicleScreen> createState() => _ParcelVehicleScreenState();
}

class _ParcelVehicleScreenState extends State<ParcelVehicleScreen> {
  int _selectedVehicle = 0;
  int _selectedPayment = 0; // 0 = Cash, 1 = Online

  static const _vehicles = [
    _Vehicle(
      icon: Icons.directions_bike_rounded,
      label: 'Bike',
      capacity: 'Up to 8kg',
      price: '₦1,450',
      tag: '8 MIN',
      tagColor: GodropColors.success,
    ),
    _Vehicle(
      icon: Icons.airport_shuttle_rounded,
      label: 'Mini Van',
      capacity: 'Up to 400kg',
      price: '₦4,800',
      tag: null,
      tagColor: null,
    ),
    _Vehicle(
      icon: Icons.local_shipping_rounded,
      label: 'Pickup Truck',
      capacity: 'Up to 800kg',
      price: '₦8,200',
      tag: null,
      tagColor: null,
    ),
  ];

  ParcelLocation get _pickup =>
      widget.routeData?.pickup ??
      const ParcelLocation(lat: 6.4524, lng: 3.4754, name: 'Lekki Phase 1');

  ParcelLocation get _dropoff =>
      widget.routeData?.dropoff ??
      const ParcelLocation(lat: 6.4281, lng: 3.4219, name: 'Victoria Island');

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

  int get _etaMinutes => (_distanceKm * 2.5).ceil();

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
          southwest: LatLng(minLat - 0.005, minLng - 0.005),
          northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
        ),
        48,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = _vehicles[_selectedVehicle];
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: GodropColors.white,
      body: Column(
        children: [
          // Map area
          SizedBox(
            height: 280,
            child: Stack(
              children: [
                GoogleMap(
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
                // Back button
                Positioned(
                  top: topPad + 8,
                  left: 12,
                  child: GestureDetector(
                    onTap: () => context.go('/parcel/addresses'),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                          )
                        ],
                      ),
                      child: const Icon(Icons.chevron_left_rounded, size: 22),
                    ),
                  ),
                ),
                // Route label
                Positioned(
                  top: topPad + 8,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, color: GodropColors.orange, size: 14),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Text(
                                '${_pickup.name.split(',').first} → ${_dropoff.name.split(',').first}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: GodropColors.ink,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Distance + ETA pill
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: GodropColors.ink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.straighten_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            '${_distanceKm.toStringAsFixed(1)} km',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.access_time_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '$_etaMinutes min',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Vehicle list + payment
          Expanded(
            child: Container(
              color: GodropColors.background,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose a vehicle',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: GodropColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._vehicles.asMap().entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _VehicleCard(
                              vehicle: e.value,
                              selected: _selectedVehicle == e.key,
                              onTap: () => setState(() => _selectedVehicle = e.key),
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                    const Text(
                      'Payment method',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: GodropColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _PaymentOption(
                            icon: Icons.payments_outlined,
                            label: 'Cash',
                            selected: _selectedPayment == 0,
                            onTap: () => setState(() => _selectedPayment = 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PaymentOption(
                            icon: Icons.credit_card_rounded,
                            label: 'Online',
                            selected: _selectedPayment == 1,
                            onTap: () => setState(() => _selectedPayment = 1),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedPayment == 1) ...[
                      const SizedBox(height: 12),
                      const _OnlinePaymentCard(),
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          // Book button
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 16),
            color: GodropColors.white,
            child: GodropButton(
              label: 'Book ${vehicle.label} · ${vehicle.price}',
              onTap: () => context.go(
                '/parcel/finding',
                extra: ParcelRouteData(
                  pickup: _pickup,
                  dropoff: _dropoff,
                  vehicleIndex: _selectedVehicle,
                ),
              ),
              color: GodropColors.orange,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Payment widgets ────────────────────────────────────────────────────────────

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: GodropColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? GodropColors.blue : GodropColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? GodropColors.blue : GodropColors.slate,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? GodropColors.blue : GodropColors.slate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnlinePaymentCard extends StatelessWidget {
  const _OnlinePaymentCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GodropColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GodropColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: GodropColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.credit_card_rounded,
              color: GodropColors.slate,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No card saved',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: GodropColors.ink,
                  ),
                ),
                Text(
                  'Add a debit or credit card',
                  style: TextStyle(fontSize: 12, color: GodropColors.mute),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: GodropColors.slate),
        ],
      ),
    );
  }
}

// ── Vehicle data + card ────────────────────────────────────────────────────────

class _Vehicle {
  final IconData icon;
  final String label;
  final String capacity;
  final String price;
  final String? tag;
  final Color? tagColor;

  const _Vehicle({
    required this.icon,
    required this.label,
    required this.capacity,
    required this.price,
    this.tag,
    this.tagColor,
  });
}

class _VehicleCard extends StatelessWidget {
  final _Vehicle vehicle;
  final bool selected;
  final VoidCallback onTap;

  const _VehicleCard({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: GodropColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? GodropColors.blue : GodropColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected
                    ? GodropColors.blue.withOpacity(0.08)
                    : GodropColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                vehicle.icon,
                color: selected ? GodropColors.blue : GodropColors.slate,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        vehicle.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: GodropColors.ink,
                          fontSize: 15,
                        ),
                      ),
                      if (vehicle.tag != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: vehicle.tagColor!.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            vehicle.tag!,
                            style: TextStyle(
                              fontSize: 10,
                              color: vehicle.tagColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    vehicle.capacity,
                    style: const TextStyle(fontSize: 12, color: GodropColors.slate),
                  ),
                ],
              ),
            ),
            Text(
              vehicle.price,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: GodropColors.ink,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
