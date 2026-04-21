import 'package:equatable/equatable.dart';
import '../models/restaurant_data.dart';

class CartItemData extends Equatable {
  final String id;
  final String name;
  final String desc;
  final int priceKobo;
  final String emoji;
  final int quantity;

  const CartItemData({
    required this.id,
    required this.name,
    required this.desc,
    required this.priceKobo,
    required this.emoji,
    this.quantity = 1,
  });

  CartItemData copyWith({int? quantity}) => CartItemData(
        id: id,
        name: name,
        desc: desc,
        priceKobo: priceKobo,
        emoji: emoji,
        quantity: quantity ?? this.quantity,
      );

  @override
  List<Object?> get props => [id, name, priceKobo, quantity];
}

class CartState extends Equatable {
  final String partnerId;
  final String partnerName;
  final String partnerArea;
  final PartnerType partnerType;
  final List<CartItemData> items;
  final String deliveryAddress;

  const CartState({
    this.partnerId = '',
    this.partnerName = '',
    this.partnerArea = '',
    this.partnerType = PartnerType.restaurant,
    this.items = const [],
    this.deliveryAddress = '',
  });

  bool get isEmpty => items.isEmpty;
  int get totalItems => items.fold(0, (s, i) => s + i.quantity);
  int get subtotalKobo => items.fold(0, (s, i) => s + i.priceKobo * i.quantity);

  // Backwards-compat getters used by CartCheckoutScreen
  String get restaurantId => partnerId;
  String get restaurantName => partnerName;
  String get restaurantArea => partnerArea;

  CartState copyWith({
    String? partnerId,
    String? partnerName,
    String? partnerArea,
    PartnerType? partnerType,
    List<CartItemData>? items,
    String? deliveryAddress,
  }) =>
      CartState(
        partnerId: partnerId ?? this.partnerId,
        partnerName: partnerName ?? this.partnerName,
        partnerArea: partnerArea ?? this.partnerArea,
        partnerType: partnerType ?? this.partnerType,
        items: items ?? this.items,
        deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      );

  @override
  List<Object?> get props => [partnerId, partnerType, items, deliveryAddress];
}
