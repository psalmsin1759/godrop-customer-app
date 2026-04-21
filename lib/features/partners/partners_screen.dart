import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../shared/api/places_service.dart';
import '../food/models/restaurant_data.dart';

class PartnersScreen extends StatefulWidget {
  final PartnerType partnerType;
  const PartnersScreen({super.key, required this.partnerType});

  @override
  State<PartnersScreen> createState() => _PartnersScreenState();
}

class _PartnersScreenState extends State<PartnersScreen> {
  String _filter = 'All';
  String _deliveryAddress = 'Lekki Phase 1, Lagos';
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  PartnerType get _type => widget.partnerType;

  List<PartnerData> get _allOfType =>
      kAllPartners.where((p) => p.partnerType == _type).toList();

  List<PartnerData> get _filtered {
    final query = _searchQuery.toLowerCase();
    return _allOfType.where((p) {
      final matchesFilter = _filter == 'All' || p.cuisines.contains(_filter);
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      if (p.name.toLowerCase().contains(query)) return true;
      if (p.type.toLowerCase().contains(query)) return true;
      if (p.area.toLowerCase().contains(query)) return true;
      return p.menuCategories.any((cat) =>
          cat.items.any((item) => item.name.toLowerCase().contains(query)));
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showDeliverySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeliverySheet(
        currentAddress: _deliveryAddress,
        onAddressSelected: (addr) => setState(() => _deliveryAddress = addr),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    final filters = _type.filters;
    final color = _type.color;

    return Scaffold(
      backgroundColor: GodropColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: GodropColors.white,
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/home'),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                              color: GodropColors.background,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.chevron_left_rounded, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showDeliverySheet,
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Delivering to',
                                  style: TextStyle(fontSize: 11, color: GodropColors.mute)),
                              Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 13, color: color),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      _deliveryAddress,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: GodropColors.ink),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down_rounded,
                                      size: 16, color: GodropColors.ink),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: GodropColors.ink,
                          height: 1.2),
                      children: [
                        TextSpan(text: _type.listTitle),
                        TextSpan(
                            text: _type.listTitleAccent,
                            style: TextStyle(color: color)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                        color: GodropColors.background,
                        borderRadius: BorderRadius.circular(12)),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: const TextStyle(fontSize: 14, color: GodropColors.ink),
                      decoration: InputDecoration(
                        hintText: _type.searchHint,
                        hintStyle: const TextStyle(
                            color: GodropColors.mute, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: GodropColors.mute, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    size: 18, color: GodropColors.mute),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filters
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => setState(() => _filter = f),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _filter == f
                                          ? GodropColors.ink
                                          : GodropColors.background,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(f,
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: _filter == f
                                                ? Colors.white
                                                : GodropColors.slate)),
                                  ),
                                ),
                              ))
                          .toList(),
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
                      Text(
                        _searchQuery.isNotEmpty
                            ? '${results.length} result${results.length == 1 ? '' : 's'}'
                            : (_filter == 'All'
                                ? 'Featured near you'
                                : '$_filter ${_type.label.toLowerCase()}s'),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: GodropColors.ink),
                      ),
                      if (_searchQuery.isEmpty)
                        const Text('See all',
                            style: TextStyle(
                                fontSize: 14, color: GodropColors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(_type.emptyText,
                            style: const TextStyle(
                                fontSize: 15, color: GodropColors.mute)),
                      ),
                    )
                  else
                    ...results.map((p) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PartnerCard(
                            partner: p,
                            onTap: () =>
                                context.go('/partner/menu', extra: p),
                          ),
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

// ── Delivery address bottom sheet ────────────────────────────────────────────

class _DeliverySheet extends StatefulWidget {
  final String currentAddress;
  final ValueChanged<String> onAddressSelected;
  const _DeliverySheet(
      {required this.currentAddress, required this.onAddressSelected});

  @override
  State<_DeliverySheet> createState() => _DeliverySheetState();
}

class _DeliverySheetState extends State<_DeliverySheet> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();
  List<PlacesPrediction> _suggestions = [];
  bool _loading = false;

  static const _popular = [
    'Lekki Phase 1, Lagos',
    'Victoria Island (VI), Lagos',
    'Ikeja, Lagos',
    'Yaba, Lagos',
    'Surulere, Lagos',
    'Ikoyi, Lagos',
    'Ajah, Lagos',
    'Maryland, Lagos',
    'Gbagada, Lagos',
    'Magodo, Lagos',
    'Festac Town, Lagos',
    'Ojodu Berger, Lagos',
    'Oshodi, Lagos',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.currentAddress);
    _ctrl.addListener(_onChanged);
    Future.delayed(const Duration(milliseconds: 300),
        () { if (mounted) _focus.requestFocus(); });
  }

  void _onChanged() async {
    final q = _ctrl.text.trim();
    if (q.length < 2) {
      setState(() { _suggestions = []; _loading = false; });
      return;
    }
    setState(() => _loading = true);
    final results = await PlacesService.autocomplete(q);
    if (mounted) setState(() { _suggestions = results; _loading = false; });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final showPopular = _ctrl.text.trim().length < 2;

    return Container(
      height: MediaQuery.of(context).size.height * 0.78 + bottomInset,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: GodropColors.border,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Deliver to',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: GodropColors.ink)),
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Search your delivery address',
                style: TextStyle(fontSize: 13, color: GodropColors.slate)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 15, color: GodropColors.ink),
              decoration: InputDecoration(
                hintText: 'e.g. 14 Admiralty Way, Lekki',
                hintStyle: const TextStyle(color: GodropColors.mute, fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: GodropColors.blue, size: 20),
                suffixIcon: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: GodropColors.blue)))
                    : (_ctrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: GodropColors.mute, size: 18),
                            onPressed: _ctrl.clear)
                        : null),
                filled: true,
                fillColor: GodropColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: GodropColors.blue, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: showPopular
                ? ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: _popular.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 44),
                    itemBuilder: (_, i) => ListTile(
                      leading: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: GodropColors.blue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.location_on_rounded,
                            color: GodropColors.blue, size: 16),
                      ),
                      title: Text(_popular[i],
                          style: const TextStyle(
                              fontSize: 14,
                              color: GodropColors.ink,
                              fontWeight: FontWeight.w500)),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      dense: true,
                      onTap: () {
                        widget.onAddressSelected(_popular[i]);
                        Navigator.pop(context);
                      },
                    ),
                  )
                : (_suggestions.isEmpty && !_loading
                    ? const Center(
                        child: Text('No results found',
                            style: TextStyle(fontSize: 14, color: GodropColors.mute)))
                    : ListView.separated(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 44),
                        itemBuilder: (_, i) {
                          final p = _suggestions[i];
                          final label = p.secondaryText.isNotEmpty
                              ? '${p.mainText}, ${p.secondaryText}'
                              : p.mainText;
                          return ListTile(
                            leading: Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                color: GodropColors.blue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.place_rounded,
                                  color: GodropColors.blue, size: 16),
                            ),
                            title: Text(p.mainText,
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: GodropColors.ink,
                                    fontWeight: FontWeight.w500)),
                            subtitle: p.secondaryText.isNotEmpty
                                ? Text(p.secondaryText,
                                    style: const TextStyle(
                                        fontSize: 12, color: GodropColors.mute))
                                : null,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            dense: true,
                            onTap: () {
                              widget.onAddressSelected(label);
                              Navigator.pop(context);
                            },
                          );
                        },
                      )),
          ),
          SizedBox(height: bottomInset + 16),
        ],
      ),
    );
  }
}

