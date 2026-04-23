// Models for parcel and truck delivery flows
import 'package:json_annotation/json_annotation.dart';
import 'common_models.dart';

part 'delivery_models.g.dart';

// ── Parcel ────────────────────────────────────────────────────────────────────

@JsonSerializable()
class ParcelPriceBreakdown {
  final int deliveryFeeKobo;
  final int serviceFeeKobo;
  final int totalKobo;

  const ParcelPriceBreakdown({
    required this.deliveryFeeKobo,
    required this.serviceFeeKobo,
    required this.totalKobo,
  });

  factory ParcelPriceBreakdown.fromJson(Map<String, dynamic> json) =>
      _$ParcelPriceBreakdownFromJson(json);
  Map<String, dynamic> toJson() => _$ParcelPriceBreakdownToJson(this);
}

@JsonSerializable(includeIfNull: false)
class ParcelQuoteBody {
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final double? weightKg;
  final String? sizeCategory;

  const ParcelQuoteBody({
    required this.pickup,
    required this.dropoff,
    this.weightKg,
    this.sizeCategory,
  });

  factory ParcelQuoteBody.fromJson(Map<String, dynamic> json) =>
      _$ParcelQuoteBodyFromJson(json);
  Map<String, dynamic> toJson() => _$ParcelQuoteBodyToJson(this);
}

@JsonSerializable()
class ParcelQuoteResponse {
  final ParcelPriceBreakdown priceBreakdown;
  final int estimatedMinutes;

  const ParcelQuoteResponse({
    required this.priceBreakdown,
    required this.estimatedMinutes,
  });

  factory ParcelQuoteResponse.fromJson(Map<String, dynamic> json) =>
      _$ParcelQuoteResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ParcelQuoteResponseToJson(this);
}

@JsonSerializable(includeIfNull: false)
class ParcelOrderBody {
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final String packageDescription;
  final double? weightKg;
  final String? sizeCategory;
  final String paymentMethod;
  final String recipientName;
  final String recipientPhone;
  final String? scheduleAt;

  const ParcelOrderBody({
    required this.pickup,
    required this.dropoff,
    required this.packageDescription,
    this.weightKg,
    this.sizeCategory,
    required this.paymentMethod,
    required this.recipientName,
    required this.recipientPhone,
    this.scheduleAt,
  });

  factory ParcelOrderBody.fromJson(Map<String, dynamic> json) =>
      _$ParcelOrderBodyFromJson(json);
  Map<String, dynamic> toJson() => _$ParcelOrderBodyToJson(this);
}

@JsonSerializable()
class ParcelOrderResponse {
  final Map<String, dynamic> order;

  const ParcelOrderResponse({required this.order});

  factory ParcelOrderResponse.fromJson(Map<String, dynamic> json) =>
      _$ParcelOrderResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ParcelOrderResponseToJson(this);
}

// ── Truck ─────────────────────────────────────────────────────────────────────

@JsonSerializable()
class TruckType {
  final String id;
  final String name;
  final String description;
  final String? capacity;
  final String? imageUrl;
  final int baseFeeKobo;

  const TruckType({
    required this.id,
    required this.name,
    required this.description,
    this.capacity,
    this.imageUrl,
    required this.baseFeeKobo,
  });

  factory TruckType.fromJson(Map<String, dynamic> json) =>
      _$TruckTypeFromJson(json);
  Map<String, dynamic> toJson() => _$TruckTypeToJson(this);
}

@JsonSerializable()
class TruckTypesResponse {
  final List<TruckType> types;

  const TruckTypesResponse({required this.types});

  factory TruckTypesResponse.fromJson(Map<String, dynamic> json) =>
      _$TruckTypesResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TruckTypesResponseToJson(this);
}

@JsonSerializable()
class TruckPriceBreakdown {
  final int baseKobo;
  final int perKmKobo;
  final int totalKobo;

  const TruckPriceBreakdown({
    required this.baseKobo,
    required this.perKmKobo,
    required this.totalKobo,
  });

  factory TruckPriceBreakdown.fromJson(Map<String, dynamic> json) =>
      _$TruckPriceBreakdownFromJson(json);
  Map<String, dynamic> toJson() => _$TruckPriceBreakdownToJson(this);
}

@JsonSerializable(includeIfNull: false)
class TruckQuoteBody {
  final String truckTypeId;
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final List<LocationPoint>? stops;
  final String scheduledAt;

  const TruckQuoteBody({
    required this.truckTypeId,
    required this.pickup,
    required this.dropoff,
    this.stops,
    required this.scheduledAt,
  });

  factory TruckQuoteBody.fromJson(Map<String, dynamic> json) =>
      _$TruckQuoteBodyFromJson(json);
  Map<String, dynamic> toJson() => _$TruckQuoteBodyToJson(this);
}

@JsonSerializable()
class TruckQuoteResponse {
  final TruckPriceBreakdown priceBreakdown;
  final int estimatedMinutes;

  const TruckQuoteResponse({
    required this.priceBreakdown,
    required this.estimatedMinutes,
  });

  factory TruckQuoteResponse.fromJson(Map<String, dynamic> json) =>
      _$TruckQuoteResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TruckQuoteResponseToJson(this);
}

@JsonSerializable(includeIfNull: false)
class TruckOrderBody {
  final String truckTypeId;
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final List<LocationPoint>? stops;
  final String scheduledAt;
  final String paymentMethod;
  final String? notes;

  const TruckOrderBody({
    required this.truckTypeId,
    required this.pickup,
    required this.dropoff,
    this.stops,
    required this.scheduledAt,
    required this.paymentMethod,
    this.notes,
  });

  factory TruckOrderBody.fromJson(Map<String, dynamic> json) =>
      _$TruckOrderBodyFromJson(json);
  Map<String, dynamic> toJson() => _$TruckOrderBodyToJson(this);
}

@JsonSerializable()
class TruckOrderResponse {
  final Map<String, dynamic> order;

  const TruckOrderResponse({required this.order});

  factory TruckOrderResponse.fromJson(Map<String, dynamic> json) =>
      _$TruckOrderResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TruckOrderResponseToJson(this);
}
