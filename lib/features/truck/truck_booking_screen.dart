import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../app/theme.dart';
import '../../shared/widgets/godrop_button.dart';
import '../parcel/models/parcel_location.dart';
import 'models/truck_booking_data.dart';

const _kApiKey = 'AIzaSyDQrymY31J4gl5ws6SStg42Vpk_AfWFt_U';

const _kFallback = ParcelLocation(
  lat: 6.5244,
  lng: 3.3792,
  name: 'Lagos, Nigeria',
);

class TruckBookingScreen extends StatefulWidget {
  const TruckBookingScreen({super.key});

  @override
  State<TruckBookingScreen> createState() => _TruckBookingScreenState();
}

class _TruckBookingScreenState extends State<TruckBookingScreen> {
  GoogleMapController? _mapCtrl;
  ParcelLocation _pickup = _kFallback;
  ParcelLocation? _dropoff;
  bool _locating = true;

  int _selectedVehicle = 1;
  int _selectedApartment = -1;
  int _loaderCount = 1;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  static const _apartmentTypes = [
    _ApartmentType(icon: Icons.chair_rounded, label: 'Studio'),
    _ApartmentType(icon: Icons.bed_rounded, label: '1 Bedroom'),
    _ApartmentType(icon: Icons.bedroom_child_rounded, label: '2 Bedrooms'),
    _ApartmentType(icon: Icons.bedroom_parent_rounded, label: '3 Bedrooms'),
    _ApartmentType(icon: Icons.home_rounded, label: '4+ Bedrooms'),
  ];

  static const _vehicles = [
    _TruckOption(
      icon: Icons.airport_shuttle_rounded,
      label: 'Mini Van',
      specs: '4×6 ft · 500 kg · ETA 25 min',
      basePrice: 15000,
      priceLabel: '₦15,000',
      badge: null,
    ),
    _TruckOption(
      icon: Icons.local_shipping_rounded,
      label: 'Pickup Truck',
      specs: '6×8 ft · 1 ton · ETA 30 min',
      basePrice: 28500,
      priceLabel: '₦28,500',
      badge: 'MOST BOOKED',
    ),
    _TruckOption(
      icon: Icons.local_shipping_rounded,
      label: '3-Ton Truck',
      specs: '10×6 ft · 3 tons · ETA 45 min',
      basePrice: 62000,
      priceLabel: '₦62,000',
      badge: null,
    ),
    _TruckOption(
      icon: Icons.local_shipping_rounded,
      label: '10-Ton Truck',
      specs: '14×7 ft · 10 tons · ETA 60 min',
      basePrice: 145000,
      priceLabel: '₦145,000',
      badge: null,
    ),
  ];

