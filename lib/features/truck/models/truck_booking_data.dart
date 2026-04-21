import 'package:flutter/material.dart';
import '../../parcel/models/parcel_location.dart';

class TruckBookingData {
  final ParcelLocation pickup;
  final ParcelLocation dropoff;
  final double distanceKm;
  final int vehicleIndex;
  final String? apartmentType;
  final int loaderCount;
  final DateTime scheduledDate;
  final TimeOfDay scheduledTime;

  const TruckBookingData({
    required this.pickup,
    required this.dropoff,
    required this.distanceKm,
    required this.vehicleIndex,
    required this.apartmentType,
    required this.loaderCount,
    required this.scheduledDate,
    required this.scheduledTime,
  });

  static const _vehicleLabels = ['Mini Van', 'Pickup Truck', '3-Ton Truck', '10-Ton Truck'];
  static const _vehiclePrices = [15000, 28500, 62000, 145000];

  String get vehicleLabel => _vehicleLabels[vehicleIndex];

  int get vehicleBaseKobo => _vehiclePrices[vehicleIndex] * 100;
  int get loadersKobo => loaderCount * 5000 * 100;
  int get totalKobo => vehicleBaseKobo + loadersKobo;

  String _fmt(int kobo) {
    final n = (kobo ~/ 100).toString();
    return '₦${n.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
  }

  String get vehiclePriceLabel => _fmt(vehicleBaseKobo);
  String get loadersPriceLabel => _fmt(loadersKobo);
  String get totalLabel => _fmt(totalKobo);

  String get scheduledDateLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${scheduledDate.day} ${months[scheduledDate.month - 1]} ${scheduledDate.year}';
  }

  String get scheduledTimeLabel {
    final h = scheduledTime.hourOfPeriod == 0 ? 12 : scheduledTime.hourOfPeriod;
    final m = scheduledTime.minute.toString().padLeft(2, '0');
    final period = scheduledTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }
}
