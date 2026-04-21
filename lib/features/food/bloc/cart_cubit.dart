import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/restaurant_data.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addItem({
    required String partnerId,
    required String partnerName,
    required String partnerArea,
    required PartnerType partnerType,
    required CartItemData item,
  }) {
    // Clear cart if switching partners
    if (state.partnerId.isNotEmpty && state.partnerId != partnerId) {
      emit(CartState(
        partnerId: partnerId,
        partnerName: partnerName,
        partnerArea: partnerArea,
        partnerType: partnerType,
        items: [item.copyWith(quantity: 1)],
        deliveryAddress: state.deliveryAddress,
      ));
      return;
    }

    final idx = state.items.indexWhere((i) => i.id == item.id);
    List<CartItemData> updated;
    if (idx >= 0) {
      updated = List.from(state.items);
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + 1);
    } else {
      updated = [...state.items, item.copyWith(quantity: 1)];
    }

    emit(state.copyWith(
      partnerId: partnerId,
      partnerName: partnerName,
      partnerArea: partnerArea,
      partnerType: partnerType,
      items: updated,
    ));
  }

  void increment(String id) {
    final idx = state.items.indexWhere((i) => i.id == id);
    if (idx < 0) return;
    final updated = List<CartItemData>.from(state.items);
    updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + 1);
    emit(state.copyWith(items: updated));
  }

  void decrement(String id) {
    final idx = state.items.indexWhere((i) => i.id == id);
    if (idx < 0) return;
    final updated = List<CartItemData>.from(state.items);
    if (updated[idx].quantity <= 1) {
      updated.removeAt(idx);
    } else {
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity - 1);
    }
    if (updated.isEmpty) {
      emit(const CartState());
    } else {
      emit(state.copyWith(items: updated));
    }
  }

  void remove(String id) {
    final updated = state.items.where((i) => i.id != id).toList();
    if (updated.isEmpty) {
      emit(const CartState());
    } else {
      emit(state.copyWith(items: updated));
    }
  }

  void setDeliveryAddress(String address) {
    emit(state.copyWith(deliveryAddress: address));
  }

  void clear() => emit(const CartState());
}
