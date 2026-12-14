import 'package:flutter/material.dart';

import 'chat_room_page.dart';
import 'marketplace_data.dart';
import 'responsive.dart';
import 'ui_helpers.dart';

Color orderStatusColor(OrderStatus status) => switch (status) {
      OrderStatus.menunggu => Colors.orange.shade800,
      OrderStatus.diproses => Colors.blue.shade700,
      OrderStatus.selesai => Colors.green.shade700,
      OrderStatus.dibatalkan => Colors.red.shade700,
    };

IconData orderStatusIcon(OrderStatus status) => switch (status) {
      OrderStatus.menunggu => Icons.hourglass_top_rounded,
      OrderStatus.diproses => Icons.autorenew_rounded,
      OrderStatus.selesai => Icons.check_circle_rounded,
      OrderStatus.dibatalkan => Icons.cancel_rounded,
    };

/// Halaman Detail Pesanan komprehensif: menampilkan status transaksi,
/// cakupan hasil kerja yang disepakati, garansi, penyedia, data pemesan
/// dari profil perangkat, fokus kebutuhan, rincian pembayaran, serta fitur
/// pembatalan untuk pesanan berstatus Menunggu.
class OrderDetailPage extends StatelessWidget {
  final Order order;
  const OrderDetailPage({super.key, required this.order});

  static const List<String> _cancelReasons = [
    'Ingin menyesuaikan fokus kebutuhan atau paket layanan',
    'Jadwal pengerjaan usaha berubah',
    'Ingin mengganti metode pembayaran atau voucher',
    'Salah memilih layanan',
  ];

  Future<void> _confirmCancel(
    BuildContext context,
    MarketplaceStore store,
  ) async {
    String selectedReason = _cancelReasons.first;
    final customController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Batalkan pesanan ini?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan yang dibatalkan tidak dapat diaktifkan kembali. '
                  'Dana pembayaran di rekening bersama MikroHub akan dikembalikan 100%.',
                  style: TextStyle(fontSize: 13, height: 1.45, color: kTextGrey),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pilih alasan pembatalan:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                for (final reason in _cancelReasons)
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setDialogState(() => selectedReason = reason),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            selectedReason == reason
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            size: 20,
                            color: selectedReason == reason
                                ? kPrimary
                                : kTextGrey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(reason,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                TextField(
                  controller: customController,
                  decoration: InputDecoration(
                    labelText: 'Catatan tambahan (opsional)',
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tidak'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Batalkan'),
            ),
          ],
        ),
      ),
    );

    final extra = customController.text.trim();
    customController.dispose();

    if (confirmed == true && context.mounted) {
      final finalReason =
          extra.isEmpty ? selectedReason : '$selectedReason ($extra)';
      final cancelled = store.cancelOrder(order, reason: finalReason);
      if (cancelled) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                  'Pesanan dibatalkan. Pengembalian dana diproses otomatis.'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = MarketplaceStore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final provider = store.providerById(order.offer.providerId);
          final statusColor = orderStatusColor(order.status);
          final statusText = orderStatusLabel(order.status);

          return ResponsiveBody(
            maxWidth: 760,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Header judul & status pesanan
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.offer.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${order.id} • Dipesan ${formatDateTime(order.date)}',
                                        style: const TextStyle(
                                            fontSize: 12, color: kTextGrey),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 11, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(orderStatusIcon(order.status),
                                          size: 14, color: statusColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        statusText,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _OrderProgressBanner(order: order),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Penyedia layanan + tombol chat
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Penyedia layanan',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      provider.color.withValues(alpha: 0.15),
                                  child: Icon(provider.icon,
                                      color: provider.color),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              provider.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.5),
                                            ),
                                          ),
                                          if (provider.verified)
                                            const Padding(
                                              padding: EdgeInsets.only(left: 4),
                                              child: Icon(Icons.verified,
                                                  size: 15, color: kPrimary),
                                            ),
                                        ],
                                      ),
                                      Text(
                                        '${provider.role} • ${provider.location} • Respon ${provider.responseTime}',
                                        style: const TextStyle(
                                            fontSize: 12, color: kTextGrey),
                                      ),
                                    ],
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ChatRoomPage(
                                        providerId: provider.id,
                                        offer: order.offer,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      size: 16),
                                  label: const Text('Chat'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: kPrimary,
                                    side: const BorderSide(color: kPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Informasi paket, jadwal, cakupan hasil kerja & garansi
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rincian layanan & cakupan hasil kerja',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _InfoRow(
                                label: 'Kategori',
                                value:
                                    '${order.offer.category} • ${order.offer.subCategory}'),
                            _InfoRow(
                                label: 'Durasi paket',
                                value: order.offer.duration),
                            _InfoRow(
                                label: 'Estimasi selesai',
                                value: formatDate(order.targetDate)),
                            _InfoRow(
                                label: 'Hak revisi',
                                value: '${order.offer.revisions}x revisi gratis'),
                            const Divider(height: 22),
                            const Text(
                              'Hasil kerja yang disepakati:',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            for (final item in order.offer.includes)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check_circle,
                                        size: 16, color: kPrimary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(item,
                                          style: const TextStyle(
                                              fontSize: 13, height: 1.4)),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF8F8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.verified_user_outlined,
                                      size: 17, color: Color(0xFF245F63)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      order.offer.warranty,
                                      style: const TextStyle(
                                          fontSize: 12, height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Data pemesan & spesifikasi kebutuhan
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Data pemesan & spesifikasi kebutuhan',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _InfoRow(
                                label: 'Nama usaha',
                                value:
                                    '${order.businessName} (${order.businessCategory})'),
                            _InfoRow(
                                label: 'Pemesan', value: order.buyerName),
                            _InfoRow(
                                label: 'WhatsApp / Telepon',
                                value: order.buyerPhone),
                            _InfoRow(
                                label: 'Alamat usaha',
                                value: order.buyerAddress),
                            if (order.attachedBusinessProfile &&
                                order.businessProfileSnapshot.isNotEmpty) ...[
                              const Divider(height: 20),
                              const Text(
                                'Profil usaha terlampir otomatis:',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: kTextGrey,
                                    fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                order.businessProfileSnapshot,
                                style: const TextStyle(
                                    fontSize: 13, height: 1.45),
                              ),
                            ],
                            if (order.selectedFocuses.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Fokus kebutuhan yang dipilih:',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: kTextGrey,
                                    fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final f in order.selectedFocuses)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: kPrimary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        f,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            if (order.notes.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Catatan tambahan:',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: kTextGrey,
                                    fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(order.notes,
                                  style: const TextStyle(
                                      fontSize: 13.5, height: 1.45)),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Rincian pembayaran
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Informasi pembayaran',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _InfoRow(
                                label: 'Metode pembayaran',
                                value:
                                    '${order.paymentMethod} (${order.paymentCategory})'),
                            _InfoRow(
                                label: 'Referensi transaksi',
                                value: order.paymentReference),
                            _InfoRow(
                                label: 'Harga paket layanan',
                                value: formatRupiah(order.offer.price)),
                            _InfoRow(
                                label: 'Biaya proteksi escrow',
                                value: order.protectionFee == 0
                                    ? 'Gratis (Rp0)'
                                    : formatRupiah(order.protectionFee)),
                            if (order.discountAmount > 0)
                              _InfoRow(
                                label:
                                    'Diskon voucher (${order.voucherCode ?? '-'})',
                                value: '-${formatRupiah(order.discountAmount)}',
                                valueColor: Colors.green.shade700,
                              ),
                            const Divider(height: 20),
                            _InfoRow(
                              label: 'Total dibayar',
                              value: formatRupiah(order.totalPaid),
                              valueColor: kPrimary,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Tombol aksi bawah berdasarkan status pesanan
                if (order.status == OrderStatus.menunggu ||
                    order.status == OrderStatus.diproses)
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: kBorder)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (order.status == OrderStatus.menunggu) ...[
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmCancel(context, store),
                                icon: const Icon(Icons.cancel_outlined,
                                    color: Colors.redAccent),
                                label: const Text(
                                  'Batalkan Pesanan',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  side:
                                      const BorderSide(color: Colors.redAccent),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: TextButton.icon(
                                onPressed: () {
                                  store.confirmOrderProcessing(order);
                                  showToast(context,
                                      'Simulasi: penyedia mengonfirmasi & mulai memproses pesanan');
                                },
                                icon: const Icon(Icons.play_circle_outline,
                                    size: 18),
                                label: const Text(
                                    'Simulasi Demo: Konfirmasi Penyedia (Diproses)'),
                                style: TextButton.styleFrom(
                                    foregroundColor: kTextGrey),
                              ),
                            ),
                          ] else if (order.status == OrderStatus.diproses)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () {
                                  store.completeOrder(order);
                                  showToast(context,
                                      'Pesanan ditandai selesai & dana diteruskan ke penyedia');
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: kPrimary,
                                  minimumSize: const Size.fromHeight(46),
                                ),
                                icon: const Icon(Icons.check_circle_outline),
                                label: const Text(
                                    'Terima Hasil & Tandai Pesanan Selesai'),
                              ),
                            ),
                        ],
                      ),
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

