import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/order_service.dart';

const Color _primary = Color(0xFF397E82);
const Color _light = Color(0xFFE5F7F7);
const Color _background = Color(0xFFF5F7FA);
const Color _dark = Color(0xFF202124);

Color _statusColor(String status) {
  switch (status) {
    case statusMenunggu:
      return Colors.orange;
    case statusBerlangsung:
      return Colors.blue;
    case statusSelesai:
      return Colors.green;
    case statusDibatalkan:
      return Colors.red;
    default:
      return Colors.grey;
  }
}

Widget _card({required Widget child}) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );

// =====================================================
// FORM PEMESANAN
// =====================================================

class OrderFormPage extends StatefulWidget {
  final String serviceName;
  final String provider;
  final String category;
  final int price;
  final IconData icon;

  const OrderFormPage({
    super.key,
    required this.serviceName,
    required this.provider,
    required this.category,
    required this.price,
    required this.icon,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _businessController = TextEditingController();
  final _phoneController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _notesController = TextEditingController();
  final _deadlineController = TextEditingController();

  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    // Isi otomatis dari akun yang login (jika ada).
    final user = AuthService.instance.currentUser;
    if (user != null) {
      _businessController.text = user.name;
      _phoneController.text = user.phone;
    }
  }

  @override
  void dispose() {
    _businessController.dispose();
    _phoneController.dispose();
    _requirementsController.dispose();
    _notesController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 7)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Pilih tenggat pengerjaan',
    );
    if (picked == null) return;
    setState(() {
      _deadline = picked;
      _deadlineController.text = formatTanggal(picked);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    // Lanjut ke pemilihan metode pembayaran. Pesanan baru dibuat setelah
    // pembayaran dikonfirmasi; halaman pembayaran mengembalikan id pesanan.
    final orderId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => OrderPaymentPage(
          serviceName: widget.serviceName,
          provider: widget.provider,
          category: widget.category,
          price: widget.price,
          icon: widget.icon,
          businessName: _businessController.text,
          phone: _phoneController.text,
          requirements: _requirementsController.text,
          notes: _notesController.text,
          deadline: _deadline!,
        ),
      ),
    );
    if (!mounted || orderId == null) return;

