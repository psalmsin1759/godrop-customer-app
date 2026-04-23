// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParcelPriceBreakdown _$ParcelPriceBreakdownFromJson(
        Map<String, dynamic> json) =>
    ParcelPriceBreakdown(
      deliveryFeeKobo: (json['deliveryFeeKobo'] as num).toInt(),
      serviceFeeKobo: (json['serviceFeeKobo'] as num).toInt(),
      totalKobo: (json['totalKobo'] as num).toInt(),
    );

Map<String, dynamic> _$ParcelPriceBreakdownToJson(
        ParcelPriceBreakdown instance) =>
    <String, dynamic>{
      'deliveryFeeKobo': instance.deliveryFeeKobo,
      'serviceFeeKobo': instance.serviceFeeKobo,
      'totalKobo': instance.totalKobo,
    };

ParcelQuoteBody _$ParcelQuoteBodyFromJson(Map<String, dynamic> json) =>
    ParcelQuoteBody(
      pickup: LocationPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: LocationPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      sizeCategory: json['sizeCategory'] as String?,
    );

Map<String, dynamic> _$ParcelQuoteBodyToJson(ParcelQuoteBody instance) =>
    <String, dynamic>{
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      if (instance.weightKg case final value?) 'weightKg': value,
      if (instance.sizeCategory case final value?) 'sizeCategory': value,
    };

ParcelQuoteResponse _$ParcelQuoteResponseFromJson(Map<String, dynamic> json) =>
    ParcelQuoteResponse(
      priceBreakdown: ParcelPriceBreakdown.fromJson(
          json['priceBreakdown'] as Map<String, dynamic>),
      estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
    );

Map<String, dynamic> _$ParcelQuoteResponseToJson(
        ParcelQuoteResponse instance) =>
    <String, dynamic>{
      'priceBreakdown': instance.priceBreakdown,
      'estimatedMinutes': instance.estimatedMinutes,
    };

ParcelOrderBody _$ParcelOrderBodyFromJson(Map<String, dynamic> json) =>
    ParcelOrderBody(
      pickup: LocationPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: LocationPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      packageDescription: json['packageDescription'] as String,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      sizeCategory: json['sizeCategory'] as String?,
      paymentMethod: json['paymentMethod'] as String,
      recipientName: json['recipientName'] as String,
      recipientPhone: json['recipientPhone'] as String,
      scheduleAt: json['scheduleAt'] as String?,
    );

Map<String, dynamic> _$ParcelOrderBodyToJson(ParcelOrderBody instance) =>
    <String, dynamic>{
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      'packageDescription': instance.packageDescription,
      if (instance.weightKg case final value?) 'weightKg': value,
      if (instance.sizeCategory case final value?) 'sizeCategory': value,
      'paymentMethod': instance.paymentMethod,
      'recipientName': instance.recipientName,
      'recipientPhone': instance.recipientPhone,
      if (instance.scheduleAt case final value?) 'scheduleAt': value,
    };

ParcelOrderResponse _$ParcelOrderResponseFromJson(Map<String, dynamic> json) =>
    ParcelOrderResponse(
      order: json['order'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$ParcelOrderResponseToJson(
        ParcelOrderResponse instance) =>
    <String, dynamic>{
      'order': instance.order,
    };

TruckType _$TruckTypeFromJson(Map<String, dynamic> json) => TruckType(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      capacity: json['capacity'] as String?,
      imageUrl: json['imageUrl'] as String?,
      baseFeeKobo: (json['baseFeeKobo'] as num).toInt(),
    );

Map<String, dynamic> _$TruckTypeToJson(TruckType instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'capacity': instance.capacity,
      'imageUrl': instance.imageUrl,
      'baseFeeKobo': instance.baseFeeKobo,
    };

TruckTypesResponse _$TruckTypesResponseFromJson(Map<String, dynamic> json) =>
    TruckTypesResponse(
      types: (json['types'] as List<dynamic>)
          .map((e) => TruckType.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TruckTypesResponseToJson(TruckTypesResponse instance) =>
    <String, dynamic>{
      'types': instance.types,
    };

TruckPriceBreakdown _$TruckPriceBreakdownFromJson(Map<String, dynamic> json) =>
    TruckPriceBreakdown(
      baseKobo: (json['baseKobo'] as num).toInt(),
      perKmKobo: (json['perKmKobo'] as num).toInt(),
      totalKobo: (json['totalKobo'] as num).toInt(),
    );

Map<String, dynamic> _$TruckPriceBreakdownToJson(
        TruckPriceBreakdown instance) =>
    <String, dynamic>{
      'baseKobo': instance.baseKobo,
      'perKmKobo': instance.perKmKobo,
      'totalKobo': instance.totalKobo,
    };

TruckQuoteBody _$TruckQuoteBodyFromJson(Map<String, dynamic> json) =>
    TruckQuoteBody(
      truckTypeId: json['truckTypeId'] as String,
      pickup: LocationPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: LocationPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      stops: (json['stops'] as List<dynamic>?)
          ?.map((e) => LocationPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      scheduledAt: json['scheduledAt'] as String,
    );

Map<String, dynamic> _$TruckQuoteBodyToJson(TruckQuoteBody instance) =>
    <String, dynamic>{
      'truckTypeId': instance.truckTypeId,
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      if (instance.stops case final value?) 'stops': value,
      'scheduledAt': instance.scheduledAt,
    };

TruckQuoteResponse _$TruckQuoteResponseFromJson(Map<String, dynamic> json) =>
    TruckQuoteResponse(
      priceBreakdown: TruckPriceBreakdown.fromJson(
          json['priceBreakdown'] as Map<String, dynamic>),
      estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
    );

Map<String, dynamic> _$TruckQuoteResponseToJson(TruckQuoteResponse instance) =>
    <String, dynamic>{
      'priceBreakdown': instance.priceBreakdown,
      'estimatedMinutes': instance.estimatedMinutes,
    };

TruckOrderBody _$TruckOrderBodyFromJson(Map<String, dynamic> json) =>
    TruckOrderBody(
      truckTypeId: json['truckTypeId'] as String,
      pickup: LocationPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: LocationPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      stops: (json['stops'] as List<dynamic>?)
          ?.map((e) => LocationPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      scheduledAt: json['scheduledAt'] as String,
      paymentMethod: json['paymentMethod'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$TruckOrderBodyToJson(TruckOrderBody instance) =>
    <String, dynamic>{
      'truckTypeId': instance.truckTypeId,
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      if (instance.stops case final value?) 'stops': value,
      'scheduledAt': instance.scheduledAt,
      'paymentMethod': instance.paymentMethod,
      if (instance.notes case final value?) 'notes': value,
    };

TruckOrderResponse _$TruckOrderResponseFromJson(Map<String, dynamic> json) =>
    TruckOrderResponse(
      order: json['order'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$TruckOrderResponseToJson(TruckOrderResponse instance) =>
    <String, dynamic>{
      'order': instance.order,
    };
