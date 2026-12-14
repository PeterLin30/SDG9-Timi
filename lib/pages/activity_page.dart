import 'package:flutter/material.dart';

import 'marketplace_data.dart';
import 'order_history_page.dart';
import 'responsive.dart';
import 'ui_helpers.dart';

/// Tab "Aktivitas": pemantauan seluruh transaksi layanan pengguna lengkap
/// dengan ringkasan belanja, pencarian, filter status & kategori, pengurutan,
/// serta navigasi ke Detail Pesanan.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  static const List<String> _statusFilters = [
    'Semua',
    'Menunggu',
    'Diproses',
    'Selesai',
    'Dibatalkan',
  ];

  static const List<String> _sortOptions = [
    'Terbaru dipesan',
    'Estimasi terdekat',
    'Nilai tertinggi',
    'Nilai terendah',
  ];

  final _store = MarketplaceStore.instance;
  final _searchCtrl = TextEditingController();
  String _selectedStatus = 'Semua';
  String _selectedCategory = 'Semua';
  String _sortBy = 'Terbaru dipesan';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Order> _filteredOrders() {
    final query = _searchCtrl.text.trim().toLowerCase();
    final list = _store.orders.where((order) {
      if (_selectedStatus != 'Semua' &&
          orderStatusLabel(order.status) != _selectedStatus) {
        return false;
      }
      if (_selectedCategory != 'Semua' &&
          order.offer.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final provider = _store.providerById(order.offer.providerId);
        final haystack = [
          order.id,
          order.offer.title,
          order.offer.category,
          order.offer.subCategory,
          provider.name,
          order.paymentMethod,
          order.briefSummary,
          ...order.selectedFocuses,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'Estimasi terdekat':
        list.sort((a, b) => a.targetDate.compareTo(b.targetDate));
        break;
      case 'Nilai tertinggi':
        list.sort((a, b) => b.totalPaid.compareTo(a.totalPaid));
        break;
      case 'Nilai terendah':
        list.sort((a, b) => a.totalPaid.compareTo(b.totalPaid));
        break;
      default:
        list.sort((a, b) => b.date.compareTo(a.date));
    }
    return list;
  }

  Future<void> _openFilterSheet() async {
    String tempCategory = _selectedCategory;
    String tempSort = _sortBy;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter & Urutkan Aktivitas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Kategori layanan',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final cat in _store.categories)
                    ChoiceChip(
                      label: Text(cat),
                      selected: tempCategory == cat,
                      selectedColor: kPrimary.withValues(alpha: 0.24),
                      onSelected: (_) =>
                          setSheetState(() => tempCategory = cat),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Urutkan berdasarkan',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final opt in _sortOptions)
                    ChoiceChip(
                      label: Text(opt),
                      selected: tempSort == opt,
                      selectedColor: kPrimary.withValues(alpha: 0.24),
                      onSelected: (_) => setSheetState(() => tempSort = opt),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setSheetState(() {
                        tempCategory = 'Semua';
                        tempSort = 'Terbaru dipesan';
                      }),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style:
                          FilledButton.styleFrom(backgroundColor: kPrimary),
                      onPressed: () => Navigator.pop(sheetCtx, true),
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (applied == true && mounted) {
      setState(() {
        _selectedCategory = tempCategory;
        _sortBy = tempSort;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Aktivitas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final allOrders = _store.orders;
          final filtered = _filteredOrders();
          final totalSpent = allOrders
              .where((o) => o.status != OrderStatus.dibatalkan)
              .fold<int>(0, (sum, o) => sum + o.totalPaid);
          final activeCount = allOrders.where((o) => o.isActive).length;
          final hasExtraFilter =
              _selectedCategory != 'Semua' || _sortBy != 'Terbaru dipesan';

          return ResponsiveBody(
            maxWidth: 960,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      _SummaryCard(
                          label: 'Total Pesanan', value: '${allOrders.length}'),
                      const SizedBox(width: 10),
                      _SummaryCard(label: 'Aktif', value: '$activeCount'),
                      const SizedBox(width: 10),
                      _SummaryCard(
                          label: 'Total Belanja',
                          value: formatRupiah(totalSpent)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Cari pesanan, layanan, atau penyedia...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _searchCtrl.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                  ),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: IconButton(
                          tooltip: 'Filter kategori & urutkan',
                          onPressed: _openFilterSheet,
                          icon: Badge(
                            isLabelVisible: hasExtraFilter,
                            child: const Icon(Icons.tune, color: kPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusFilters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final label = _statusFilters[i];
                      final selected = _selectedStatus == label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        selectedColor: kPrimary.withValues(alpha: 0.25),
                        onSelected: (_) =>
                            setState(() => _selectedStatus = label),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Row(
                    children: [
                      const Text(
                        'Daftar Aktivitas',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      if (_selectedCategory != 'Semua')
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            '• $_selectedCategory',
                            style: const TextStyle(
                                fontSize: 12,
                                color: kPrimary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${filtered.length} aktivitas',
                        style:
                            const TextStyle(fontSize: 12, color: kTextGrey),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: OrderListView(
                    store: _store,
                    ordersOverride: filtered,
                    emptyMessage:
                        'Tidak ada aktivitas yang cocok dengan filter saat ini.',
                    // padding bawah besar supaya tidak tertutup navbar
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: cardDecoration(),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: kPrimary,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(label,
                style: const TextStyle(fontSize: 11, color: kTextGrey)),
          ],
        ),
      ),
    );
  }
}