class _OrderProgressBanner extends StatelessWidget {
  final Order order;
  const _OrderProgressBanner({required this.order});

  @override
  Widget build(BuildContext context) {
    if (order.status == OrderStatus.dibatalkan) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: Colors.red.shade700, size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pesanan dibatalkan${order.cancelledAt != null ? ' pada ${formatDate(order.cancelledAt!)}' : ''}.\n'
                'Alasan: ${order.cancelReason ?? 'Dibatalkan oleh pemesan'}. '
                'Dana pembayaran dikembalikan penuh ke metode asal.',
                style: TextStyle(
                    fontSize: 12.5, height: 1.4, color: Colors.red.shade900),
              ),
            ),
          ],
        ),
      );
    }

    final (title, desc, bgColor, iconColor) = switch (order.status) {
      OrderStatus.menunggu => (
          'Menunggu konfirmasi penyedia layanan',
          'Pembayaran Anda aman di rekening bersama MikroHub. Anda masih dapat membatalkan pesanan secara gratis sebelum penyedia memulai pengerjaan.',
          Colors.orange.shade50,
          Colors.orange.shade800,
        ),
      OrderStatus.diproses => (
          'Layanan sedang dikerjakan penyedia',
          'Penyedia telah mengonfirmasi brief usaha Anda. Pantau progres atau diskusikan revisi kapan saja melalui tombol Chat.',
          Colors.blue.shade50,
          Colors.blue.shade700,
        ),
      OrderStatus.selesai => (
          'Pesanan telah selesai',
          'Seluruh hasil kerja telah diserahterimakan. Garansi purnajual tetap berlaku sesuai ketentuan paket layanan.',
          Colors.green.shade50,
          Colors.green.shade700,
        ),
      OrderStatus.dibatalkan => ('', '', Colors.transparent, Colors.red),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: iconColor, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: iconColor)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12, height: 1.4, color: kTextDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: kTextGrey,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: valueColor ?? kTextDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
