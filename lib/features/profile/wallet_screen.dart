import 'package:flutter/material.dart';
import '../../app/theme.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const _transactions = [
    _Txn(label: 'Parcel · Lekki to VI', date: 'Today · 4:40 PM', amount: '-₦1,450', isCredit: false),
    _Txn(label: 'Wallet top-up · GTBank', date: 'Yesterday · 10:30 AM', amount: '+₦5,000', isCredit: true),
    _Txn(label: 'Food · The Place', date: 'Yesterday · 7:42 PM', amount: '-₦14,725', isCredit: false),
    _Txn(label: 'Referral bonus · Ayo', date: 'Apr 13 · 9:00 AM', amount: '+₦1,000', isCredit: true),
    _Txn(label: 'Truck · Ikoyi to Gbagada', date: 'Apr 10 · 9:00 AM', amount: '-₦35,000', isCredit: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
              decoration: const BoxDecoration(gradient: GodropColors.blueGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Wallet', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
                      Icon(Icons.more_horiz_rounded, color: Colors.white.withOpacity(0.8)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('GODROP WALLET BALANCE', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('₦ ', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w400)),
                      const Text('4,820', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1)),
                      Text('.50', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 22, fontWeight: FontWeight.w400)),
                    ],
                  ),
                  Text('≈ \$3.10 USD', style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _WalletBtn(label: '↑ Top up', onTap: () {}),
                      const SizedBox(width: 12),
                      _WalletBtn(label: '↓ Withdraw', onTap: () {}, outlined: true),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick actions
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _QuickAction(icon: Icons.send_rounded, label: 'Send'),
                        _QuickAction(icon: Icons.credit_card_rounded, label: 'Cards'),
                        _QuickAction(icon: Icons.phone_android_rounded, label: 'Airtime'),
                        _QuickAction(icon: Icons.receipt_long_rounded, label: 'Bills'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Recent activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: GodropColors.ink)),
                      Text('See all', style: TextStyle(fontSize: 14, color: GodropColors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: _transactions.asMap().entries.map((e) => Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: e.value.isCredit ? GodropColors.success.withOpacity(0.08) : GodropColors.background,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    e.value.isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                    size: 18,
                                    color: e.value.isCredit ? GodropColors.success : GodropColors.slate,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(e.value.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: GodropColors.ink)),
                                      Text(e.value.date, style: const TextStyle(fontSize: 12, color: GodropColors.mute)),
                                    ],
                                  ),
                                ),
                                Text(
                                  e.value.amount,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: e.value.isCredit ? GodropColors.success : GodropColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (e.key < _transactions.length - 1) const Divider(height: 1, indent: 62),
                        ],
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Txn {
  final String label;
  final String date;
  final String amount;
  final bool isCredit;
  const _Txn({required this.label, required this.date, required this.amount, required this.isCredit});
}

class _WalletBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool outlined;
  const _WalletBtn({required this.label, required this.onTap, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : GodropColors.orange,
          borderRadius: BorderRadius.circular(20),
          border: outlined ? Border.all(color: Colors.white.withOpacity(0.5)) : null,
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickAction({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: GodropColors.blue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: GodropColors.blue, size: 20),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: GodropColors.slate, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
