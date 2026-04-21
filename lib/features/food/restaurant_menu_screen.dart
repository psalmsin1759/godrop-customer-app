import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import 'bloc/cart_cubit.dart';
import 'bloc/cart_state.dart';
import 'models/restaurant_data.dart';

class RestaurantMenuScreen extends StatefulWidget {
  final RestaurantData restaurant;
  const RestaurantMenuScreen({super.key, required this.restaurant});

  @override
  State<RestaurantMenuScreen> createState() =>
      _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  RestaurantData get _r => widget.restaurant;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _r.menuCategories.length, vsync: this);
    _tabs.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _fmt(int kobo) =>
      '₦${(kobo / 100).toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        final isMyCart = cart.partnerId == _r.id;
        final totalItems = isMyCart ? cart.totalItems : 0;
        final totalKobo = isMyCart ? cart.subtotalKobo : 0;

        return Scaffold(
          backgroundColor: GodropColors.background,
          body: Stack(
            children: [
              NestedScrollView(
                headerSliverBuilder: (_, __) => [
                  SliverToBoxAdapter(
                    child: Container(
                      color: GodropColors.white,
                      child: Column(
                        children: [
                          // Hero image
                          Stack(
                            children: [
                              Container(
                                height: 180,
                                color: GodropColors.orange.withOpacity(0.08),
                                child: Center(
                                    child: Icon(Icons.restaurant_rounded,
                                        size: 72,
                                        color: GodropColors.orange
                                            .withOpacity(0.3))),
                              ),
                              Positioned(
                                top: MediaQuery.of(context).padding.top + 8,
                                left: 12,
                                child: GestureDetector(
                                  onTap: () => context.go('/food/restaurants'),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: const Icon(
                                        Icons.chevron_left_rounded,
                                        size: 22),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_r.name,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: GodropColors.ink)),
                                const SizedBox(height: 4),
                                Text('${_r.type} · ${_r.area}',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: GodropColors.slate)),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    _InfoChip(
                                        icon: Icons.star_rounded,
                                        label:
                                            '${_r.rating} (1.1K)',
                                        iconColor: GodropColors.orange),
                                    const SizedBox(width: 12),
                                    _InfoChip(
                                        icon: Icons.access_time_rounded,
                                        label: _r.deliveryTime,
                                        iconColor: GodropColors.slate),
                                    const SizedBox(width: 12),
                                    _InfoChip(
                                        icon: Icons.local_shipping_rounded,
                                        label: _r.deliveryFeeKobo == 0
                                            ? 'Free delivery'
                                            : '+ ${_fmt(_r.deliveryFeeKobo)}',
                                        iconColor: _r.deliveryFeeKobo == 0
                                            ? GodropColors.success
                                            : GodropColors.slate),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          TabBar(
                            controller: _tabs,
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            labelColor: GodropColors.blue,
                            unselectedLabelColor: GodropColors.slate,
                            indicatorColor: GodropColors.blue,
                            indicatorSize: TabBarIndicatorSize.label,
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                            tabs: _r.menuCategories
                                .map((c) => Tab(text: c.name))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                body: TabBarView(
                  controller: _tabs,
                  children: _r.menuCategories.map((category) {
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: category.items.length,
                      itemBuilder: (_, i) {
                        final item = category.items[i];
                        final cartItem = isMyCart
                            ? cart.items
                                .where((ci) => ci.id == item.id)
                                .firstOrNull
                            : null;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _MenuItemCard(
                            item: item,
                            cartQuantity: cartItem?.quantity ?? 0,
                            onAdd: () =>
                                context.read<CartCubit>().addItem(
                                      partnerId: _r.id,
                                      partnerName: _r.name,
                                      partnerArea: _r.area,
                                      partnerType: _r.partnerType,
                                      item: CartItemData(
                                        id: item.id,
                                        name: item.name,
                                        desc: item.desc,
                                        priceKobo: item.priceKobo,
                                        emoji: item.emoji,
                                      ),
                                    ),
                            onIncrement: () =>
                                context.read<CartCubit>().increment(item.id),
                            onDecrement: () =>
                                context.read<CartCubit>().decrement(item.id),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),

              // View cart button
              if (totalItems > 0)
                Positioned(
                  bottom: 24,
                  left: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => context.go('/food/cart'),
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                          color: GodropColors.blue,
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8)),
                            child: Center(
                                child: Text('$totalItems',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700))),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                              child: Text('View cart',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600))),
                          Text(_fmt(totalKobo),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemData item;
  final int cartQuantity;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _MenuItemCard({
    required this.item,
    required this.cartQuantity,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  String _fmt(int kobo) =>
      '₦${(kobo / 100).toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: GodropColors.ink,
                        fontSize: 15)),
                const SizedBox(height: 4),
                Text(item.desc,
                    style: const TextStyle(
                        fontSize: 12,
                        color: GodropColors.slate,
                        height: 1.4)),
                const SizedBox(height: 8),
                Text(_fmt(item.priceKobo),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: GodropColors.orange)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                    color: GodropColors.orange.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12)),
                child: Center(
                    child: Text(item.emoji,
                        style: const TextStyle(fontSize: 32))),
              ),
              if (cartQuantity == 0)
                GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                        color: GodropColors.blue, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 16),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: onDecrement,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                            color: GodropColors.blue, shape: BoxShape.circle),
                        child: const Icon(Icons.remove_rounded,
                            color: Colors.white, size: 14),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text('$cartQuantity',
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: GodropColors.ink)),
                    ),
                    GestureDetector(
                      onTap: onIncrement,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                            color: GodropColors.blue, shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  const _InfoChip(
      {required this.icon, required this.label, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 3),
        Text(label,
            style: const TextStyle(fontSize: 12, color: GodropColors.slate)),
      ],
    );
  }
}
