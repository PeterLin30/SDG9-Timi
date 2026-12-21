import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Status pesanan. Sama dengan filter status di halaman Aktivitas.
const String statusMenunggu = 'Menunggu';
const String statusBerlangsung = 'Berlangsung';
const String statusSelesai = 'Selesai';
const String statusDibatalkan = 'Dibatalkan';

/// Format angka menjadi rupiah, contoh: 1200000 -> Rp1.200.000
String formatRupiah(int value) {
  final digits = value.toString();
  final result = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    result.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) result.write('.');
  }
  return 'Rp${result.toString()}';
}

String formatTanggal(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}

/// Data satu pesanan layanan.
class ServiceOrder {
  final String id;
  final String ownerEmail;
  final String serviceName;
  final String provider;

  /// Kategori di halaman layanan: Web, Cyber, Graphic, Digital, Bisnis, Mobile.
  final String category;
  final int price;
  final String businessName;
  final String phone;
  final String requirements;
  final String notes;
  final DateTime deadline;
  final DateTime createdAt;
  final String status;
  final String paymentMethod;
  final String cancelReason;

  const ServiceOrder({
    required this.id,
    required this.ownerEmail,
    required this.serviceName,
    required this.provider,
    required this.category,
    required this.price,
    required this.businessName,
    required this.phone,
    required this.requirements,
    required this.notes,
    required this.deadline,
    required this.createdAt,
    required this.status,
    this.paymentMethod = '',
    this.cancelReason = '',
  });

  /// Kategori layanan -> kategori filter di halaman Aktivitas.
  String get activityCategory {
    switch (category) {
      case 'Web':
        return 'Website';
      case 'Mobile':
        return 'Mobile App';
      case 'Graphic':
        return 'Desain';
      case 'Bisnis':
        return 'Bisnis';
      default:
        return 'Konsultasi';
    }
  }

  ServiceOrder copyWith({String? status, String? cancelReason}) => ServiceOrder(
        id: id,
        ownerEmail: ownerEmail,
        serviceName: serviceName,
        provider: provider,
        category: category,
        price: price,
        businessName: businessName,
        phone: phone,
        requirements: requirements,
        notes: notes,
        deadline: deadline,
        createdAt: createdAt,
        status: status ?? this.status,
        paymentMethod: paymentMethod,
        cancelReason: cancelReason ?? this.cancelReason,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerEmail': ownerEmail,
        'serviceName': serviceName,
        'provider': provider,
        'category': category,
        'price': price,
        'businessName': businessName,
        'phone': phone,
        'requirements': requirements,
        'notes': notes,
        'deadline': deadline.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'paymentMethod': paymentMethod,
        'cancelReason': cancelReason,
      };

  factory ServiceOrder.fromJson(Map<String, dynamic> json) => ServiceOrder(
        id: json['id'] as String? ?? '',
        ownerEmail: json['ownerEmail'] as String? ?? 'demo',
        serviceName: json['serviceName'] as String? ?? '',
        provider: json['provider'] as String? ?? '',
        category: json['category'] as String? ?? '',
        price: json['price'] as int? ?? 0,
        businessName: json['businessName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        requirements: json['requirements'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        deadline: DateTime.tryParse(json['deadline'] as String? ?? '') ??
            DateTime.now(),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        status: json['status'] as String? ?? statusMenunggu,
        paymentMethod: json['paymentMethod'] as String? ?? '',
        cancelReason: json['cancelReason'] as String? ?? '',
      );
}

/// Penyimpanan pesanan (lokal, tanpa backend). Memakai ChangeNotifier supaya
/// halaman Aktivitas otomatis diperbarui saat pesanan baru dibuat.
class OrderStore extends ChangeNotifier {
  OrderStore._();
  static final OrderStore instance = OrderStore._();

  static const String _ordersKey = 'service_orders';

  final List<ServiceOrder> _all = [];

  /// Permintaan pindah tab di HomePage (0 beranda, 1 chat, 2 aktivitas, 3 profil).
  final ValueNotifier<int?> requestedTab = ValueNotifier<int?>(null);

  /// Panggil sekali di main() sebelum runApp.
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_ordersKey);
      if (raw == null || raw.isEmpty) return;
      final list = jsonDecode(raw) as List<dynamic>;
      _all
        ..clear()
        ..addAll(
          list.map((e) => ServiceOrder.fromJson(e as Map<String, dynamic>)),
        );
    } catch (_) {}
  }

  String get _owner => AuthService.instance.currentUser?.email ?? 'demo';

  /// Pesanan milik akun yang sedang login, terbaru di atas.
  List<ServiceOrder> get orders {
    final mine = _all.where((o) => o.ownerEmail == _owner).toList();
    mine.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(mine);
  }

  ServiceOrder? byId(String id) {
    for (final o in _all) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Membuat pesanan baru dengan status "Menunggu".
  Future<ServiceOrder> create({
    required String serviceName,
    required String provider,
    required String category,
    required int price,
    required String businessName,
    required String phone,
    required String requirements,
    required String notes,
    required DateTime deadline,
    required String paymentMethod,
  }) async {
    await Future.delayed(const Duration(seconds: 1)); // simulasi jaringan

    final now = DateTime.now();
    final order = ServiceOrder(
      id: 'MH-${now.millisecondsSinceEpoch.toString().substring(5)}',
      ownerEmail: _owner,
      serviceName: serviceName,
      provider: provider,
      category: category,
      price: price,
      businessName: businessName.trim(),
      phone: phone.trim(),
      requirements: requirements.trim(),
      notes: notes.trim(),
      deadline: deadline,
      createdAt: now,
      status: statusMenunggu,
      paymentMethod: paymentMethod,
    );

    _all.add(order);
    await _persist();
    notifyListeners();
    return order;
  }

  /// Membatalkan pesanan. Hanya pesanan "Menunggu" yang boleh dibatalkan.
  Future<bool> cancel(String id, String reason) async {
    final index = _all.indexWhere((o) => o.id == id);
    if (index == -1) return false;
    if (_all[index].status != statusMenunggu) return false;

    _all[index] = _all[index].copyWith(
      status: statusDibatalkan,
      cancelReason: reason,
    );
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _ordersKey,
        jsonEncode(_all.map((o) => o.toJson()).toList()),
      );
    } catch (_) {}
  }
}
