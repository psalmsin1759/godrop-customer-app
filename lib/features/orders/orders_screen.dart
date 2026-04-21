import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../shared/widgets/animated_entrance.dart';
import 'bloc/order_cubit.dart';
import 'bloc/order_state.dart';
import 'models/active_order.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      appBar: AppBar(
        backgroundColor: GodropColors.white,
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: GodropColors.blue,
          unselectedLabelColor: GodropColors.slate,
          indicatorColor: GodropColors.blue,
          tabs: const [Tab(text: 'Active'), Tab(text: 'Completed'), Tab(text: 'Cancelled')],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ActiveOrders(),
          _CompletedOrders(),
          _CancelledOrders(),
        ],
      ),
    );
  }
}

class _ActiveOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        final orders = state.orders.reversed.toList(); // newest first
        if (orders.isEmpty) {
          return const Center(
            child: Text('No active orders', style: TextStyle(color: GodropColors.mute)),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, i) {
            final order = orders[i];
            final originalIndex = state.orders.length - 1 - i;
            return AnimatedEntrance(
              delay: Duration(milliseconds: i * 80),
              child: _ActiveOrderItem(
                order: order,
                isLatest: i == 0,
                onDismiss: () =>
                    context.read<OrderCubit>().removeOrder(originalIndex),
                onTrack: order.isTruck
                    ? null
                    : () => context.go('/tracking', extra: order),
              ),
            );
          },
        );
      },
    );
  }
}

String _partnerPrefix(String orderType) {
  switch (orderType) {
    case 'grocery': return 'G';
    case 'retail': return 'R';
    case 'pharmacy': return 'P';
    default: return 'F';
  }
}

String _orderTypeLabel(String orderType) {
  switch (orderType) {
    case 'grocery': return 'Grocery Order';
    case 'retail': return 'Retail Order';
    case 'pharmacy': return 'Pharmacy Order';
    case 'truck': return 'Truck';
    case 'parcel': return 'Parcel';
    default: return 'Food Order';
  }
}

IconData _orderTypeIcon(String orderType) {
  switch (orderType) {
    case 'grocery': return Icons.shopping_basket_rounded;
    case 'retail': return Icons.storefront_rounded;
    case 'pharmacy': return Icons.medication_rounded;
    case 'truck': return Icons.local_shipping_rounded;
    case 'parcel': return Icons.inventory_2_rounded;
    default: return Icons.restaurant_rounded;
  }
}

Color _orderTypeColor(String orderType) {
  switch (orderType) {
    case 'grocery': return const Color(0xFF0EA5E9);
    case 'retail': return const Color(0xFF8B5CF6);
    case 'pharmacy': return const Color(0xFF10B981);
    case 'truck': return GodropColors.orange;
    case 'parcel': return GodropColors.blue;
    default: return GodropColors.orange;
  }
}

class _ActiveOrderItem extends StatelessWidget {
  final ActiveOrderData order;
  final bool isLatest;
  final VoidCallback onDismiss;
  final VoidCallback? onTrack;

  const _ActiveOrderItem({
    required this.order,
    required this.isLatest,
    required this.onDismiss,
    this.onTrack,
  });

  @override
  Widget build(BuildContext context) {
    final isTruck = order.isTruck;
    final isPartner = order.isPartnerOrder;
    final routeLabel = isPartner
        ? '${order.partnerName ?? order.pickup.name} → ${order.dropoff.name.split(',').first}'
        : '${order.pickup.name.split(',').first} → ${order.dropoff.name.split(',').first}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isLatest)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: GodropColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Latest',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: GodropColors.success,
                  ),
                ),
              ],
            ),
          ),
        // Status / rider card
        if (isTruck)
          _TruckStatusCard(order: order)
        else if (isPartner)
          _PartnerOrderStatusCard(order: order)
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: GodropColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Rider',
                  style: TextStyle(
                      fontSize: 12,
                      color: GodropColors.mute,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                          color: GodropColors.ink, shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          order.riderInitials,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.riderName,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: GodropColors.ink)),
                          Row(children: [
                            const Icon(Icons.star_rounded,
                                size: 12, color: GodropColors.orange),
                            const SizedBox(width: 3),
                            Text(
                                '${order.riderRating}  ·  ${order.riderTrips} trips',
                                style: const TextStyle(
                                    fontSize: 12, color: GodropColors.slate)),
                          ]),
                          Text('${order.vehicleType} · ${order.riderVehicleNo}',
                              style: const TextStyle(
                                  fontSize: 11, color: GodropColors.mute)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(order.riderDistance,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: GodropColors.ink)),
                        const Text('away',
                            style: TextStyle(
                                fontSize: 11, color: GodropColors.mute)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        // Order card
        _OrderCard(
          id: '#${isPartner ? _partnerPrefix(order.orderType) : (isTruck ? 'T' : 'A')}${order.hashCode.abs() % 10000}',
          type: _orderTypeLabel(order.orderType),
          icon: _orderTypeIcon(order.orderType),
          iconBg: _orderTypeColor(order.orderType),
          route: routeLabel,
          date: isTruck && order.scheduledDate != null
              ? '${order.scheduledDate} · ${order.scheduledTime ?? ''}'
              : 'Today · Just now',
          amount: isPartner ? '' : order.vehiclePrice,
          status: isPartner ? 'Preparing' : (isTruck ? 'Scheduled' : 'In transit'),
          statusColor: isPartner
              ? GodropColors.success
              : (isTruck ? GodropColors.blue : GodropColors.orange),
          actionLabel: onTrack != null ? 'Track →' : null,
          onTap: onTrack ?? () {},
          confirmationCode: isPartner ? order.confirmationCode : null,
          foodSummary: isPartner ? order.foodSummary : null,
        ),
      ],
    );
  }
}

