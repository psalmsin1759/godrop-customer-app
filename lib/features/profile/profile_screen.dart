import 'package:GoDrop/shared/services/user_prefs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {


  String _userName = '';
  String _email = '';
  String _phone = '';

  @override
  void initState() {
    super.initState();
    _userName = UserPrefs.name;
    _email = UserPrefs.email;
    _phone = UserPrefs.email;
   
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: GodropColors.blueGradient),
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Profile', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
                      Icon(Icons.settings_outlined, color: Colors.white.withOpacity(0.8), size: 22),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7B4FA3), Color(0xFFC4478A)])),
                        child: const Center(child: Text('AO', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700))),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text(_userName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                           Text(_email, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                            child: const Text('GODROP MEMBER', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Stats
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.19), borderRadius: BorderRadius.circular(14)),
                    child: const Row(
                      children: [
                        Expanded(child: _StatItem(value: '42', label: 'Orders')),
                        _StatDivider(),
                        Expanded(child: _StatItem(value: '4.9', label: 'Avg rating')),
                        _StatDivider(),
                        Expanded(child: _StatItem(value: '₦125k', label: 'Saved')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    _MenuItem(icon: Icons.location_on_outlined, iconBg: const Color(0xFFFFEEE8), iconColor: GodropColors.orange, label: 'Saved addresses', sub: '3 places', onTap: () {}),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.credit_card_rounded, iconBg: const Color(0xFFE8EFFF), iconColor: GodropColors.blue, label: 'Payment methods', sub: '2 cards · 1 bank', onTap: () {}),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.account_balance_wallet_rounded, iconBg: const Color(0xFFE8F5EE), iconColor: GodropColors.success, label: 'My wallet', sub: 'Balance: ₦4,820', onTap: () => context.go('/wallet')),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.local_offer_rounded, iconBg: const Color(0xFFFFF0E8), iconColor: GodropColors.orange, label: 'Promos & rewards', sub: 'Earn ₦1,000 per friend', onTap: () {}),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.group_add_rounded, iconBg: const Color(0xFFE8EFFF), iconColor: GodropColors.blue, label: 'Refer & earn', sub: 'Earn ₦1,000 per friend', onTap: () {}),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.help_outline_rounded, iconBg: GodropColors.background, iconColor: GodropColors.slate, label: 'Help & support', sub: '', onTap: () {}),
                    const Divider(height: 1, indent: 62),
                    _MenuItem(icon: Icons.directions_bike_rounded, iconBg: GodropColors.background, iconColor: GodropColors.slate, label: 'Become a rider', sub: '', showArrow: false, onTap: () {}),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: Colors.white.withOpacity(0.2));
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String sub;
  final bool showArrow;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.iconBg, required this.iconColor, required this.label, required this.sub, this.showArrow = true, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 18, color: iconColor)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: GodropColors.ink)),
                  if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 12, color: GodropColors.mute)),
                ],
              ),
            ),
            if (showArrow) const Icon(Icons.chevron_right_rounded, color: GodropColors.mute, size: 20),
          ],
        ),
      ),
    );
  }
}
