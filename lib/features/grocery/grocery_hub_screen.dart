import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';

class GroceryHubScreen extends StatelessWidget {
  const GroceryHubScreen({super.key});

  static const _categories = [
    _GroceryCategory(emoji: '🍎', label: 'Fruits', color: Color(0xFFFFEEE8)),
    _GroceryCategory(emoji: '🥛', label: 'Dairy', color: Color(0xFFEEF4FF)),
    _GroceryCategory(emoji: '🥩', label: 'Meat', color: Color(0xFFFFEEEE)),
    _GroceryCategory(emoji: '🥤', label: 'Drinks', color: Color(0xFFEEF8EE)),
    _GroceryCategory(emoji: '🍿', label: 'Snacks', color: Color(0xFFFFF8EE)),
    _GroceryCategory(emoji: '🍞', label: 'Bakery', color: Color(0xFFFFF0E8)),
  ];

  static const _stores = [
    _GroceryStore(name: 'Shoprite', sub: 'Lekki Phase 1', deliveryTime: '2-hr slot', fee: '₦500 fee'),
    _GroceryStore(name: 'Ebeano Supermarket', sub: 'Lekki 1 · same-day', deliveryTime: '', fee: '₦350 fee'),
    _GroceryStore(name: 'Mile 12 Market', sub: 'Fresh produce', deliveryTime: '3-hr slot', fee: '₦800 fee'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodropColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: GodropColors.white,
              padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/home'),
                        child: Container(width: 36, height: 36, decoration: BoxDecoration(color: GodropColors.background, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.chevron_left_rounded, size: 22)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: GodropColors.ink, height: 1.25),
                      children: [
                        TextSpan(text: 'Fresh to your door,\n'),
                        TextSpan(text: 'in under 2 hours.', style: TextStyle(color: GodropColors.blue)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 46,
                    decoration: BoxDecoration(color: GodropColors.background, borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      children: [
                        SizedBox(width: 12),
                        Icon(Icons.search_rounded, color: GodropColors.mute, size: 20),
                        SizedBox(width: 8),
                        Text('Search groceries...', style: TextStyle(color: GodropColors.mute, fontSize: 14)),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Shop by category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: GodropColors.ink)),
                      Text('See all', style: TextStyle(fontSize: 14, color: GodropColors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: _categories.length,
                    itemBuilder: (_, i) => _GroceryCategoryCard(cat: _categories[i]),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Partner stores', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: GodropColors.ink)),
                      Text('See all', style: TextStyle(fontSize: 14, color: GodropColors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._stores.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _StoreCard(store: s),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryCategory {
  final String emoji;
  final String label;
  final Color color;
  const _GroceryCategory({required this.emoji, required this.label, required this.color});
}

class _GroceryCategoryCard extends StatelessWidget {
  final _GroceryCategory cat;
  const _GroceryCategoryCard({required this.cat});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: cat.color, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(cat.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 4),
          Text(cat.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: GodropColors.ink)),
        ],
      ),
    );
  }
}

class _GroceryStore {
  final String name;
  final String sub;
  final String deliveryTime;
  final String fee;
  const _GroceryStore({required this.name, required this.sub, required this.deliveryTime, required this.fee});
}

class _StoreCard extends StatelessWidget {
  final _GroceryStore store;
  const _StoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: GodropColors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: GodropColors.blue.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.store_rounded, color: GodropColors.blue, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(store.name, style: const TextStyle(fontWeight: FontWeight.w600, color: GodropColors.ink, fontSize: 14)),
                Text('${store.sub}${store.deliveryTime.isNotEmpty ? ' · ${store.deliveryTime}' : ''}', style: const TextStyle(fontSize: 12, color: GodropColors.slate)),
              ],
            ),
          ),
          Text(store.fee, style: const TextStyle(fontSize: 12, color: GodropColors.mute)),
        ],
      ),
    );
  }
}