class _PartnerOrderStatusCard extends StatelessWidget {
  final ActiveOrderData order;
  const _PartnerOrderStatusCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final color = _orderTypeColor(order.orderType);
    final icon = _orderTypeIcon(order.orderType);
    final label = _orderTypeLabel(order.orderType);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GodropColors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.partnerName ?? label,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: GodropColors.ink)),
                    Text(order.foodSummary ?? 'Order placed',
                        style: const TextStyle(
                            fontSize: 12, color: GodropColors.slate)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GodropColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Preparing',
                    style: TextStyle(
                        color: GodropColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (order.confirmationCode != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: GodropColors.border),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: GodropColors.blue.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: GodropColors.blue.withOpacity(0.2), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded,
                      size: 16, color: GodropColors.blue),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Delivery confirmation code',
                          style: TextStyle(
                              fontSize: 11,
                              color: GodropColors.slate,
                              fontWeight: FontWeight.w500)),
                      Text(
                        order.confirmationCode!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: GodropColors.blue,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text('Share with rider',
                      style: TextStyle(
                          fontSize: 11,
                          color: GodropColors.mute.withOpacity(0.8))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TruckStatusCard extends StatelessWidget {
  final ActiveOrderData order;
  const _TruckStatusCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GodropColors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: GodropColors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_shipping_rounded,
                    size: 20, color: GodropColors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Truck Booking',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: GodropColors.ink)),
                    Text(order.vehicleType,
                        style: const TextStyle(
                            fontSize: 12, color: GodropColors.slate)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GodropColors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Scheduled',
                    style: TextStyle(
                        color: GodropColors.blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (order.scheduledDate != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: GodropColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.calendar_today_rounded,
                  label: order.scheduledDate!,
                ),
                const SizedBox(width: 10),
                _InfoChip(
                  icon: Icons.access_time_rounded,
                  label: order.scheduledTime ?? '',
                ),
                if (order.apartmentType != null) ...[
                  const SizedBox(width: 10),
                  _InfoChip(
                    icon: Icons.home_rounded,
                    label: order.apartmentType!,
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: GodropColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 14, color: GodropColors.mute),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'A driver will be assigned closer to your move date.',
                    style: TextStyle(fontSize: 12, color: GodropColors.mute),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: GodropColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: GodropColors.slate),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: GodropColors.ink,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _CompletedOrders extends StatelessWidget {
  static const _items = [
    (id: '#F9381', type: 'Food', icon: Icons.restaurant_rounded, iconBg: GodropColors.orange, route: 'The Place Restaurant', date: 'Yesterday · 7:42 PM', amount: '₦14,725', status: 'Delivered', statusColor: GodropColors.success),
    (id: '#T1219', type: 'Truck', icon: Icons.local_shipping_rounded, iconBg: GodropColors.blue, route: 'Ikoyi → Gbagada', date: 'Apr 10 · 9:00 AM', amount: '₦35,000', status: 'Delivered', statusColor: GodropColors.success),
    (id: '#G0935', type: 'Grocery', icon: Icons.shopping_basket_rounded, iconBg: Color(0xFF0EA5E9), route: 'Shoprite · 18 items', date: 'Apr 8 · 3:20 PM', amount: '₦22,340', status: 'Cancelled', statusColor: GodropColors.error),
    (id: '#R1124', type: 'Retail', icon: Icons.storefront_rounded, iconBg: Color(0xFF8B5CF6), route: 'Ikeja City Mall', date: 'Apr 4 · 1:15 PM', amount: '₦48,900', status: 'Delivered', statusColor: GodropColors.success),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final item = _items[i];
        return AnimatedEntrance(
          delay: Duration(milliseconds: i * 70),
          child: _OrderCard(
            id: item.id,
            type: item.type,
            icon: item.icon,
            iconBg: item.iconBg,
            route: item.route,
            date: item.date,
            amount: item.amount,
            status: item.status,
            statusColor: item.statusColor,
            onTap: i == 0 ? () => ctx.go('/orders/delivered') : () {},
          ),
        );
      },
    );
  }
}

class _CancelledOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('No cancelled orders', style: TextStyle(color: GodropColors.mute)));
  }
}

class _OrderCard extends StatelessWidget {
  final String id;
  final String type;
  final IconData icon;
  final Color iconBg;
  final String route;
  final String date;
  final String amount;
  final String status;
  final Color statusColor;
  final String? actionLabel;
  final String? confirmationCode;
  final String? foodSummary;
  final VoidCallback onTap;

  const _OrderCard({required this.id, required this.type, required this.icon, required this.iconBg, required this.route, required this.date, required this.amount, required this.status, required this.statusColor, this.actionLabel, this.confirmationCode, this.foodSummary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(type, style: const TextStyle(fontWeight: FontWeight.w600, color: GodropColors.ink, fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(id, style: const TextStyle(fontSize: 12, color: GodropColors.mute)),
                  ]),
                  Text(foodSummary ?? route, style: const TextStyle(fontSize: 12, color: GodropColors.slate)),
                  Text(date, style: const TextStyle(fontSize: 11, color: GodropColors.mute)),
                  if (confirmationCode != null) ...[
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.lock_rounded, size: 11, color: GodropColors.blue),
                      const SizedBox(width: 3),
                      Text('Code: $confirmationCode', style: const TextStyle(fontSize: 11, color: GodropColors.blue, fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amount, style: const TextStyle(fontWeight: FontWeight.w700, color: GodropColors.ink, fontSize: 14)),
                const SizedBox(height: 4),
                if (actionLabel != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: GodropColors.blue, borderRadius: BorderRadius.circular(20)),
                    child: Text(actionLabel!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text(status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