  double? get _distanceKm {
    if (_dropoff == null) return null;
    return _haversineKm(_pickup.lat, _pickup.lng, _dropoff!.lat, _dropoff!.lng);
  }

  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(lat1)) * cos(_rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _rad(double deg) => deg * pi / 180;

  int get _totalKobo {
    int base = _vehicles[_selectedVehicle].basePrice * 100;
    base += _loaderCount * 500000;
    return base;
  }

  String get _totalLabel => '₦${(_totalKobo / 100).toStringAsFixed(0).replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      )}';

  @override
  void initState() {
    super.initState();
    _resolveCurrentLocation();
  }

  @override
  void dispose() {
    _mapCtrl?.dispose();
    super.dispose();
  }

  Future<void> _resolveCurrentLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _locating = false);
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final address = await _reverseGeocode(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _pickup = ParcelLocation(
            lat: position.latitude,
            lng: position.longitude,
            name: address ?? _kFallback.name,
          );
          _locating = false;
        });
        _updateCamera();
      }
    } catch (_) {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<String?> _reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '$lat,$lng',
        'key': _kApiKey,
        'language': 'en',
        'result_type': 'street_address|route|sublocality',
      });
      final res = await http.get(uri);
      final data = json.decode(res.body) as Map<String, dynamic>;
      if (data['status'] == 'OK') {
        final results = data['results'] as List;
        if (results.isNotEmpty) return results[0]['formatted_address'] as String;
      }
    } catch (_) {}
    return null;
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(_pickup.lat, _pickup.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          infoWindow: InfoWindow(title: _pickup.name),
        ),
        if (_dropoff != null)
          Marker(
            markerId: const MarkerId('dropoff'),
            position: LatLng(_dropoff!.lat, _dropoff!.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
            infoWindow: InfoWindow(title: _dropoff!.name),
          ),
      };

  Set<Polyline> get _polylines {
    if (_dropoff == null) return {};
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: [
          LatLng(_pickup.lat, _pickup.lng),
          LatLng(_dropoff!.lat, _dropoff!.lng),
        ],
        color: GodropColors.blue,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    };
  }

  void _updateCamera() {
    final ctrl = _mapCtrl;
    if (ctrl == null) return;
    if (_dropoff != null) {
      final minLat = min(_pickup.lat, _dropoff!.lat);
      final maxLat = max(_pickup.lat, _dropoff!.lat);
      final minLng = min(_pickup.lng, _dropoff!.lng);
      final maxLng = max(_pickup.lng, _dropoff!.lng);
      ctrl.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat - 0.005, minLng - 0.005),
            northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
          ),
          80,
        ),
      );
    } else {
      ctrl.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(_pickup.lat, _pickup.lng), 14),
      );
    }
  }

  Future<void> _openAddressPicker({required bool isPickup}) async {
    final result = await showModalBottomSheet<ParcelLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressPickerSheet(
        title: isPickup ? 'Change pickup address' : 'Set drop-off address',
      ),
    );
    if (result != null) {
      setState(() {
        if (isPickup) {
          _pickup = result;
        } else {
          _dropoff = result;
        }
      });
      await Future.delayed(const Duration(milliseconds: 300));
      _updateCamera();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: GodropColors.blue,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: GodropColors.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: GodropColors.blue,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: GodropColors.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  String get _dateLabel {
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
    if (isToday) return 'Today';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${_selectedDate.day} ${months[_selectedDate.month - 1]}';
  }

  String get _timeLabel {
    final h = _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
    final m = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final dist = _distanceKm;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: GodropColors.background,
      body: Column(
        children: [
          // ── Map ──
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.30,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(_pickup.lat, _pickup.lng),
                    zoom: 14,
                  ),
                  onMapCreated: (ctrl) {
                    setState(() => _mapCtrl = ctrl);
                    if (!_locating) _updateCamera();
                  },
                  markers: _markers,
                  polylines: _polylines,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
                Positioned(
                  top: topPad + 12,
                  left: 12,
                  child: GestureDetector(
                    onTap: () => context.go('/home'),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.chevron_left_rounded, size: 24),
                    ),
                  ),
                ),
                if (dist != null)
                  Positioned(
                    top: topPad + 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.straighten_rounded,
                              size: 14, color: GodropColors.blue),
                          const SizedBox(width: 4),
                          Text(
                            '${dist.toStringAsFixed(1)} km',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: GodropColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Booking panel ──
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPad + 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Book a Truck',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: GodropColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Set your route, pick a truck and add helpers',
                    style: TextStyle(fontSize: 14, color: GodropColors.slate),
                  ),
                  const SizedBox(height: 16),

                  // ── Route section ──
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: GodropColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.route_rounded,
                                size: 15, color: GodropColors.blue),
                            const SizedBox(width: 6),
                            const Text(
                              'YOUR ROUTE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: GodropColors.slate,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Spacer(),
                            if (dist != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: GodropColors.blue.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${dist.toStringAsFixed(1)} km away',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: GodropColors.blue,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: _locating
                              ? null
                              : () => _openAddressPicker(isPickup: true),
                          child: _AddressRow(
                            label: 'MOVING FROM',
                            address: _locating
                                ? 'Getting your location...'
                                : _pickup.name,
                            dotColor: GodropColors.orange,
                            hasAddress: !_locating,
                            loading: _locating,
                            actionLabel: _locating ? null : 'Edit',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 11),
                          child: Container(
                              width: 1.5, height: 20, color: GodropColors.border),
                        ),
                        GestureDetector(
                          onTap: () => _openAddressPicker(isPickup: false),
                          child: _AddressRow(
                            label: 'MOVING TO',
                            address: _dropoff?.name ?? 'Tap to add destination',
                            dotColor: GodropColors.blue,
                            hasAddress: _dropoff != null,
                            actionLabel: _dropoff != null ? 'Edit' : null,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ── Apartment type ──
                  const Text(
                    'What kind of apartment are you moving from?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GodropColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Helps us suggest the right truck size',
                    style: TextStyle(fontSize: 13, color: GodropColors.slate),
                  ),
                  const SizedBox(height: 12),
                  _ApartmentGrid(
                    types: _apartmentTypes,
                    selected: _selectedApartment,
                    onSelect: (i) {
                      setState(() {
                        _selectedApartment = i;
                        // Auto-suggest truck based on apartment size
                        _selectedVehicle = i < 2
                            ? 0
                            : i < 3
                                ? 1
                                : i < 4
                                    ? 2
                                    : 3;
                      });
                    },
                  ),

                  const SizedBox(height: 22),

                  // ── Truck selection ──
                  const Text(
                    'Choose your truck',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GodropColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._vehicles.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TruckCard(
                            option: e.value,
                            selected: _selectedVehicle == e.key,
                            onTap: () =>
                                setState(() => _selectedVehicle = e.key),
                          ),
                        ),
                      ),

                  const SizedBox(height: 22),

                  // ── Loaders ──
                  // ── Date & time ──
                  const Text(
                    'When are you moving?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GodropColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pick a date and time for your move',
                    style: TextStyle(fontSize: 13, color: GodropColors.slate),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: GodropColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: GodropColors.blue
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 18,
                                      color: GodropColors.blue),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'DATE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: GodropColors.mute,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      _dateLabel,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: GodropColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _pickTime,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: GodropColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: GodropColors.orange
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                      Icons.access_time_rounded,
                                      size: 18,
                                      color: GodropColors.orange),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'TIME',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: GodropColors.mute,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      _timeLabel,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: GodropColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // ── Loaders ──
                  const Text(
                    'How many loaders do you need?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GodropColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Loaders help carry and load your items',
                    style: TextStyle(fontSize: 13, color: GodropColors.slate),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: GodropColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: GodropColors.blue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.people_rounded,
                              color: GodropColors.blue, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_loaderCount loader${_loaderCount > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: GodropColors.ink,
                                ),
                              ),
                              Text(
                                '₦${(_loaderCount * 5000).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')} total',
                                style: const TextStyle(
                                    fontSize: 12, color: GodropColors.slate),
                              ),
                            ],
                          ),
                        ),
                        _LoaderCounter(
                          value: _loaderCount,
                          min: 1,
                          max: 20,
                          onChanged: (v) => setState(() => _loaderCount = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── CTA ──
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dist != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_vehicles[_selectedVehicle].label} · ${dist.toStringAsFixed(1)} km',
                        style: const TextStyle(
                            fontSize: 13, color: GodropColors.slate),
                      ),
                      Text(
                        '$_loaderCount loader${_loaderCount > 1 ? 's' : ''}',
                        style: const TextStyle(
                            fontSize: 13, color: GodropColors.slate),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Opacity(
                  opacity: _dropoff == null ? 0.5 : 1.0,
                  child: GodropButton(
                    label: 'Continue · $_totalLabel',
                    onTap: _dropoff == null
                        ? null
                        : () => context.push(
                              '/truck/confirmation',
                              extra: TruckBookingData(
                                pickup: _pickup,
                                dropoff: _dropoff!,
                                distanceKm: _distanceKm ?? 0,
                                vehicleIndex: _selectedVehicle,
                                apartmentType: _selectedApartment >= 0
                                    ? _apartmentTypes[_selectedApartment].label
                                    : null,
                                loaderCount: _loaderCount,
                                scheduledDate: _selectedDate,
                                scheduledTime: _selectedTime,
                              ),
                            ),
                    color: GodropColors.orange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Apartment grid ────────────────────────────────────────────────────────────

class _ApartmentType {
  final IconData icon;
  final String label;
  const _ApartmentType({required this.icon, required this.label});
}

class _ApartmentGrid extends StatelessWidget {
  final List<_ApartmentType> types;
  final int selected;
  final ValueChanged<int> onSelect;

  const _ApartmentGrid({
    required this.types,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.45,
      ),
      itemCount: types.length,
      itemBuilder: (_, i) {
        final t = types[i];
        final isSelected = selected == i;
        return GestureDetector(
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected
                  ? GodropColors.blue.withValues(alpha: 0.07)
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? GodropColors.blue : GodropColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  t.icon,
                  size: 24,
                  color: isSelected ? GodropColors.blue : GodropColors.slate,
                ),
                const SizedBox(height: 5),
                Text(
                  t.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? GodropColors.blue : GodropColors.ink,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Loader counter ────────────────────────────────────────────────────────────

class _LoaderCounter extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _LoaderCounter({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CountBtn(
          icon: Icons.remove_rounded,
          enabled: value > min,
          onTap: () => onChanged(value - 1),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: GodropColors.ink,
            ),
          ),
        ),
        _CountBtn(
          icon: Icons.add_rounded,
          enabled: value < max,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CountBtn(
      {required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled
              ? GodropColors.blue.withValues(alpha: 0.1)
              : GodropColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? GodropColors.blue : GodropColors.mute,
        ),
      ),
    );
  }
}

// ── Address row ───────────────────────────────────────────────────────────────

class _AddressRow extends StatelessWidget {
  final String label;
  final String address;
  final Color dotColor;
  final bool hasAddress;
  final String? actionLabel;
  final bool loading;

  const _AddressRow({
    required this.label,
    required this.address,
    required this.dotColor,
    required this.hasAddress,
    this.actionLabel,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GodropColors.mute,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      address,
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            hasAddress ? GodropColors.ink : GodropColors.mute,
                        fontWeight: hasAddress
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (loading) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: GodropColors.mute,
                      ),
                    ),
                  ] else if (actionLabel != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: GodropColors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Address picker sheet ──────────────────────────────────────────────────────

class _AddressPickerSheet extends StatefulWidget {
  final String title;
  const _AddressPickerSheet({required this.title});

  @override
  State<_AddressPickerSheet> createState() => _AddressPickerSheetState();
}

class _AddressPickerSheetState extends State<_AddressPickerSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPlaceSelected(Prediction prediction) {
    final lat = double.tryParse(prediction.lat ?? '');
    final lng = double.tryParse(prediction.lng ?? '');
    if (lat != null && lng != null && mounted) {
      Navigator.of(context).pop(ParcelLocation(
        lat: lat,
        lng: lng,
        name: prediction.description ?? _controller.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInset),
      child: Container(
        height: screenHeight * 0.5,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPad + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: GodropColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: GodropColors.ink,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: GodropColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close_rounded,
                        size: 18, color: GodropColors.slate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GooglePlaceAutoCompleteTextField(
              textEditingController: _controller,
              googleAPIKey: _kApiKey,
              inputDecoration: InputDecoration(
                hintText: 'Search for an address...',
                hintStyle:
                    const TextStyle(color: GodropColors.mute, fontSize: 15),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: GodropColors.slate, size: 20),
                filled: true,
                fillColor: GodropColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: GodropColors.blue, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              textStyle:
                  const TextStyle(fontSize: 15, color: GodropColors.ink),
              debounceTime: 500,
              countries: const ['ng'],
              isLatLngRequired: true,
              getPlaceDetailWithLatLng: _onPlaceSelected,
              itemClick: (Prediction prediction) {
                _controller
                  ..text = prediction.description ?? ''
                  ..selection = TextSelection.fromPosition(
                    TextPosition(offset: _controller.text.length),
                  );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Truck option ──────────────────────────────────────────────────────────────

class _TruckOption {
  final IconData icon;
  final String label;
  final String specs;
  final int basePrice;
  final String priceLabel;
  final String? badge;
  const _TruckOption({
    required this.icon,
    required this.label,
    required this.specs,
    required this.basePrice,
    required this.priceLabel,
    this.badge,
  });
}

class _TruckCard extends StatelessWidget {
  final _TruckOption option;
  final bool selected;
  final VoidCallback onTap;
  const _TruckCard(
      {required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? GodropColors.orange : GodropColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: GodropColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(option.icon, color: GodropColors.blue, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: GodropColors.ink,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        option.specs,
                        style: const TextStyle(
                            fontSize: 12, color: GodropColors.slate),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      option.priceLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: GodropColors.ink,
                        fontSize: 15,
                      ),
                    ),
                    const Text(
                      'inc. VAT',
                      style:
                          TextStyle(fontSize: 11, color: GodropColors.mute),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (option.badge != null)
            Positioned(
              top: -10,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GodropColors.orange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  option.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
