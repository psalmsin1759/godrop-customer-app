import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _biometric = true;
  bool _pushNotifications = true;
  bool _orderUpdates = true;
  bool _promos = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      appBar: AppBar(
        backgroundColor: GodropColors.white,
        leading: GestureDetector(onTap: () => context.go('/profile'), child: const Icon(Icons.chevron_left_rounded, size: 28)),
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader('ACCOUNT'),
            const SizedBox(height: 8),
            _SettingsCard(children: [
              _SettingsTile(label: 'Edit profile', icon: Icons.person_outline_rounded, onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Phone number', icon: Icons.phone_outlined, trailing: const Text('+234 803 414 2290', style: TextStyle(fontSize: 13, color: GodropColors.mute)), onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Email', icon: Icons.email_outlined, trailing: const Text('adaeze.o@gmail.com', style: TextStyle(fontSize: 13, color: GodropColors.mute)), onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Password', icon: Icons.lock_outline_rounded, trailing: const Text('Change', style: TextStyle(fontSize: 13, color: GodropColors.blue, fontWeight: FontWeight.w500)), onTap: () {}),
            ]),
            const SizedBox(height: 20),
            _SectionHeader('PREFERENCES'),
            const SizedBox(height: 8),
            _SettingsCard(children: [
              _SettingsTile(label: 'Language', icon: Icons.language_rounded, trailing: const Text('English (NG)', style: TextStyle(fontSize: 13, color: GodropColors.mute)), onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Currency', icon: Icons.payments_outlined, trailing: const Text('NGN ₦', style: TextStyle(fontSize: 13, color: GodropColors.mute)), onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsToggle(label: 'Dark mode', icon: Icons.dark_mode_outlined, value: _darkMode, onChanged: (v) => setState(() => _darkMode = v)),
              const Divider(height: 1, indent: 52),
              _SettingsToggle(label: 'Biometric login', icon: Icons.fingerprint_rounded, value: _biometric, onChanged: (v) => setState(() => _biometric = v)),
            ]),
            const SizedBox(height: 20),
            _SectionHeader('NOTIFICATIONS'),
            const SizedBox(height: 8),
            _SettingsCard(children: [
              _SettingsToggle(label: 'Push notifications', icon: Icons.notifications_outlined, value: _pushNotifications, onChanged: (v) => setState(() => _pushNotifications = v)),
              const Divider(height: 1, indent: 52),
              _SettingsToggle(label: 'Order updates', icon: Icons.receipt_long_outlined, value: _orderUpdates, onChanged: (v) => setState(() => _orderUpdates = v)),
              const Divider(height: 1, indent: 52),
              _SettingsToggle(label: 'Promotions & offers', icon: Icons.local_offer_outlined, value: _promos, onChanged: (v) => setState(() => _promos = v)),
            ]),
            const SizedBox(height: 20),
            _SettingsCard(children: [
              _SettingsTile(label: 'Privacy policy', icon: Icons.privacy_tip_outlined, onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Terms of service', icon: Icons.article_outlined, onTap: () {}),
              const Divider(height: 1, indent: 52),
              _SettingsTile(label: 'Sign out', icon: Icons.logout_rounded, labelColor: GodropColors.error, iconColor: GodropColors.error, onTap: () => context.go('/auth/phone')),
            ]),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: GodropColors.mute, letterSpacing: 0.8));
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget? trailing;
  final Color? labelColor;
  final Color? iconColor;
  final VoidCallback onTap;
  const _SettingsTile({required this.label, required this.icon, this.trailing, this.labelColor, this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor ?? GodropColors.slate),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: labelColor ?? GodropColors.ink, fontWeight: FontWeight.w500))),
            if (trailing != null) trailing!,
            if (trailing == null) const Icon(Icons.chevron_right_rounded, size: 18, color: GodropColors.mute),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SettingsToggle({required this.label, required this.icon, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: GodropColors.slate),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: GodropColors.ink, fontWeight: FontWeight.w500))),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: GodropColors.blue,
            activeTrackColor: GodropColors.blue.withValues(alpha: 0.4),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
