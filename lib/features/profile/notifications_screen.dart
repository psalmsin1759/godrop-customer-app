import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';
  static const _filters = ['All', 'Orders', 'Promos', 'Wallet', 'System'];

  static const _notifications = [
    _Notif(
      icon: Icons.directions_bike_rounded,
      iconBg: Color(0xFFE8EFFF),
      iconColor: GodropColors.blue,
      title: 'Your parcel is on the way 🛵 ✨',
      body: 'Tunde just picked up at Admiralty Way',
      time: '2 min ago',
      isNew: true,
    ),
    _Notif(
      icon: Icons.local_offer_rounded,
      iconBg: Color(0xFFFFF0E8),
      iconColor: GodropColors.orange,
      title: 'Promo unlocked! 🎉',
      body: 'Use GODROP5 for 50% off your next parcel',
      time: '28 min ago',
      isNew: true,
    ),
    _Notif(
      icon: Icons.check_circle_rounded,
      iconBg: Color(0xFFE8F5EE),
      iconColor: GodropColors.success,
      title: 'Order delivered: ₦14,725',
      body: 'Rate your order from The Place Restaurant',
      time: 'Yesterday',
      isNew: false,
    ),
    _Notif(
      icon: Icons.account_balance_wallet_rounded,
      iconBg: Color(0xFFE8EFFF),
      iconColor: GodropColors.blue,
      title: 'Wallet topped up',
      body: '₦5,000 added from GTBank',
      time: 'Yesterday',
      isNew: false,
    ),
    _Notif(
      icon: Icons.group_add_rounded,
      iconBg: Color(0xFFF0E8FF),
      iconColor: Color(0xFF8B5CF6),
      title: 'Ayo joined using your code',
      body: 'You earned ₦1,000 referral bonus',
      time: 'Apr 13',
      isNew: false,
    ),
    _Notif(
      icon: Icons.medication_rounded,
      iconBg: Color(0xFFE8F5EE),
      iconColor: GodropColors.success,
      title: 'New: Pharmacy delivery is live',
      body: 'Order medicine from 55+ pharmacies',
      time: 'Apr 13',
      isNew: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      appBar: AppBar(
        backgroundColor: GodropColors.white,
        leading: GestureDetector(onTap: () => context.go('/profile'), child: const Icon(Icons.chevron_left_rounded, size: 28)),
        title: const Text('Notifications'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Mark read', style: TextStyle(color: GodropColors.blue, fontSize: 14))),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: GodropColors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((f) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _filter == f ? GodropColors.blue : GodropColors.background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(f, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: _filter == f ? Colors.white : GodropColors.slate)),
                    ),
                  ),
                )).toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _NotifCard(notif: _notifications[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notif {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final bool isNew;
  const _Notif({required this.icon, required this.iconBg, required this.iconColor, required this.title, required this.body, required this.time, required this.isNew});
}

class _NotifCard extends StatelessWidget {
  final _Notif notif;
  const _NotifCard({required this.notif});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notif.isNew ? GodropColors.blue.withOpacity(0.03) : GodropColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: notif.isNew ? GodropColors.blue.withOpacity(0.12) : Colors.transparent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: notif.iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(notif.icon, size: 20, color: notif.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(notif.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: GodropColors.ink))),
                    if (notif.isNew) Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: GodropColors.blue)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(notif.body, style: const TextStyle(fontSize: 13, color: GodropColors.slate, height: 1.4)),
                const SizedBox(height: 4),
                Text(notif.time, style: const TextStyle(fontSize: 11, color: GodropColors.mute)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