// ── Partner card ─────────────────────────────────────────────────────────────

class _PartnerCard extends StatelessWidget {
  final PartnerData partner;
  final VoidCallback onTap;
  const _PartnerCard({required this.partner, required this.onTap});

  String _fmt(int kobo) =>
      kobo == 0 ? 'Free' : '₦${(kobo / 100).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    final color = partner.partnerType.color;
    final icon = partner.partnerType.icon;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            color: GodropColors.white,
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Center(
                      child: Icon(icon,
                          size: 48, color: color.withOpacity(0.3))),
                ),
                if (partner.tag != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: partner.tagColor,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(partner.tag!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.favorite_border_rounded,
                        size: 18, color: GodropColors.slate),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(partner.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: GodropColors.ink,
                                fontSize: 15)),
                        const SizedBox(height: 2),
                        Text('${partner.type} · ${partner.area}',
                            style: const TextStyle(
                                fontSize: 12, color: GodropColors.slate)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.local_shipping_outlined,
                                size: 12, color: GodropColors.mute),
                            const SizedBox(width: 3),
                            Text(
                              partner.deliveryFeeKobo == 0
                                  ? 'Free delivery'
                                  : 'Delivery: ${_fmt(partner.deliveryFeeKobo)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: partner.deliveryFeeKobo == 0
                                    ? GodropColors.success
                                    : GodropColors.mute,
                                fontWeight: partner.deliveryFeeKobo == 0
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: GodropColors.orange),
                        const SizedBox(width: 2),
                        Text(partner.rating.toString(),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: GodropColors.ink)),
                      ]),
                      Text(partner.deliveryTime,
                          style: const TextStyle(
                              fontSize: 11, color: GodropColors.mute)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
