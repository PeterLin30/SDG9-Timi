import 'package:flutter/material.dart';

import 'chat_room_page.dart';
import 'marketplace_data.dart';
import 'order_detail_page.dart';
import 'responsive.dart';
import 'ui_helpers.dart';

/// Riwayat pesanan + daftar penyedia yang pernah dipakai.
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MarketplaceStore.instance;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('Riwayat'),
          bottom: const TabBar(
            labelColor: kPrimary,
            indicatorColor: kPrimary,
            tabs: [Tab(text: 'Pesanan'), Tab(text: 'Penyedia Dipakai')],
          ),
        ),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) => ResponsiveBody(
            maxWidth: 960,
            child: TabBarView(
              children: [
                OrderListView(store: store),
                _ProviderTab(store: store),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _openChat(BuildContext context, String providerId, [ServiceOffer? offer]) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatRoomPage(providerId: providerId, offer: offer),
    ),
  );
}

void _openOrderDetail(BuildContext context, Order order) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)),
  );
}

/// Daftar pesanan interaktif (dipakai di tab Riwayat dan halaman Aktivitas).
class OrderListView extends StatelessWidget {
  final MarketplaceStore store;
  final List<Order>? ordersOverride;
  final EdgeInsets padding;
  final String emptyMessage;

  const OrderListView({
    super.key,
    required this.store,
    this.ordersOverride,
    this.padding = const EdgeInsets.all(16),
    this.emptyMessage = 'Belum ada pesanan',
  });

  @override
  Widget build(BuildContext context) {
    final orders = ordersOverride ?? store.orders;
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long_outlined,
                  size: 46, color: kTextGrey),
              const SizedBox(height: 10),
              Text(emptyMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kTextGrey)),
            ],
          ),
        ),
      );
    }

    return ResponsiveCardList(
      padding: padding,
      itemCount: orders.length,
      minTileWidth: 360,
      itemBuilder: (context, i) {
        final order = orders[i];
        final provider = store.providerById(order.offer.providerId);
        final statusColor = orderStatusColor(order.status);
        final statusText = orderStatusLabel(order.status);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openOrderDetail(context, order),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: provider.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(provider.icon, color: provider.color, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.offer.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${provider.name} • ${order.id}',
                            style: const TextStyle(
                                fontSize: 12, color: kTextGrey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  order.briefSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, color: kTextDark, height: 1.4),
                ),
                const Divider(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _CardMeta(
                        icon: Icons.category_outlined,
                        text: order.offer.category),
                    _CardMeta(
                        icon: Icons.event_outlined,
                        text: 'Estimasi: ${formatDate(order.targetDate)}'),
                    _CardMeta(
                        icon: Icons.payments_outlined,
                        text: order.paymentMethod),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatRupiah(order.totalPaid),
                            style: const TextStyle(
                              fontSize: 15,
                              color: kPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (order.discountAmount > 0)
                            Text(
                              'Hemat ${formatRupiah(order.discountAmount)} (${order.voucherCode})',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green.shade700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _openChat(context, provider.id, order.offer),
                      icon: const Icon(Icons.chat_bubble_outline, size: 17),
                      label: const Text('Chat'),
                    ),
                    if (order.status == OrderStatus.diproses)
                      TextButton.icon(
                        onPressed: () => store.completeOrder(order),
                        icon: const Icon(Icons.check_circle_outline, size: 17),
                        label: const Text('Selesai'),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => _openOrderDetail(context, order),
                        icon: const Icon(Icons.chevron_right, size: 18),
                        label: const Text('Detail'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardMeta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _CardMeta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: kTextGrey),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11.5, color: kTextGrey)),
      ],
    );
  }
}

class _ProviderTab extends StatelessWidget {
  final MarketplaceStore store;
  const _ProviderTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final used = store.usedProviders;
    if (used.isEmpty) {
      return const Center(
        child: Text('Belum ada penyedia yang dipakai',
            style: TextStyle(color: kTextGrey)),
      );
    }

    return ResponsiveCardList(
      padding: const EdgeInsets.all(16),
      itemCount: used.length,
      minTileWidth: 360,
      itemBuilder: (context, i) {
        final u = used[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: cardDecoration(),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: u.provider.color.withValues(alpha: 0.15),
                child: Icon(u.provider.icon, color: u.provider.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.provider.name,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(u.provider.role,
                        style:
                            const TextStyle(fontSize: 12, color: kTextGrey)),
                    const SizedBox(height: 4),
                    Text(
                      '${u.orderCount} pesanan • ${formatRupiah(u.totalSpent)}\n'
                      'Terakhir: ${formatDate(u.lastUsed)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Chat lagi',
                icon: const Icon(Icons.chat_bubble_outline, color: kPrimary),
                onPressed: () => _openChat(context, u.provider.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
