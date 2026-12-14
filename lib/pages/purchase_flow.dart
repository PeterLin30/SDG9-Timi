import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'marketplace_data.dart';
import 'order_detail_page.dart';
import 'responsive.dart';
import 'ui_helpers.dart';
import 'user_profile.dart';

/// Membuka alur pemesanan layanan: Konfirmasi Pemesanan (auto-fill profil HP)
/// -> Verifikasi & Pembayaran -> Pembayaran Berhasil.
Future<void> confirmPurchase(BuildContext context, ServiceOffer offer) async {
  await Navigator.of(context).push(
    MaterialPageRoute(
      settings: const RouteSettings(name: '/order-checkout'),
      builder: (_) => OrderCheckoutPage(offer: offer),
    ),
  );
}

class _VoucherOption {
  final String code;
  final String title;
  final int percent;
  final int maxDiscount;
  final int minOrder;
  final String? onlyCategory;

  const _VoucherOption({
    required this.code,
    required this.title,
    required this.percent,
    required this.maxDiscount,
    required this.minOrder,
    this.onlyCategory,
  });

  bool eligibleFor(ServiceOffer offer) {
    if (offer.price < minOrder) return false;
    if (onlyCategory != null && offer.category != onlyCategory) return false;
    return true;
  }

  int discountFor(int price) {
    final raw = (price * percent) ~/ 100;
    return raw > maxDiscount ? maxDiscount : raw;
  }
}

const List<_VoucherOption> _kCheckoutVouchers = [
  _VoucherOption(
    code: 'UMKM20',
    title: 'Promo UMKM 20% (maks Rp150rb)',
    percent: 20,
    maxDiscount: 150000,
    minOrder: 50000,
  ),
  _VoucherOption(
    code: 'HEMAT15',
    title: 'Paket Hemat 15% (maks Rp100rb)',
    percent: 15,
    maxDiscount: 100000,
    minOrder: 30000,
  ),
  _VoucherOption(
    code: 'DESAIN10',
    title: 'Promo Desain 10% (khusus Graphic)',
    percent: 10,
    maxDiscount: 80000,
    minOrder: 25000,
    onlyCategory: 'Graphic',
  ),
  _VoucherOption(
    code: 'MULAI25',
    title: 'Pelanggan Baru 25% (maks Rp200rb)',
    percent: 25,
    maxDiscount: 200000,
    minOrder: 50000,
  ),
];

/// Halaman 1: Konfirmasi Pemesanan Layanan.
/// Data diri & usaha diambil otomatis dari profil perangkat pribadi (HP),
/// dilengkapi rincian cakupan paket, estimasi selesai otomatis, pilihan cepat
/// fokus kebutuhan, serta pilihan voucher tanpa perlu mengetik ulang.
class OrderCheckoutPage extends StatefulWidget {
  final ServiceOffer offer;
  const OrderCheckoutPage({super.key, required this.offer});

  @override
  State<OrderCheckoutPage> createState() => _OrderCheckoutPageState();
}

class _OrderCheckoutPageState extends State<OrderCheckoutPage> {
  final _store = MarketplaceStore.instance;
  final _notesController = TextEditingController();

  late UserProfile _buyerProfile;
  late DateTime _targetDate;
  late Set<String> _selectedFocuses;
  bool _attachBusinessProfile = true;
  bool _showAllDeliverables = true;
  _VoucherOption? _selectedVoucher;

