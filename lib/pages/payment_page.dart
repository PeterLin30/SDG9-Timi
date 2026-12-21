import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/order_service.dart';
import 'order_page.dart';

const Color _primary = Color(0xFF397E82);

/// Halaman pembayaran (simulasi, tanpa payment gateway).
class PaymentPage extends StatefulWidget {
  final String serviceName;
  final String provider;
  final String category;
  final int price;
  final String businessName;
  final String phone;
  final String requirements;
  final String notes;
  final DateTime deadline;

  const PaymentPage({
    super.key,
    required this.serviceName,
    required this.provider,
    required this.category,
    required this.price,
    required this.businessName,
    required this.phone,
    required this.requirements,
    required this.notes,
    required this.deadline,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const List<String> _methods = [
    'GoPay',
    'OVO',
    'DANA',
    'Virtual Account BCA',
    'Virtual Account Mandiri',
    'Virtual Account BNI',
    'QRIS',
  ];

  String? _method;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    // Pilih otomatis metode pembayaran terakhir.
    for (final order in OrderStore.instance.orders) {
      if (_methods.contains(order.paymentMethod)) {
        _method = order.paymentMethod;
        break;
      }
    }
  }

  Future<void> _pay() async {
    setState(() => _isPaying = true);
    final order = await OrderStore.instance.create(
      serviceName: widget.serviceName,
      provider: widget.provider,
      category: widget.category,
      price: widget.price,
      businessName: widget.businessName,
      phone: widget.phone,
      requirements: widget.requirements,
      notes: widget.notes,
      deadline: widget.deadline,
      paymentMethod: _method!,
    );
    if (!mounted) return;

    NotificationService.instance.showSuccess('Pembayaran berhasil (simulasi)');
    // Tutup halaman bayar, lalu ganti form dengan halaman berhasil.
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => OrderSuccessPage(orderId: order.id)),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(color: Colors.black54)),
            ),
            Expanded(flex: 2, child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isPaying,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pembayaran')),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _method == null || _isPaying ? null : _pay,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isPaying
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Bayar ${formatRupiah(widget.price)}'),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Periksa pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _row('Layanan', widget.serviceName),
            _row('Penyedia', widget.provider),
            _row('Pemesan', widget.businessName),
            _row('Telepon', widget.phone),
            _row('Kebutuhan', widget.requirements),
            if (widget.notes.isNotEmpty) _row('Catatan', widget.notes),
            _row('Estimasi selesai', formatTanggal(widget.deadline)),
            _row('Total', formatRupiah(widget.price)),
            const Divider(height: 28),
            const Text(
              'Ketentuan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesanan berstatus Menunggu sampai penyedia mengonfirmasi. '
              'Pembatalan hanya bisa dilakukan saat status Menunggu. '
              'Pengembalian dana pada versi ini masih simulasi.',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            const Divider(height: 28),
            const Text(
              'Metode pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            for (final method in _methods)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(method),
                trailing: Icon(
                  _method == method
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: _primary,
                ),
                onTap:
                    _isPaying ? null : () => setState(() => _method = method),
              ),
            Text(
              'E-Wallet memakai nomor ${widget.phone}. '
              'Pembayaran ini hanya simulasi.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