    // Ganti form dengan halaman berhasil, sehingga tombol kembali
    // langsung menuju daftar layanan.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => OrderSuccessPage(orderId: orderId)),
    );
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Pesan Layanan')),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total biaya',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    Text(
                      formatRupiah(widget.price),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Lanjut ke Pembayaran'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Ringkasan layanan yang dipesan
            _card(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _light,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, color: _primary, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.serviceName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.provider,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatRupiah(widget.price),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Data pemesan
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data pemesan',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _businessController,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(
                      'Nama usaha / pemesan',
                      hint: 'Contoh: Toko Berkah Jaya',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Nama usaha wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(
                      'Nomor telepon / WhatsApp',
                      hint: 'Contoh: 081234567890',
                    ),
                    validator: (v) {
                      final value = (v ?? '').trim();
                      if (value.isEmpty) return 'Nomor telepon wajib diisi';
                      if (!RegExp(r'^[0-9+]{9,15}$').hasMatch(value)) {
                        return 'Nomor telepon tidak valid';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            // Detail kebutuhan
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail kebutuhan',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _requirementsController,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    decoration: _decoration(
                      'Deskripsi kebutuhan',
                      hint: 'Jelaskan layanan yang Anda butuhkan',
                    ),
                    validator: (v) {
                      final value = (v ?? '').trim();
                      if (value.isEmpty) return 'Deskripsi kebutuhan wajib diisi';
                      if (value.length < 10) {
                        return 'Deskripsi minimal 10 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _deadlineController,
                    readOnly: true,
                    onTap: _pickDeadline,
                    decoration: _decoration(
                      'Tenggat pengerjaan',
                      hint: 'Pilih tanggal',
                      suffix: const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: _primary,
                      ),
                    ),
                    validator: (v) {
                      if (_deadline == null) return 'Tenggat wajib dipilih';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: _decoration(
                      'Catatan tambahan (opsional)',
                      hint: 'Contoh: warna brand, referensi desain',
                    ),
                  ),
                ],
              ),
            ),

            // Ringkasan biaya
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan biaya',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  _summaryRow('Harga layanan', formatRupiah(widget.price)),
                  const Divider(height: 22),
                  _summaryRow(
                    'Total',
                    formatRupiah(widget.price),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: bold ? _dark : Colors.black54,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: bold ? _primary : _dark,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// METODE PEMBAYARAN
// =====================================================

class _PaymentMethod {
  final String name;
  final String note;
  final IconData icon;

  const _PaymentMethod(this.name, this.note, this.icon);
}

class _PaymentGroup {
  final String title;
  final List<_PaymentMethod> methods;

  const _PaymentGroup(this.title, this.methods);
}

const List<_PaymentGroup> _paymentGroups = [
  _PaymentGroup('Virtual Account', [
    _PaymentMethod(
      'BCA Virtual Account',
      'Dicek otomatis',
      Icons.account_balance_rounded,
    ),
    _PaymentMethod(
      'Mandiri Virtual Account',
      'Dicek otomatis',
      Icons.account_balance_rounded,
    ),
    _PaymentMethod(
      'BNI Virtual Account',
      'Dicek otomatis',
      Icons.account_balance_rounded,
    ),
  ]),
  _PaymentGroup('E-Wallet', [
    _PaymentMethod('GoPay', 'Bayar lewat aplikasi', Icons.account_balance_wallet_rounded),
    _PaymentMethod('OVO', 'Bayar lewat aplikasi', Icons.account_balance_wallet_rounded),
    _PaymentMethod('DANA', 'Bayar lewat aplikasi', Icons.account_balance_wallet_rounded),
  ]),
  _PaymentGroup('Lainnya', [
    _PaymentMethod('QRIS', 'Scan dengan e-wallet / m-banking', Icons.qr_code_2_rounded),
  ]),
];

class OrderPaymentPage extends StatefulWidget {
  final String serviceName;
  final String provider;
  final String category;
  final int price;
  final IconData icon;
  final String businessName;
  final String phone;
  final String requirements;
  final String notes;
  final DateTime deadline;

  const OrderPaymentPage({
    super.key,
    required this.serviceName,
    required this.provider,
    required this.category,
    required this.price,
    required this.icon,
    required this.businessName,
    required this.phone,
    required this.requirements,
    required this.notes,
    required this.deadline,
  });

  @override
  State<OrderPaymentPage> createState() => _OrderPaymentPageState();
}

class _OrderPaymentPageState extends State<OrderPaymentPage> {
  String? _selected;
  bool _isPaying = false;

  Future<void> _pay() async {
    final method = _selected;
    if (method == null || _isPaying) return;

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
      paymentMethod: method,
    );
    if (!mounted) return;

    NotificationService.instance.showSuccess('Pembayaran berhasil');
    // Kirim id pesanan ke form, yang akan membuka halaman berhasil.
    Navigator.of(context).pop(order.id);
  }

  Widget _methodTile(_PaymentMethod m) {
    final selected = _selected == m.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _isPaying ? null : () => setState(() => _selected = m.name),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? _light : const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? _primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(m.icon, color: _primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      m.note,
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? _primary : Colors.black26,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: bold ? _dark : Colors.black54,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? _primary : _dark,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isPaying, // jangan keluar saat pembayaran diproses
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Pembayaran')),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total bayar',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      Text(
                        formatRupiah(widget.price),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: (_selected == null || _isPaying) ? null : _pay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFB9D3D4),
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isPaying
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Bayar Sekarang'),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Ringkasan pesanan
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _light,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(widget.icon, color: _primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.serviceName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.provider,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _summaryRow('Pemesan', widget.businessName.trim()),
                  _summaryRow('Tenggat', formatTanggal(widget.deadline)),
                  _summaryRow('Total', formatRupiah(widget.price), bold: true),
                ],
              ),
            ),

            // Pilihan metode pembayaran
            for (final group in _paymentGroups)
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final m in group.methods) _methodTile(m),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// HALAMAN PESANAN BERHASIL
// =====================================================

class OrderSuccessPage extends StatelessWidget {
  final String orderId;

  const OrderSuccessPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final order = OrderStore.instance.byId(orderId);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: _light,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: _primary,
                  size: 58,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Pembayaran Berhasil',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pembayaran diterima. Pesanan Anda menunggu konfirmasi dari penyedia layanan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 24),
              if (order != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      _row('Nomor pesanan', order.id),
                      _row('Layanan', order.serviceName),
                      _row('Penyedia', order.provider),
                      _row('Tenggat', formatTanggal(order.deadline)),
                      if (order.paymentMethod.isNotEmpty)
                        _row('Metode bayar', order.paymentMethod),
                      _row('Total dibayar', formatRupiah(order.price)),
                      _row('Status', order.status),
                    ],
                  ),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    OrderStore.instance.requestedTab.value = 2;
                    Navigator.of(context).popUntil(ModalRoute.withName('/home'));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Lihat di Aktivitas'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primary,
                    side: const BorderSide(color: _primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Kembali ke Layanan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DETAIL PESANAN (dibuka dari halaman Aktivitas)
// =====================================================

class OrderDetailPage extends StatelessWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text(
          'Pesanan yang dibatalkan tidak dapat diaktifkan kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Ya, batalkan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await OrderStore.instance.cancel(orderId);
    if (ok) {
      NotificationService.instance.showError('Pesanan dibatalkan');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: OrderStore.instance,
      builder: (context, _) {
        final order = OrderStore.instance.byId(orderId);

        if (order == null) {
          return Scaffold(
            backgroundColor: _background,
            appBar: AppBar(title: const Text('Detail Pesanan')),
            body: const Center(child: Text('Pesanan tidak ditemukan')),
          );
        }

        final color = _statusColor(order.status);

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: const Text('Detail Pesanan')),
          bottomNavigationBar: order.status == statusMenunggu
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _confirmCancel(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batalkan Pesanan'),
                      ),
                    ),
                  ),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _card(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.serviceName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.id,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi pesanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _info('Penyedia', order.provider),
                    _info('Kategori', order.category),
                    _info('Dipesan pada', formatTanggal(order.createdAt)),
                    _info('Tenggat', formatTanggal(order.deadline)),
                    _info('Total biaya', formatRupiah(order.price)),
                    if (order.paymentMethod.isNotEmpty)
                      _info('Metode pembayaran', order.paymentMethod),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data pemesan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _info('Nama usaha', order.businessName),
                    _info('Telepon', order.phone),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kebutuhan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      order.requirements,
                      style: const TextStyle(height: 1.5, fontSize: 13),
                    ),
                    if (order.notes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Catatan',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.notes,
                        style: const TextStyle(height: 1.5, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