  @override
  void initState() {
    super.initState();
    _buyerProfile = _store.userProfile;
    _targetDate =
        DateTime.now().add(Duration(days: widget.offer.durationDays));
    _selectedFocuses = widget.offer.quickBriefOptions.isNotEmpty
        ? {widget.offer.quickBriefOptions.first}
        : <String>{};
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  int get _discountAmount => _selectedVoucher == null
      ? 0
      : _selectedVoucher!.discountFor(widget.offer.price);

  int get _totalPrice => widget.offer.price - _discountAmount;

  Future<void> _pickCustomTargetDate() async {
    final now = DateTime.now();
    final minDate = now.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      helpText: 'Sesuaikan target selesai pengerjaan',
      initialDate: _targetDate.isBefore(minDate) ? minDate : _targetDate,
      firstDate: minDate,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _openQuickProfileAdjust() async {
    final businessCtrl =
        TextEditingController(text: _buyerProfile.businessName);
    final nameCtrl = TextEditingController(text: _buyerProfile.name);
    final phoneCtrl = TextEditingController(text: _buyerProfile.phone);
    final addressCtrl = TextEditingController(text: _buyerProfile.address);
    bool saveToDevice = true;
    final sheetFormKey = GlobalKey<FormState>();

    final updated = await showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: sheetFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sesuaikan Data Kontak & Usaha',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Data diambil otomatis dari profil perangkat Anda.',
                    style: TextStyle(fontSize: 12.5, color: kTextGrey),
                  ),
                  const SizedBox(height: 16),
                  buildTextField(
                    businessCtrl,
                    'Nama usaha',
                    Icons.storefront_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama usaha tidak boleh kosong'
                        : null,
                  ),
                  buildTextField(
                    nameCtrl,
                    'Nama pemesan',
                    Icons.person_outline,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama pemesan tidak boleh kosong'
                        : null,
                  ),
                  buildTextField(
                    phoneCtrl,
                    'Nomor WhatsApp / Telepon',
                    Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      final digits =
                          (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                      if (digits.length < 9) {
                        return 'Masukkan nomor telepon yang valid';
                      }
                      return null;
                    },
                  ),
                  buildTextField(
                    addressCtrl,
                    'Alamat usaha',
                    Icons.location_on_outlined,
                    lines: 2,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: kPrimary,
                    title: const Text(
                      'Simpan pembaruan ke profil perangkat ini',
                      style: TextStyle(fontSize: 13.5),
                    ),
                    subtitle: const Text(
                      'Supaya pesanan berikutnya langsung memakai data terbaru',
                      style: TextStyle(fontSize: 11.5, color: kTextGrey),
                    ),
                    value: saveToDevice,
                    onChanged: (v) => setSheetState(() => saveToDevice = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimary,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      if (!sheetFormKey.currentState!.validate()) return;
                      final next = _buyerProfile.copyWith(
                        businessName: businessCtrl.text.trim(),
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        address: addressCtrl.text.trim(),
                      );
                      if (saveToDevice) {
                        _store.updateUserProfile(next);
                      }
                      Navigator.pop(sheetCtx, next);
                    },
                    child: const Text('Gunakan Data Ini'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    businessCtrl.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();

    if (updated != null && mounted) {
      setState(() => _buyerProfile = updated);
    }
  }

  void _proceedToPayment() {
    if (!_attachBusinessProfile &&
        _selectedFocuses.isEmpty &&
        _notesController.text.trim().isEmpty) {
      showToast(
        context,
        'Aktifkan lampiran profil usaha atau pilih minimal 1 fokus kebutuhan agar penyedia memahami pesanan Anda',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/order-payment'),
        builder: (_) => OrderPaymentPage(
          offer: widget.offer,
          buyerProfile: _buyerProfile,
          targetDate: _targetDate,
          attachBusinessProfile: _attachBusinessProfile,
          selectedFocuses: _selectedFocuses.toList(),
          notes: _notesController.text.trim(),
          voucherCode: _selectedVoucher?.code,
          discountAmount: _discountAmount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final provider = _store.providerById(offer.providerId);
    final hasChat = _store.hasChatted(provider.id);
    final eligibleVouchers =
        _kCheckoutVouchers.where((v) => v.eligibleFor(offer)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Konfirmasi Pemesanan')),
      body: ResponsiveBody(
        maxWidth: 740,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. Ringkasan paket layanan & cakupan hasil kerja
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: provider.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(provider.icon,
                                  color: provider.color, size: 26),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${offer.category} • ${offer.subCategory}',
                                    style: const TextStyle(
                                        fontSize: 11.5, color: kTextGrey),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    offer.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${provider.name} • ${provider.location}',
                                          style: const TextStyle(
                                              fontSize: 12.5, color: kTextGrey),
                                        ),
                                      ),
                                      if (provider.verified)
                                        const Padding(
                                          padding: EdgeInsets.only(left: 4),
                                          child: Icon(Icons.verified,
                                              size: 14, color: kPrimary),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        formatRupiah(offer.price),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: kPrimary,
                                        ),
                                      ),
                                      Text(
                                        '• Estimasi ${offer.duration} • ${offer.revisions}x revisi',
                                        style: const TextStyle(
                                            fontSize: 12, color: kTextGrey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22),
                        InkWell(
                          onTap: () => setState(
                              () => _showAllDeliverables = !_showAllDeliverables),
                          child: Row(
                            children: [
                              const Icon(Icons.fact_check_outlined,
                                  size: 18, color: Color(0xFF397E82)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Rincian hasil kerja & garansi paket (${offer.includes.length} item)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF245F63),
                                  ),
                                ),
                              ),
                              Icon(
                                _showAllDeliverables
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: const Color(0xFF245F63),
                              ),
                            ],
                          ),
                        ),
                        if (_showAllDeliverables) ...[
                          const SizedBox(height: 10),
                          for (final item in offer.includes)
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
                                            fontSize: 12.5, height: 1.4)),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 6),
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
                                    size: 16, color: Color(0xFF245F63)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    offer.warranty,
                                    style: const TextStyle(
                                        fontSize: 12, height: 1.35),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Identitas Pemesan & Usaha (Otomatis dari Profil HP)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Data Pemesan & Usaha',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF8F8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.smartphone,
                                      size: 13, color: Color(0xFF245F63)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Otomatis dari Profil HP',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF245F63),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Anda tidak perlu mengetik ulang identitas di perangkat pribadi.',
                          style: TextStyle(fontSize: 12, color: kTextGrey),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: kBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.storefront_outlined,
                                      size: 18, color: kPrimary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${_buyerProfile.businessName} • ${_buyerProfile.businessCategory}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _openQuickProfileAdjust,
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      foregroundColor: kPrimary,
                                    ),
                                    child: const Text('Sesuaikan'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_buyerProfile.name} • ${_buyerProfile.phone}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_buyerProfile.email} • ${_buyerProfile.address}',
                                style: const TextStyle(
                                    fontSize: 12, color: kTextGrey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Spesifikasi & Jadwal (Pilihan Cepat, Minim Ketik)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spesifikasi & Jadwal Pengerjaan',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeTrackColor: kPrimary,
                          title: const Text(
                            'Lampirkan ringkasan profil usaha saya',
                            style: TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            _attachBusinessProfile
                                ? '"${_buyerProfile.businessDesc}"'
                                : 'Penyedia hanya menerima pilihan fokus & catatan di bawah',
                            style: const TextStyle(
                                fontSize: 12, color: kTextGrey),
                          ),
                          value: _attachBusinessProfile,
                          onChanged: (val) =>
                              setState(() => _attachBusinessProfile = val),
                        ),
                        if (hasChat)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF8F8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.chat_outlined,
                                      size: 16, color: Color(0xFF245F63)),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Riwayat diskusi chat Anda dengan penyedia otomatis terhubung ke pesanan ini.',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (offer.quickBriefOptions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Pilih cepat fokus kebutuhan (ketuk sesuai kebutuhan):',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final opt in offer.quickBriefOptions)
                                FilterChip(
                                  label: Text(opt,
                                      style: const TextStyle(fontSize: 12.5)),
                                  selected: _selectedFocuses.contains(opt),
                                  selectedColor: kPrimary.withValues(alpha: 0.24),
                                  checkmarkColor: const Color(0xFF245F63),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedFocuses.add(opt);
                                      } else {
                                        _selectedFocuses.remove(opt);
                                      }
                                    });
                                  },
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: kBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.event_available_outlined,
                                  color: kPrimary, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Estimasi Target Selesai (Otomatis)',
                                      style: TextStyle(
                                          fontSize: 12, color: kTextGrey),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${formatDate(_targetDate)} (paket ${offer.duration})',
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: _pickCustomTargetDate,
                                style: TextButton.styleFrom(
                                    foregroundColor: kPrimary),
                                child: const Text('Ubah Tanggal'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Catatan khusus tambahan (opsional)',
                            hintText:
                                'Isi hanya bila ada permintaan spesifik di luar paket standar...',
                            alignLabelWithHint: true,
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Voucher Promo (Pilih 1 Ketuk Tanpa Ketik Kode)
                  if (eligibleVouchers.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.confirmation_number_outlined,
                                  color: kPrimary, size: 20),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Voucher Tersedia (Pilih 1 Ketuk)',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (_selectedVoucher != null)
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _selectedVoucher = null),
                                  child: const Text('Lepas'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final v in eligibleVouchers)
                                ChoiceChip(
                                  label: Text(
                                    '${v.code} • Hemat ${formatRupiah(v.discountFor(offer.price))}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  selected: _selectedVoucher?.code == v.code,
                                  selectedColor: kPrimary.withValues(alpha: 0.24),
                                  onSelected: (sel) => setState(() =>
                                      _selectedVoucher = sel ? v : null),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // 5. Ringkasan Biaya Transparan
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rincian Biaya',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _PriceRow(
                            label: 'Harga paket layanan',
                            value: formatRupiah(offer.price)),
                        const _PriceRow(
                          label: 'Biaya layanan & proteksi escrow MikroHub',
                          value: 'Gratis (Rp0)',
                          valueColor: Color(0xFF245F63),
                        ),
                        if (_discountAmount > 0)
                          _PriceRow(
                            label:
                                'Potongan voucher (${_selectedVoucher!.code})',
                            value: '-${formatRupiah(_discountAmount)}',
                            valueColor: Colors.green,
                          ),
                        const Divider(height: 20),
                        _PriceRow(
                          label: 'Total pembayaran',
                          value: formatRupiah(_totalPrice),
                          bold: true,
                          valueColor: kPrimary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Bar Lanjut ke Pembayaran
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: kBorder)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Total pembayaran',
                              style:
                                  TextStyle(fontSize: 12, color: kTextGrey)),
                          Text(
                            formatRupiah(_totalPrice),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _proceedToPayment,
                        style: FilledButton.styleFrom(
                          backgroundColor: kPrimary,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('Lanjut ke Pembayaran'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodOption {
  final String name;
  final String category;
  final String subtitle;
  final IconData icon;

  const _PaymentMethodOption({
    required this.name,
    required this.category,
    required this.subtitle,
    required this.icon,
  });
}

/// Halaman 2: Verifikasi Akhir & Pembayaran.
/// Menampilkan ringkasan kepastian transaksi lengkap, metode pembayaran terakhir
/// yang otomatis dipilih pada perangkat pribadi, instruksi/referensi pembayaran,
/// serta perlindungan dana rekening bersama MikroHub.
class OrderPaymentPage extends StatefulWidget {
  final ServiceOffer offer;
  final UserProfile buyerProfile;
  final DateTime targetDate;
  final bool attachBusinessProfile;
  final List<String> selectedFocuses;
  final String notes;
  final String? voucherCode;
  final int discountAmount;

  const OrderPaymentPage({
    super.key,
    required this.offer,
    required this.buyerProfile,
    required this.targetDate,
    required this.attachBusinessProfile,
    required this.selectedFocuses,
    required this.notes,
    this.voucherCode,
    this.discountAmount = 0,
  });

  @override
  State<OrderPaymentPage> createState() => _OrderPaymentPageState();
}

class _OrderPaymentPageState extends State<OrderPaymentPage> {
  final _store = MarketplaceStore.instance;
  late String _selectedMethod = _store.lastPaymentMethod;
  bool _processing = false;

  int get _totalPay => widget.offer.price - widget.discountAmount;

  List<_PaymentMethodOption> _methodsForPhone(String phone) => [
        _PaymentMethodOption(
          name: 'GoPay',
          category: 'E-Wallet',
          subtitle: 'Terhubung otomatis ke nomor profil ($phone)',
          icon: Icons.account_balance_wallet_outlined,
        ),
        _PaymentMethodOption(
          name: 'OVO',
          category: 'E-Wallet',
          subtitle: 'Terhubung otomatis ke nomor profil ($phone)',
          icon: Icons.account_balance_wallet_outlined,
        ),
        _PaymentMethodOption(
          name: 'DANA',
          category: 'E-Wallet',
          subtitle: 'Terhubung otomatis ke nomor profil ($phone)',
          icon: Icons.account_balance_wallet_outlined,
        ),
        const _PaymentMethodOption(
          name: 'BCA Virtual Account',
          category: 'Virtual Account',
          subtitle: 'Verifikasi otomatis tanpa unggah bukti transfer',
          icon: Icons.account_balance_outlined,
        ),
        const _PaymentMethodOption(
          name: 'Mandiri Virtual Account',
          category: 'Virtual Account',
          subtitle: 'Verifikasi otomatis tanpa unggah bukti transfer',
          icon: Icons.account_balance_outlined,
        ),
        const _PaymentMethodOption(
          name: 'BNI Virtual Account',
          category: 'Virtual Account',
          subtitle: 'Verifikasi otomatis tanpa unggah bukti transfer',
          icon: Icons.account_balance_outlined,
        ),
        const _PaymentMethodOption(
          name: 'QRIS',
          category: 'QRIS',
          subtitle: 'Scan melalui seluruh aplikasi m-banking & e-wallet',
          icon: Icons.qr_code_2_rounded,
        ),
      ];

  String _referenceFor(String methodName) {
    final digits =
        widget.buyerProfile.phone.replaceAll(RegExp(r'[^0-9]'), '');
    final suffix =
        digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
    if (methodName.contains('BCA')) return '8801 $suffix';
    if (methodName.contains('Mandiri')) return '8902 $suffix';
    if (methodName.contains('BNI')) return '8241 $suffix';
    if (methodName == 'QRIS') {
      return 'QRIS-MH-${DateTime.now().millisecondsSinceEpoch % 1000000}';
    }
    return '${methodName.toUpperCase()}-${widget.buyerProfile.phone}';
  }

  Future<void> _payNow(List<_PaymentMethodOption> methods) async {
    if (_processing) return;
    final chosen = methods.firstWhere(
      (m) => m.name == _selectedMethod,
      orElse: () => methods.first,
    );

    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final order = _store.createDetailedOrder(
      offer: widget.offer,
      targetDate: widget.targetDate,
      buyerName: widget.buyerProfile.name,
      businessName: widget.buyerProfile.businessName,
      businessCategory: widget.buyerProfile.businessCategory,
      buyerPhone: widget.buyerProfile.phone,
      buyerEmail: widget.buyerProfile.email,
      buyerAddress: widget.buyerProfile.address,
      attachedBusinessProfile: widget.attachBusinessProfile,
      selectedFocuses: widget.selectedFocuses,
      notes: widget.notes,
      paymentMethod: chosen.name,
      paymentCategory: chosen.category,
      paymentReference: _referenceFor(chosen.name),
      voucherCode: widget.voucherCode,
      discountAmount: widget.discountAmount,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil dikonfirmasi'),
          backgroundColor: Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
        ),
      );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/order-success'),
        builder: (_) => OrderSuccessPage(order: order),
      ),
      (route) =>
          route.settings.name != '/order-checkout' &&
          route.settings.name != '/order-payment',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _store.providerById(widget.offer.providerId);
    final methods = _methodsForPhone(widget.buyerProfile.phone);
    final chosen = methods.firstWhere(
      (m) => m.name == _selectedMethod,
      orElse: () => methods.first,
    );
    final reference = _referenceFor(chosen.name);

    return PopScope(
      canPop: !_processing,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(title: const Text('Pembayaran')),
        body: ResponsiveBody(
          maxWidth: 740,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // 1. Ringkasan kepastian transaksi lengkap
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor:
                                    provider.color.withValues(alpha: 0.15),
                                child:
                                    Icon(provider.icon, color: provider.color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.offer.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.5),
                                    ),
                                    Text(
                                      '${provider.name} • Respon ${provider.responseTime}',
                                      style: const TextStyle(
                                          fontSize: 12.5, color: kTextGrey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 22),
                          _PriceRow(
                            label: 'Pemesan & Usaha',
                            value:
                                '${widget.buyerProfile.businessName} (${widget.buyerProfile.name})',
                          ),
                          _PriceRow(
                            label: 'Kontak terdaftar',
                            value: widget.buyerProfile.phone,
                          ),
                          _PriceRow(
                            label: 'Estimasi selesai',
                            value:
                                '${formatDate(widget.targetDate)} (${widget.offer.duration})',
                          ),
                          _PriceRow(
                            label: 'Cakupan & Revisi',
                            value:
                                '${widget.offer.includes.length} hasil kerja • ${widget.offer.revisions}x revisi',
                          ),
                          if (widget.selectedFocuses.isNotEmpty)
                            _PriceRow(
                              label: 'Fokus kebutuhan',
                              value: widget.selectedFocuses.join(', '),
                            ),
                          if (widget.notes.isNotEmpty)
                            _PriceRow(
                              label: 'Catatan tambahan',
                              value: widget.notes,
                            ),
                          const Divider(height: 18),
                          _PriceRow(
                            label: 'Harga layanan',
                            value: formatRupiah(widget.offer.price),
                          ),
                          if (widget.discountAmount > 0)
                            _PriceRow(
                              label: 'Diskon (${widget.voucherCode})',
                              value: '-${formatRupiah(widget.discountAmount)}',
                              valueColor: Colors.green.shade700,
                            ),
                          _PriceRow(
                            label: 'Total dibayar',
                            value: formatRupiah(_totalPay),
                            bold: true,
                            valueColor: kPrimary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Kelompok Metode Pembayaran (Pre-selected otomatis)
                    for (final group in [
                      'E-Wallet',
                      'Virtual Account',
                      'QRIS'
                    ]) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    group == 'E-Wallet'
                                        ? 'E-Wallet (Nomor HP Perangkat)'
                                        : group == 'Virtual Account'
                                            ? 'Virtual Account Bank'
                                            : 'QRIS Semua Pembayaran',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (methods
                                    .where((m) => m.category == group)
                                    .any((m) =>
                                        m.name == _store.lastPaymentMethod))
                                  const Text(
                                    'Terakhir dipakai',
                                    style: TextStyle(
                                        fontSize: 11, color: Color(0xFF397E82)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            for (final item
                                in methods.where((m) => m.category == group))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: _processing
                                      ? null
                                      : () => setState(
                                          () => _selectedMethod = item.name),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _selectedMethod == item.name
                                          ? const Color(0xFFEAF8F8)
                                          : const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _selectedMethod == item.name
                                            ? const Color(0xFF397E82)
                                            : kBorder,
                                        width: _selectedMethod == item.name
                                            ? 1.5
                                            : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(item.icon,
                                              color: const Color(0xFF397E82),
                                              size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.subtitle,
                                                style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: kTextGrey),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          _selectedMethod == item.name
                                              ? Icons.check_circle
                                              : Icons.radio_button_unchecked,
                                          color: _selectedMethod == item.name
                                              ? const Color(0xFF397E82)
                                              : kTextGrey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],

                    // 3. Detail Instruksi Pembayaran & Proteksi Dana Escrow
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF8F8),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: kPrimary.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail Pembayaran • ${chosen.name}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF245F63),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  chosen.category == 'Virtual Account'
                                      ? 'Nomor VA: $reference\nPenerima: MikroHub Escrow (${provider.name})'
                                      : chosen.category == 'E-Wallet'
                                          ? 'Akun Terhubung: $reference\nMerchant: MikroHub Official Escrow'
                                          : 'Kode Merchant: $reference\nNMID Resmi MikroHub UMKM Indonesia',
                                  style: const TextStyle(
                                      fontSize: 12.5, height: 1.45),
                                ),
                              ),
                              if (chosen.category == 'Virtual Account')
                                TextButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                        ClipboardData(text: reference));
                                    showToast(
                                        context, 'Nomor VA berhasil disalin');
                                  },
                                  icon: const Icon(Icons.copy, size: 15),
                                  label: const Text('Salin'),
                                ),
                            ],
                          ),
                          const Divider(height: 18),
                          const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.verified_user_outlined,
                                  size: 18, color: Color(0xFF245F63)),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Perlindungan Transaksi MikroHub: Dana Anda disimpan di rekening bersama dan baru dicairkan ke penyedia setelah layanan selesai sesuai ruang lingkup. Gratis pembatalan 100% selama status masih Menunggu konfirmasi penyedia.',
                                  style: TextStyle(fontSize: 12, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Bar Bayar Sekarang
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: kBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Total bayar',
                                style:
                                    TextStyle(fontSize: 12, color: kTextGrey)),
                            Text(
                              formatRupiah(_totalPay),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: kPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed:
                              _processing ? null : () => _payNow(methods),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF397E82),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: _processing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Halaman 3: Bukti Transaksi ("Pembayaran Berhasil").
class OrderSuccessPage extends StatelessWidget {
  final Order order;
  const OrderSuccessPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final store = MarketplaceStore.instance;
    final provider = store.providerById(order.offer.providerId);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 640,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      const SizedBox(height: 16),
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEAF8F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF397E82),
                            size: 50,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Pembayaran Berhasil',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pembayaran telah diamankan di rekening bersama MikroHub. '
                        'Pesanan Anda menunggu konfirmasi dari ${provider.name} '
                        '(estimasi respons ${provider.responseTime}).',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13.5, color: kTextGrey, height: 1.45),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: kBorder),
                        ),
                        child: Column(
                          children: [
                            _PriceRow(
                                label: 'Nomor pesanan',
                                value: order.id,
                                bold: true),
                            _PriceRow(
                                label: 'Waktu transaksi',
                                value: formatDateTime(order.date)),
                            _PriceRow(
                                label: 'Layanan', value: order.offer.title),
                            _PriceRow(
                                label: 'Penyedia', value: provider.name),
                            _PriceRow(
                                label: 'Usaha pemesan',
                                value:
                                    '${order.businessName} (${order.buyerName})'),
                            _PriceRow(
                                label: 'Estimasi selesai',
                                value: formatDate(order.targetDate)),
                            _PriceRow(
                                label: 'Metode bayar',
                                value: order.paymentMethod),
                            _PriceRow(
                                label: 'Referensi',
                                value: order.paymentReference),
                            if (order.discountAmount > 0)
                              _PriceRow(
                                label: 'Diskon (${order.voucherCode})',
                                value: '-${formatRupiah(order.discountAmount)}',
                                valueColor: Colors.green.shade700,
                              ),
                            const Divider(height: 18),
                            _PriceRow(
                              label: 'Total dibayar',
                              value: formatRupiah(order.totalPaid),
                              bold: true,
                              valueColor: kPrimary,
                            ),
                            _PriceRow(
                              label: 'Status awal',
                              value: orderStatusLabel(order.status),
                              valueColor: Colors.orange.shade800,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailPage(order: order),
                          ),
                        ),
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: const Text('Buka Rincian Lengkap Pesanan'),
                        style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF397E82)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      store.navigateToHomeTab(2);
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF397E82),
                      minimumSize: const Size.fromHeight(48),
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
                      foregroundColor: const Color(0xFF397E82),
                      side: const BorderSide(color: Color(0xFF397E82)),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Kembali ke Layanan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: bold ? 14.5 : 13,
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
