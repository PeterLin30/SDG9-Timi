import 'dart:async';

import 'package:flutter/material.dart';

import 'user_profile.dart';

// ===================== MODEL =====================

class PortfolioItem {
  final String title;
  final String description;

  const PortfolioItem({required this.title, required this.description});
}

class ProviderReview {
  final String reviewer;
  final int rating; // 1-5
  final String comment;

  const ProviderReview({
    required this.reviewer,
    required this.rating,
    required this.comment,
  });
}

class ServiceProvider {
  final String id;
  final String name;
  final String role; // salah satu dari kUserRoles
  final String bio;
  final double rating;
  final IconData icon;
  final Color color;
  final String location;
  final int experienceYears;
  final int completedProjects;
  final int reviewCount;
  final String responseTime;
  final bool verified;
  final List<String> skills;
  final List<PortfolioItem> portfolio;
  final List<ProviderReview> reviews;

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.role,
    required this.bio,
    required this.rating,
    required this.icon,
    required this.color,
    required this.location,
    required this.experienceYears,
    required this.completedProjects,
    required this.reviewCount,
    required this.responseTime,
    required this.verified,
    required this.skills,
    required this.portfolio,
    required this.reviews,
  });
}

class ServiceOffer {
  final String id;
  final String providerId;
  final String title;
  final String description;
  final String detailedDescription;
  final String category;
  final String subCategory;
  final String duration;
  final int price; // rupiah
  final int revisions;
  final List<String> tags;
  final List<String> includes;
  final List<String> tools;
  final List<String> suitableFor;
  final List<String> workflowSteps;
  final List<String> clientRequirements;
  final String warranty;
  final List<String> quickBriefOptions;

  const ServiceOffer({
    required this.id,
    required this.providerId,
    required this.title,
    required this.description,
    this.detailedDescription = '',
    required this.category,
    required this.subCategory,
    required this.duration,
    required this.price,
    required this.revisions,
    required this.tags,
    required this.includes,
    required this.tools,
    this.suitableFor = const [],
    this.workflowSteps = const [],
    this.clientRequirements = const [],
    this.warranty =
        'Garansi perbaikan kendala teknis 14 hari setelah serah terima hasil akhir.',
    this.quickBriefOptions = const [],
  });

  /// Lama pengerjaan dalam hari, diambil dari teks seperti "14 hari".
  int get durationDays => int.tryParse(duration.split(' ').first) ?? 7;

  /// Deskripsi lengkap dengan fallback ke deskripsi ringkas bila kosong.
  String get fullDescription =>
      detailedDescription.isNotEmpty ? detailedDescription : description;
}

class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;

  const ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
  });
}

enum OrderStatus { menunggu, diproses, selesai, dibatalkan }

String orderStatusLabel(OrderStatus status) => switch (status) {
      OrderStatus.menunggu => 'Menunggu',
      OrderStatus.diproses => 'Diproses',
      OrderStatus.selesai => 'Selesai',
      OrderStatus.dibatalkan => 'Dibatalkan',
    };

enum QuotationStatus { ditawarkan, diterima, ditolak }

enum ProjectStatus { dikerjakan, review, revisi, selesai }

class ServiceQuotation {
  final String id;
  final ServiceOffer offer;
  final String businessNeed;
  final int proposedPrice;
  final int requestedBudget;
  final String proposedDuration;
  final int revisions;
  final DateTime createdAt;
  QuotationStatus status;

  ServiceQuotation({
    required this.id,
    required this.offer,
    required this.businessNeed,
    required this.proposedPrice,
    required this.requestedBudget,
    required this.proposedDuration,
    required this.revisions,
    required this.createdAt,
    this.status = QuotationStatus.ditawarkan,
  });
}

class ProjectMilestone {
  final String title;
  final String description;
  bool isComplete;
  DateTime? completedAt;

  ProjectMilestone({
    required this.title,
    required this.description,
    this.isComplete = false,
    this.completedAt,
  });
}

class TrackedProject {
  final String id;
  final ServiceQuotation quotation;
  final DateTime startedAt;
  final List<ProjectMilestone> milestones;
  ProjectStatus status;

  TrackedProject({
    required this.id,
    required this.quotation,
    required this.startedAt,
    required this.milestones,
    this.status = ProjectStatus.dikerjakan,
  });
}

class Order {
  final String id;
  final ServiceOffer offer;
  final DateTime date;
  final DateTime targetDate;
  final String buyerName;
  final String businessName;
  final String businessCategory;
  final String buyerPhone;
  final String buyerEmail;
  final String buyerAddress;
  final bool attachedBusinessProfile;
  final String businessProfileSnapshot;
  final List<String> selectedFocuses;
  final String notes;
  final String paymentMethod;
  final String paymentCategory;
  final String paymentReference;
  final String? voucherCode;
  final int discountAmount;
  final int protectionFee;
  final int totalPaid;
  OrderStatus status;
  String? cancelReason;
  DateTime? cancelledAt;

  Order({
    required this.id,
    required this.offer,
    required this.date,
    DateTime? targetDate,
    this.buyerName = 'Nama Pengguna',
    this.businessName = 'Usaha Maju Jaya',
    this.businessCategory = 'Kuliner',
    this.buyerPhone = '081234567890',
    this.buyerEmail = 'nama@email.com',
    this.buyerAddress = 'Medan, Sumatera Utara',
    this.attachedBusinessProfile = true,
    this.businessProfileSnapshot = '',
    this.selectedFocuses = const [],
    this.notes = '',
    this.paymentMethod = 'BCA Virtual Account',
    this.paymentCategory = 'Virtual Account',
    this.paymentReference = '8801 0812 3456 7890',
    this.voucherCode,
    this.discountAmount = 0,
    this.protectionFee = 0,
    int? totalPaid,
    this.status = OrderStatus.menunggu,
    this.cancelReason,
    this.cancelledAt,
  })  : targetDate =
            targetDate ?? date.add(Duration(days: offer.durationDays)),
        totalPaid = totalPaid ?? (offer.price - discountAmount + protectionFee);

  bool get isActive =>
      status == OrderStatus.menunggu || status == OrderStatus.diproses;

  /// Ringkasan kebutuhan singkat untuk ditampilkan di kartu daftar Aktivitas.
  String get briefSummary {
    if (notes.trim().isNotEmpty) return notes.trim();
    if (selectedFocuses.isNotEmpty) {
      return 'Fokus: ${selectedFocuses.join(', ')}';
    }
    if (businessProfileSnapshot.trim().isNotEmpty) {
      return businessProfileSnapshot.trim();
    }
    return offer.description;
  }
}

/// Ringkasan penyedia yang pernah dipakai (dihitung dari riwayat pesanan).
class ProviderUsage {
  final ServiceProvider provider;
  final int orderCount;
  final int totalSpent;
  final DateTime lastUsed;

  const ProviderUsage({
    required this.provider,
    required this.orderCount,
    required this.totalSpent,
    required this.lastUsed,
  });
}

// ===================== HELPER FORMAT =====================

String formatRupiah(int value) {
  final negative = value < 0;
  final s = value.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${negative ? '-' : ''}Rp$buf';
}

String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String formatDate(DateTime t) {
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${t.day} ${bulan[t.month - 1]} ${t.year}';
}

String formatDateTime(DateTime t) => '${formatDate(t)}, ${formatTime(t)} WIB';

/// Waktu singkat untuk daftar chat: jam kalau hari ini, tanggal kalau bukan.
String formatChatTime(DateTime t) {
  final now = DateTime.now();
  final sameDay =
      t.year == now.year && t.month == now.month && t.day == now.day;
  return sameDay ? formatTime(t) : formatDate(t);
}

// ===================== STORE (DATA DUMMY, DI MEMORI) =====================

/// Pengganti backend sementara. Menyimpan profil pengguna di perangkat pribadi,
/// katalog layanan detail, percakapan, serta transaksi pesanan.
class MarketplaceStore extends ChangeNotifier {
  MarketplaceStore._() {
    _seed();
  }
  static final MarketplaceStore instance = MarketplaceStore._();

  /// Profil pribadi & usaha yang tersimpan di perangkat (HP personal use).
  /// Dipakai otomatis saat memesan layanan tanpa harus mengetik ulang.
  UserProfile _userProfile = const UserProfile(
    name: 'Nama Pengguna',
    email: 'nama@email.com',
    phone: '081234567890',
    bio: 'Pemilik usaha kecil yang ingin go digital.',
    role: 'Pelaku UMKM',
    businessName: 'Usaha Maju Jaya',
    businessCategory: 'Kuliner',
    businessDesc:
        'Menjual makanan olahan rumahan dengan penjualan harian di gerai dan pesan antar.',
    address: 'Jl. Setia Budi No. 45, Medan, Sumatera Utara',
  );

  String _lastPaymentMethod = 'GoPay';
  String _lastPaymentCategory = 'E-Wallet';
  int? _pendingHomeTab;

  UserProfile get userProfile => _userProfile;
  String get lastPaymentMethod => _lastPaymentMethod;
  String get lastPaymentCategory => _lastPaymentCategory;
  int? get pendingHomeTab => _pendingHomeTab;

  void updateUserProfile(UserProfile updated) {
    _userProfile = updated;
    notifyListeners();
  }

  /// Meminta HomePage berpindah ke tab tertentu (mis. tab Aktivitas = 2).
  void navigateToHomeTab(int index) {
    _pendingHomeTab = index;
    notifyListeners();
  }

  int? consumePendingHomeTab() {
    final tab = _pendingHomeTab;
    _pendingHomeTab = null;
    return tab;
  }

  final List<String> categories = const [
    'Semua', 'Mobile', 'Web', 'Cyber', 'Graphic', 'Digital', 'Bisnis',
  ];

  /// Kelompok besar untuk menyaring penyedia (sesuai peran penyedia).
  final List<String> providerRoles = const [
    'Developer App',
    'Pengolah Bantuan Bisnis',
    'Penyedia Solusi Digital',
  ];

  /// Kata kunci yang disarankan saat kolom pencarian masih kosong.
  final List<String> searchSuggestions = const [
    'Flutter', 'Toko online', 'Kasir', 'Logo', 'NIB', 'Instagram',
    'Keamanan', 'Modal usaha',
  ];

  final List<ServiceProvider> providers = const [
    ServiceProvider(
      id: 'p1',
      name: 'Rizky Dev Studio',
      role: 'Developer App',
      bio: 'Spesialis aplikasi Flutter untuk operasional toko, kasir, dan pemesanan UMKM dengan antarmuka ramah pengguna awam.',
      rating: 4.8,
      icon: Icons.phone_android,
      color: Color(0xFF42A5F5),
      location: 'Medan',
      experienceYears: 5,
      completedProjects: 38,
      reviewCount: 31,
      responseTime: '< 1 jam',
      verified: true,
      skills: ['Flutter', 'Dart', 'Firebase', 'REST API', 'UI mobile'],
      portfolio: [
        PortfolioItem(
          title: 'Kasir Kedai Kopi Senja',
          description: 'Aplikasi kasir untuk 3 outlet dengan laporan harian.',
        ),
        PortfolioItem(
          title: 'Katalog Batik Deli',
          description: 'Katalog produk dengan pemesanan lewat WhatsApp.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Bu Sari, Kedai Kopi Senja',
          rating: 5,
          comment: 'Pengerjaan rapi dan selesai tepat waktu. Revisi dilayani.',
        ),
        ProviderReview(
          reviewer: 'Pak Andi, Toko Sinar',
          rating: 4,
          comment:
              'Aplikasi mudah dipakai kasir, hanya perlu sedikit penyesuaian tampilan.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'p2',
      name: 'Nadia Web Craft',
      role: 'Developer App',
      bio: 'Membuat website company profile dan toko online responsif yang cepat diakses dari HP pelanggan serta mudah dikelola pemilik usaha.',
      rating: 4.7,
      icon: Icons.language,
      color: Color(0xFF66BB6A),
      location: 'Binjai',
      experienceYears: 4,
      completedProjects: 52,
      reviewCount: 44,
      responseTime: '< 3 jam',
      verified: true,
      skills: ['HTML/CSS', 'JavaScript', 'WordPress', 'Laravel', 'SEO dasar'],
      portfolio: [
        PortfolioItem(
          title: 'Website Bengkel Jaya Motor',
          description:
              'Company profile 5 halaman dengan peta lokasi dan form kontak.',
        ),
        PortfolioItem(
          title: 'Toko Online Oleh-oleh Medan',
          description:
              'Toko online dengan keranjang dan konfirmasi pembayaran manual.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Pak Hendra, Bengkel Jaya Motor',
          rating: 5,
          comment: 'Website tampil bagus di HP dan mudah ditemukan di Google.',
        ),
        ProviderReview(
          reviewer: 'Kak Lina, Oleh-oleh Medan',
          rating: 4,
          comment: 'Komunikasi enak, hanya revisi kedua sedikit terlambat.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'p3',
      name: 'Bina Usaha Konsultan',
      role: 'Pengolah Bantuan Bisnis',
      bio: 'Pendampingan resmi izin usaha, NIB OSS, sertifikasi produk, dan penyusunan dokumen pengajuan modal usaha mikro-kecil.',
      rating: 4.9,
      icon: Icons.account_balance,
      color: Color(0xFF9575CD),
      location: 'Medan',
      experienceYears: 8,
      completedProjects: 120,
      reviewCount: 96,
      responseTime: '< 2 jam',
      verified: true,
      skills: [
        'NIB/OSS',
        'PIRT',
        'Sertifikat halal',
        'Proposal KUR',
        'Laporan keuangan dasar',
      ],
      portfolio: [
        PortfolioItem(
          title: 'Perizinan Usaha Kuliner',
          description: 'NIB dan PIRT untuk 15 usaha makanan rumahan.',
        ),
        PortfolioItem(
          title: 'Pengajuan KUR Toko Kelontong',
          description:
              'Proposal dan dokumen pengajuan modal usaha yang disetujui bank.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Bu Rina, Dapur Rina',
          rating: 5,
          comment:
              'Semua dokumen dibantu sampai NIB terbit. Sangat membantu pemula.',
        ),
        ProviderReview(
          reviewer: 'Pak Budi, Toko Budi Jaya',
          rating: 5,
          comment: 'Proposal KUR tersusun jelas dan pengajuan berjalan lancar.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'p4',
      name: 'Kreasi Pixel',
      role: 'Penyedia Solusi Digital',
      bio: 'Studio desain identitas merek, kemasan siap cetak, dan aset visual promosi agar produk UMKM tampil profesional dan dipercaya pembeli.',
      rating: 4.6,
      icon: Icons.palette,
      color: Color(0xFFFF8A65),
      location: 'Pematangsiantar',
      experienceYears: 3,
      completedProjects: 64,
      reviewCount: 49,
      responseTime: '< 4 jam',
      verified: false,
      skills: ['Logo', 'Branding', 'Desain kemasan', 'Figma', 'Illustrator'],
      portfolio: [
        PortfolioItem(
          title: 'Branding Kopi Nusantara',
          description:
              'Logo, palet warna, dan label kemasan untuk kopi bubuk.',
        ),
        PortfolioItem(
          title: 'Logo Katering Mama Ela',
          description:
              'Logo dan panduan penggunaan merek untuk katering rumahan.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Kak Dewi, Katering Mama Ela',
          rating: 5,
          comment: 'Hasil logo sesuai keinginan dan file lengkap.',
        ),
        ProviderReview(
          reviewer: 'Pak Joko, Kopi Nusantara',
          rating: 4,
          comment: 'Desain bagus, proses revisi cukup cepat.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'p5',
      name: 'Sinyal Digital Marketing',
      role: 'Penyedia Solusi Digital',
      bio: 'Tim pemasaran digital UMKM untuk iklan tertarget, optimasi pencarian Google Bisnis lokal, dan manajemen konten Instagram bulanan.',
      rating: 4.5,
      icon: Icons.campaign,
      color: Color(0xFF5CC8CC),
      location: 'Medan',
      experienceYears: 4,
      completedProjects: 47,
      reviewCount: 35,
      responseTime: '< 2 jam',
      verified: true,
      skills: [
        'Instagram',
        'Meta Ads',
        'SEO lokal',
        'Google Bisnis',
        'Copywriting',
      ],
      portfolio: [
        PortfolioItem(
          title: 'Kelola Instagram Toko Kue',
          description: 'Pengikut naik dari 800 ke 3.200 dalam 3 bulan.',
        ),
        PortfolioItem(
          title: 'Iklan Meta Kedai Mie',
          description:
              'Kampanye 2 minggu dengan laporan jangkauan dan klik.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Kak Mira, Toko Kue Mira',
          rating: 5,
          comment: 'Konten konsisten dan laporan bulanan mudah dipahami.',
        ),
        ProviderReview(
          reviewer: 'Pak Tono, Kedai Mie Tono',
          rating: 4,
          comment:
              'Iklan menghasilkan pesanan baru, jadwal posting kadang bergeser.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'p6',
      name: 'Benteng Siber Nusantara',
      role: 'Penyedia Solusi Digital',
      bio: 'Konsultan keamanan website, pencadangan data pelanggan otomatis, dan pengamanan akun bisnis digital untuk usaha skala mikro dan kecil.',
      rating: 4.7,
      icon: Icons.shield,
      color: Color(0xFF26A69A),
      location: 'Jakarta (online)',
      experienceYears: 6,
      completedProjects: 29,
      reviewCount: 22,
      responseTime: '< 6 jam',
      verified: true,
      skills: [
        'Audit keamanan web',
        'Backup data',
        'Pengamanan akun',
        'Edukasi keamanan',
      ],
      portfolio: [
        PortfolioItem(
          title: 'Audit Website Toko Herbal',
          description: '12 celah ditemukan dan diperbaiki, disertai laporan.',
        ),
        PortfolioItem(
          title: 'Backup Otomatis Klinik Gigi',
          description:
              'Backup harian data pasien ke penyimpanan terenkripsi.',
        ),
      ],
      reviews: [
        ProviderReview(
          reviewer: 'Bu Wati, Toko Herbal',
          rating: 5,
          comment: 'Laporan audit jelas, temuan dijelaskan dengan bahasa awam.',
        ),
        ProviderReview(
          reviewer: 'Drg. Ira, Klinik Senyum',
          rating: 4,
          comment:
              'Backup berjalan baik, pelatihan stafnya singkat tetapi berguna.',
        ),
      ],
    ),
  ];

  final List<ServiceOffer> offers = const [
    ServiceOffer(
      id: 's1',
      providerId: 'p1',
      title: 'Aplikasi Kasir (POS) Sederhana',
      description:
          'Aplikasi kasir Android: katalog produk, transaksi, dan laporan penjualan harian.',
      detailedDescription:
          'Layanan pembuatan aplikasi kasir (Point of Sale) berbasis Android yang dirancang khusus agar mudah dioperasikan oleh pemilik UMKM maupun karyawan kasir tanpa latar belakang teknis. Aplikasi mencakup pencatatan penjualan tunai maupun non-tunai (QRIS/transfer), pengurangan stok otomatis setiap transaksi selesai, serta pengiriman atau pencetakan struk pelanggan.\n\n'
          'Seluruh data transaksi tersimpan aman di cloud sehingga pemilik usaha dapat memantau omzet harian, produk terlaris, dan sisa stok langsung dari HP pribadi kapan saja. Paket ini sudah termasuk penyesuaian identitas toko pada tampilan aplikasi dan struk.',
      category: 'Mobile',
      subCategory: 'Aplikasi Kasir',
      duration: '14 hari',
      price: 2500000,
      revisions: 2,
      tags: ['kasir', 'POS', 'Flutter', 'Android', 'toko'],
      includes: [
        'Katalog produk, foto, harga modal/jual, dan pengingat stok menipis',
        'Pencatatan transaksi cepat, diskon item, dan struk digital WhatsApp/Bluetooth',
        'Rekap laporan omzet harian, mingguan, dan daftar produk terlaris',
        'File instalasi APK siap pakai, akun pemilik usaha, dan panduan video/PDF',
      ],
      tools: ['Flutter', 'Firebase'],
      suitableFor: [
        'Kedai makanan, kafe, dan usaha kuliner harian',
        'Toko kelontong, ritel pakaian, atau oleh-oleh',
        'Usaha yang masih mencatat nota penjualan secara manual di buku',
      ],
      workflowSteps: [
        'Hari 1–2: Konfirmasi struktur kategori produk, metode bayar toko, dan format struk',
        'Hari 3–9: Pengembangan aplikasi kasir Android & sinkronisasi penyimpanan laporan',
        'Hari 10–12: Simulasi transaksi uji coba bersama pemesan & perbaikan revisi',
        'Hari 13–14: Serah terima aplikasi final, input produk contoh, dan sesi panduan singkat',
      ],
      clientRequirements: [
        'Daftar contoh produk/menu beserta kategori dan harga jual (cukup foto atau catatan)',
        'Logo usaha (opsional) serta alamat & kontak toko untuk bagian atas struk',
        'HP atau tablet Android (minimal Android 8.0) untuk pemasangan aplikasi',
      ],
      warranty:
          'Garansi perbaikan bug teknis 30 hari & bantuan kendala pemakaian awal melalui chat.',
      quickBriefOptions: [
        'Cetak struk printer Bluetooth',
        'Kirim struk ke WhatsApp',
        'Stok berkurang otomatis',
        'Laporan laba & omzet harian',
      ],
    ),
    ServiceOffer(
      id: 's2',
      providerId: 'p1',
      title: 'Aplikasi Katalog & Pemesanan',
      description: 'Aplikasi katalog produk dengan pemesanan lewat WhatsApp.',
      detailedDescription:
          'Pembuatan aplikasi katalog produk digital berbasis Android agar pelanggan tetap Anda dapat melihat daftar menu/produk terbaru, memilih varian, menghitung estimasi total belanja, lalu mengirim format pesanan rapi langsung ke WhatsApp admin usaha.\n\n'
          'Pemilik usaha mendapatkan akses panel admin sederhana di dalam aplikasi untuk memperbarui harga, mengganti foto produk, atau menandai stok habis secara mandiri kapan pun tanpa biaya langganan bulanan tambahan.',
      category: 'Mobile',
      subCategory: 'Katalog & Pemesanan',
      duration: '10 hari',
      price: 1800000,
      revisions: 2,
      tags: ['katalog', 'pemesanan', 'WhatsApp', 'Flutter'],
      includes: [
        'Halaman katalog per kategori, pencarian produk, dan halaman detail varian',
        'Keranjang pesanan otomatis yang meneruskan rincian belanja ke WhatsApp toko',
        'Mode pengelolaan produk (tambah, ubah harga, stok habis) khusus pemilik usaha',
        'File APK siap bagikan ke pelanggan beserta panduan pengelolaan katalog',
      ],
      tools: ['Flutter'],
      suitableFor: [
        'Katering rumahan, toko kue pre-order, dan frozen food',
        'Reseller, grosir lokal, dan usaha kerajinan/busana',
        'UMKM yang sering kewalahan membalas tanya-harga satu per satu di WhatsApp',
      ],
      workflowSteps: [
        'Hari 1–2: Penyesuaian warna merek, struktur kategori produk, dan format pesan WA',
        'Hari 3–7: Pembuatan tampilan katalog pelanggan dan halaman kelola produk admin',
        'Hari 8–9: Pengujian alur pemesanan ke nomor WhatsApp usaha & revisi tampilan',
        'Hari 10: Serah terima aplikasi siap pakai dan panduan tambah/ubah produk',
      ],
      clientRequirements: [
        '10–20 foto dan daftar harga produk awal untuk dimasukkan sebagai data pertama',
        'Nomor WhatsApp admin yang akan menerima pesan pesanan pelanggan',
        'Preferensi warna tampilan atau logo usaha (bila sudah ada)',
      ],
      warranty:
          'Garansi perbaikan kendala teknis 21 hari setelah aplikasi diserahterimakan.',
      quickBriefOptions: [
        'Sistem Pre-Order (PO)',
        'Pilihan varian ukuran/rasa',
        'Opsi ambil di toko / kurir',
        'Banner promo di beranda',
      ],
    ),
    ServiceOffer(
      id: 's3',
      providerId: 'p2',
      title: 'Website Company Profile',
      description: 'Website 5 halaman responsif, domain & hosting 1 tahun.',
      detailedDescription:
          'Pembuatan website profil usaha resmi yang rapi, cepat dimuat di layar HP maupun laptop, serta sudah mencakup pendaftaran nama domain (.com / .id sesuai ketersediaan) dan paket hosting aktif selama 1 tahun penuh.\n\n'
          'Website ini dirancang untuk meningkatkan kredibilitas usaha Anda di mata calon pembeli maupun mitra B2B, menampilkan keunggulan produk/jasa, galeri portofolio, peta lokasi Google Maps, tombol penghubung cepat ke WhatsApp, serta pengaturan SEO dasar agar nama usaha mudah ditemukan di pencarian Google.',
      category: 'Web',
      subCategory: 'Company Profile',
      duration: '7 hari',
      price: 1500000,
      revisions: 3,
      tags: ['website', 'company profile', 'domain', 'hosting', 'responsif'],
      includes: [
        '5 halaman lengkap (Beranda, Tentang Usaha, Produk/Layanan, Galeri/Testimoni, Kontak)',
        'Biaya domain (.com / .my.id) dan cloud hosting + sertifikat keamanan SSL 1 tahun',
        'Desain responsif mobile-friendly + tombol mengambang chat WhatsApp & integrasi Maps',
        'Pendaftaran Google Search Console (SEO dasar) & akses admin untuk edit teks/foto',
      ],
      tools: ['WordPress', 'HTML/CSS'],
      suitableFor: [
        'Jasa bengkel, klinik, katering, percetakan, atau distributor lokal',
        'UMKM yang ingin tampak resmi saat mengajukan kerja sama ke instansi/perusahaan',
        'Usaha lokal yang ingin muncul ketika dicari pelanggan di Google',
      ],
      workflowSteps: [
        'Hari 1: Pemilihan nama domain yang tersedia & pengumpulan profil singkat usaha',
        'Hari 2–4: Desain tata letak 5 halaman, penulisan ringkas profil, dan unggah foto',
        'Hari 5–6: Peninjauan draf website online oleh pemesan & pengerjaan hingga 3x revisi',
        'Hari 7: Optimasi kecepatan, aktivasi SEO dasar, dan serah terima akun akses penuh',
      ],
      clientRequirements: [
        '2–3 pilihan nama domain yang diinginkan (mis. usahamajujaya.com)',
        'Foto kegiatan usaha/produk serta informasi jam buka, alamat, dan kontak',
        'Profil singkat usaha (kami bantu rapikan kalimatnya bila belum siap)',
      ],
      warranty:
          'Garansi pemeliharaan teknis & bantuan kendala website 30 hari + domain/hosting aktif 1 tahun.',
      quickBriefOptions: [
        'Tombol chat WhatsApp langsung',
        'Sematkan peta Google Maps',
        'Galeri foto produk & testimoni',
        'Bantu rapikan teks profil usaha',
      ],
    ),
    ServiceOffer(
      id: 's4',
      providerId: 'p3',
      title: 'Pengurusan NIB & Izin Usaha',
      description: 'Pendampingan pembuatan NIB, PIRT, dan sertifikat halal.',
      detailedDescription:
          'Layanan pendampingan lengkap pengurusan legalitas resmi UMKM mulai dari penentuan kode KBLI yang tepat, penerbitan Nomor Induk Berusaha (NIB) melalui sistem OSS berbasis risiko, hingga pendampingan pengajuan SPP-IRT dan Sertifikat Halal jalur reguler/self-declare sesuai kriteria produk.\n\n'
          'Anda tidak perlu bingung menghadapi formulir teknis perizinan: konsultan kami memeriksa kelengkapan berkas dari awal, memandu setiap tahapan verifikasi secara transparan, hingga dokumen izin resmi terbit dalam format PDF siap cetak.',
      category: 'Bisnis',
      subCategory: 'Perizinan',
      duration: '5 hari',
      price: 750000,
      revisions: 1,
      tags: ['NIB', 'PIRT', 'halal', 'izin usaha', 'legalitas'],
      includes: [
        'Konsultasi pemilihan kode bidang usaha (KBLI) yang akurat agar izin tidak tertolak',
        'Pendaftaran akun OSS dan penerbitan dokumen resmi Nomor Induk Berusaha (NIB)',
        'Pendampingan pengisian berkas SPP-IRT dan pendaftaran akun SIHALAL Kemenag',
        'Arsip digital PDF seluruh dokumen legalitas beserta panduan perpanjangan/pembaruan',
      ],
      tools: ['OSS', 'Sistem SIHALAL'],
      suitableFor: [
        'Usaha makanan olahan, minuman kemasan, kue kering, dan bumbu rumahan',
        'UMKM yang membutuhkan NIB & izin resmi untuk masuk ke minimarket atau e-commerce',
        'Pelaku usaha baru yang memerlukan syarat legalitas untuk pengajuan bantuan/KUR',
      ],
      workflowSteps: [
        'Hari 1: Pemeriksaan data KTP, NPWP (bila ada), jenis produk, dan penentuan KBLI',
        'Hari 2: Pembuatan akun OSS & penerbitan dokumen NIB resmi',
        'Hari 3–4: Penyusunan daftar bahan baku, foto proses produksi, dan input PIRT/SIHALAL',
        'Hari 5: Penyerahan seluruh bukti pendaftaran/dokumen terbit & penjelasan tahapan verifikasi',
      ],
      clientRequirements: [
        'Foto KTP pemilik usaha serta email & nomor HP aktif yang belum terdaftar di OSS',
        'Daftar komposisi bahan produk & foto kemasan produk (khusus pengajuan PIRT/Halal)',
        'Data alamat tempat produksi/usaha beserta perkiraan modal usaha mikro',
      ],
      warranty:
          'Jaminan pendampingan perbaikan berkas hingga NIB terbit & pengajuan terverifikasi sistem.',
      quickBriefOptions: [
        'Fokus NIB + PIRT makanan',
        'Sekalian pengajuan Halal',
        'Untuk syarat pengajuan bank/KUR',
        'Belum tahu kode KBLI usaha',
      ],
    ),
    ServiceOffer(
      id: 's5',
      providerId: 'p3',
      title: 'Pendampingan Pengajuan KUR',
      description: 'Bantu susun proposal dan dokumen pengajuan modal usaha.',
      detailedDescription:
          'Layanan penyusunan dokumen kelayakan usaha dan pendampingan administrasi bagi UMKM yang hendak mengajukan Kredit Usaha Rakyat (KUR) atau pembiayaan modal kerja ke perbankan. Banyak pengajuan KUR ditolak bukan karena usahanya tidak jalan, melainkan karena catatan arus kas tidak rapi.\n\n'
          'Konsultan kami membantu merapikan catatan pemasukan-pengeluaran usaha Anda selama 3–6 bulan terakhir menjadi ringkasan laporan keuangan sederhana, menyusun rencana penggunaan dana modal yang realistis, serta memeriksa kelengkapan syarat dokumen bank.',
      category: 'Bisnis',
      subCategory: 'Pendanaan',
      duration: '14 hari',
      price: 1200000,
      revisions: 2,
      tags: ['KUR', 'modal usaha', 'proposal', 'pinjaman', 'bank'],
      includes: [
        'Dokumen proposal usaha lengkap dengan profil, analisis pasar, dan rencana pakai modal',
        'Penyusunan rekap laporan laba-rugi & arus kas sederhana 3–6 bulan terakhir',
        'Simulasi kemampuan cicilan bulanan agar sesuai kapasitas kas usaha',
        'Checklist kelengkapan berkas administrasi bank & sesi simulasi survei usaha',
      ],
      tools: ['Excel', 'Dokumen proposal'],
      suitableFor: [
        'UMKM yang sudah berjalan minimal 6 bulan dan ingin menambah alat atau stok',
        'Pemilik usaha yang catatan keuangannya masih bercampur dengan uang pribadi',
        'Pelaku usaha yang ingin mengajukan KUR bank pemerintah maupun swasta',
      ],
      workflowSteps: [
        'Hari 1–3: Pengumpulan catatan omzet/biaya harian & penentuan target plafon KUR',
        'Hari 4–8: Penyusunan laporan keuangan sederhana dan perhitungan proyeksi arus kas',
        'Hari 9–12: Penulisan proposal pengajuan modal & pengecekan dokumen persyaratan',
        'Hari 13–14: Revisi akhir dokumen (PDF & Excel) + briefing persiapan survei pihak bank',
      ],
      clientRequirements: [
        'Catatan kasar omzet penjualan dan pengeluaran rutin bulanan (foto buku/mutasi rekening)',
        'Rencana penggunaan modal (mis. beli mesin oven, tambah stok barang, renovasi kios)',
        'Informasi bank tujuan & kisaran nominal modal yang ingin diajukan',
      ],
      warranty:
          'Garansi penyesuaian dokumen hingga 2x revisi jika bank meminta tambahan lampiran data.',
      quickBriefOptions: [
        'Rapikan catatan keuangan harian',
        'Modal tambah alat/mesin produksi',
        'Modal tambah stok & cabang',
        'Simulasi cicilan sesuai omzet',
      ],
    ),
    ServiceOffer(
      id: 's6',
      providerId: 'p4',
      title: 'Desain Logo & Branding',
      description: 'Logo, palet warna, dan panduan penggunaan merek.',
      detailedDescription:
          'Paket perancangan identitas visual orisinal agar merek UMKM Anda mudah dikenali, terlihat profesional di media sosial maupun papan nama toko, serta berbeda dari kompetitor. Desainer akan menyajikan 3 alternatif konsep awal berdasarkan karakter usaha dan target pembeli Anda.\n\n'
          'Setelah konsep terpilih disempurnakan, Anda menerima paket file master lengkap beresolusi tinggi (transparan, siap cetak spanduk/stiker, maupun profil medsos) beserta panduan ringkas warna dan tipografi merek.',
      category: 'Graphic',
      subCategory: 'Branding',
      duration: '5 hari',
      price: 600000,
      revisions: 3,
      tags: ['logo', 'branding', 'merek', 'identitas visual'],
      includes: [
        '3 alternatif konsep logo orisinal pada tahap presentasi awal',
        'Penyempurnaan konsep terpilih hingga 3 kali putaran revisi terarah',
        'File master lengkap: AI/EPS/SVG (vektor), PDF cetak, dan PNG latar transparan',
        'Brand mini-guideline: kode palet warna resmi, jenis huruf, dan contoh penerapan',
      ],
      tools: ['Illustrator', 'Figma'],
      suitableFor: [
        'Usaha baru yang belum memiliki identitas logo resmi',
        'UMKM yang ingin memperbarui logo lama agar tampak lebih modern dan rapi',
        'Produk lokal yang membutuhkan file logo tajam untuk dicetak di kemasan & spanduk',
      ],
      workflowSteps: [
        'Hari 1: Penggalian karakter merek, referensi gaya visual, dan warna yang disukai',
        'Hari 2–3: Sketsa & pembuatan 3 konsep logo awal beserta pratinjau mockup',
        'Hari 4: Pemilihan 1 konsep utama & pengerjaan revisi detail warna/bentuk',
        'Hari 5: Ekspor seluruh format file master dan penyerahan panduan penggunaan merek',
      ],
      clientRequirements: [
        'Nama merek/usaha yang sudah pasti beserta slogan singkat (bila ada)',
        'Penjelasan singkat produk yang dijual dan siapa target pembelinya',
        'Contoh gaya logo atau nuansa warna yang disukai / ingin dihindari (opsional)',
      ],
      warranty:
          'Jaminan karya desain orisinal (bukan template instan) & bantuan ekspor ulang ukuran file 14 hari.',
      quickBriefOptions: [
        'Gaya modern & minimalis',
        'Gaya ramah & khas kuliner',
        'Cocok untuk stiker & spanduk',
        'Termasuk foto profil medsos',
      ],
    ),
    ServiceOffer(
      id: 's7',
      providerId: 'p5',
      title: 'Kelola Instagram 1 Bulan',
      description: '12 konten feed, 8 story, dan laporan performa bulanan.',
      detailedDescription:
          'Layanan pengelolaan konten visual dan penulisan caption Instagram bisnis selama 30 hari penuh agar akun usaha Anda tetap aktif, rapi, dan meyakinkan calon pembeli baru tanpa menyita waktu harian Anda mengurus desain.\n\n'
          'Tim kami menyusun kalender topik konten (edukasi produk, katalog harga, promo, dan testimoni), mendesain 12 unggahan feed serta 8 story interaktif sesuai warna merek, menyiapkan riset tagar lokal, hingga menyajikan laporan evaluasi jangkauan di akhir bulan.',
      category: 'Digital',
      subCategory: 'Media Sosial',
      duration: '30 hari',
      price: 1000000,
      revisions: 2,
      tags: ['Instagram', 'konten', 'media sosial', 'feed', 'story'],
      includes: [
        'Perencanaan kalender konten 1 bulan (kombinasi katalog, promo, dan edukasi)',
        'Desain grafis 12 konten Feed (single/carousel ringkas) + 8 konten Story interaktif',
        'Penulisan caption persuasif, ajakan bertindak (CTA), dan riset hashtag lokal',
        ' Penjadwalan unggah teratur serta laporan performa jangkauan & interaksi akhir bulan',
      ],
      tools: ['Canva', 'Meta Business Suite'],
      suitableFor: [
        'Pemilik UMKM yang sibuk mengurus produksi sehingga Instagram jarang diperbarui',
        'Toko kuliner, fashion, salon, atau jasa lokal yang mengandalkan tampilan visual',
        'Usaha yang ingin merapikan tampilan feed Instagram sebelum menjalankan iklan berbayar',
      ],
      workflowSteps: [
        'Hari 1–3: Penyusunan rencana topik konten sebulan & penyerahan foto bahan produk',
        'Hari 4–7: Pembuatan batch desain minggu pertama & persetujuan gaya visual/revisi',
        'Hari 8–28: Desain & penayangan rutin konten Feed dan Story sesuai jadwal terencana',
        'Hari 29–30: Rekapitulasi insight akun bulanan & rekomendasi konten bulan berikutnya',
      ],
      clientRequirements: [
        'Foto atau video mentah produk/kegiatan usaha (bisa diambil dari kamera HP)',
        'Daftar produk unggulan, harga, atau promo yang ingin ditonjolkan bulan ini',
        'Akses kolaborator Meta Business Suite (atau konten dikirim siap unggah ke WA Anda)',
      ],
      warranty:
          'Jaminan ketepatan jumlah konten tayang 100% sesuai jadwal kalender yang disetujui.',
      quickBriefOptions: [
        'Fokus tonjolkan promo & harga',
        'Desain dikirim untuk saya upload',
        'Admin langsung jadwalkan posting',
        'Rapikan bio & sorotan (highlight)',
      ],
    ),
    ServiceOffer(
      id: 's8',
      providerId: 'p1',
      title: 'Aplikasi Reservasi & Booking',
      description:
          'Aplikasi pemesanan jadwal untuk salon, klinik, atau bengkel.',
      detailedDescription:
          'Pembuatan aplikasi mobile pemesanan jadwal layanan (booking slot) untuk usaha jasa yang sering mengalami antrean menumpuk atau jadwal bentrok. Pelanggan dapat memilih jenis layanan, melihat slot jam kosong secara langsung, dan memesan jadwal kedatangan dari HP.\n\n'
          'Pemilik usaha memperoleh tampilan kalender reservasi harian untuk menerima, menjadwal ulang, atau menyelesaikan pesanan, lengkap dengan pengingat jadwal agar risiko pelanggan lupa datang berkurang drastis.',
      category: 'Mobile',
      subCategory: 'Reservasi',
      duration: '21 hari',
      price: 3500000,
      revisions: 2,
      tags: ['reservasi', 'booking', 'jadwal', 'Flutter', 'salon', 'klinik'],
      includes: [
        'Pemilihan paket layanan, staf/cabang (opsional), tanggal, dan jam ketersediaan',
        'Pencegahan jadwal bentrok otomatis & notifikasi pengingat jadwal kedatangan',
        'Dasbor pemilik usaha untuk konfirmasi, batal, dan rekap riwayat kunjungan pelanggan',
        'File APK aplikasi pelanggan & admin beserta panduan pengaturan jam operasional',
      ],
      tools: ['Flutter', 'Firebase'],
      suitableFor: [
        'Barbershop, salon kecantikan, spa, atau studio foto',
        'Bengkel servis berkala, cuci mobil, dan jasa panggilan rumah',
        'Klinik pratama, praktik dokter gigi, atau lembaga kursus privat',
      ],
      workflowSteps: [
        'Hari 1–3: Pemetaan daftar layanan, durasi tiap layanan, dan aturan jam buka-tutup',
        'Hari 4–14: Pengembangan fitur pilih slot jadwal, basis data booking, dan panel admin',
        'Hari 15–18: Uji coba skenario jadwal penuh, pembatalan, pengingat, serta revisi',
        'Hari 19–21: Finalisasi aplikasi, pengisian layanan awal, dan pelatihan pemakaian',
      ],
      clientRequirements: [
        'Daftar layanan jasa beserta estimasi durasi pengerjaan dan tarif masing-masing',
        'Aturan jam operasional harian, hari libur, dan kapasitas layanan per jam',
        'Logo, alamat usaha, serta kontak konfirmasi WhatsApp admin',
      ],
      warranty:
          'Garansi perbaikan bug teknis 30 hari & pendampingan operasional minggu pertama.',
      quickBriefOptions: [
        'Pilih staf / terapis / teknisi',
        'Pengingat jadwal otomatis',
        'Atur kuota slot per jam',
        'Konfirmasi booking ke WhatsApp',
      ],
    ),
    ServiceOffer(
      id: 's9',
      providerId: 'p2',
      title: 'Toko Online (E-commerce)',
      description:
          'Toko online dengan keranjang, ongkir, dan konfirmasi pembayaran.',
      detailedDescription:
          'Pembuatan website toko online mandiri milik usaha Anda sendiri tanpa potongan komisi marketplace per transaksi. Pelanggan dapat memilih produk, memasukkan ke keranjang belanja, melihat estimasi ongkos kirim ke kota tujuan, dan mengunggah bukti pembayaran.\n\n'
          'Dilengkapi halaman panel admin yang mudah dibuka dari HP maupun laptop untuk mengelola katalog produk, mengecek pesanan masuk, memperbarui nomor resi pengiriman, dan mengunduh rekap penjualan.',
      category: 'Web',
      subCategory: 'Toko Online',
      duration: '14 hari',
      price: 3200000,
      revisions: 3,
      tags: ['toko online', 'e-commerce', 'keranjang', 'ongkir', 'website'],
      includes: [
        'Katalog produk multi-kategori, pencarian, varian produk, dan keranjang belanja',
        'Hitung ongkos kirim otomatis antar-kota & halaman konfirmasi pembayaran mudah',
        'Panel admin pengelola pesanan, status pengiriman/resi, stok, dan kupon diskon toko',
        'Domain (.com/.id) + hosting 1 tahun + SSL keamanan & panduan kelola pesanan',
      ],
      tools: ['Laravel', 'JavaScript'],
      suitableFor: [
        'Brand pakaian, oleh-oleh daerah, herbal, atau kerajinan yang mengirim ke luar kota',
        'UMKM yang ingin membangun database pelanggan sendiri tanpa potongan biaya admin tinggi',
        'Toko yang ingin menggabungkan katalog resmi dengan checkout otomatis 24 jam',
      ],
      workflowSteps: [
        'Hari 1–2: Aktivasi domain, struktur kategori toko, asal pengiriman, & rekening tujuan',
        'Hari 3–9: Pembangunan toko online, keranjang belanja, kalkulasi ongkir, & panel admin',
        'Hari 10–12: Simulasi pemesanan penuh dari sisi pembeli hingga admin + revisi tampilan',
        'Hari 13–14: Unggah produk awal, optimasi tampilan mobile, dan serah terima akses penuh',
      ],
      clientRequirements: [
        'Daftar produk awal (foto, nama, berat gram untuk ongkir, harga, dan stok)',
        'Kota/kecamatan asal pengiriman barang serta nomor rekening bank/QRIS toko',
        'Nama domain yang diinginkan serta logo dan kontak layanan pelanggan',
      ],
      warranty:
          'Garansi perbaikan teknis 30 hari & dukungan kendala server/hosting selama masa aktif.',
      quickBriefOptions: [
        'Hitung ongkir kurir otomatis',
        'Konfirmasi bukti bayar + WA',
        'Fitur kode diskon belanja',
        'Varian ukuran & warna produk',
      ],
    ),
    ServiceOffer(
      id: 's10',
      providerId: 'p6',
      title: 'Audit Keamanan Website',
      description:
          'Pemeriksaan celah keamanan website beserta laporan perbaikan.',
      detailedDescription:
          'Pemeriksaan menyeluruh terhadap keamanan website usaha atau toko online Anda guna mencegah peretasan tampilan (deface), penyisipan iklan ilegal/judol, maupun kebocoran data pelanggan. Pengujian dilakukan secara aman tanpa mengganggu operasional website.\n\n'
          'Anda akan mendapatkan laporan audit dalam bahasa yang mudah dipahami pemilik usaha (lengkap dengan tingkat prioritas risiko Tinggi/Sedang/Rendah) disertai panduan teknis langkah demi langkah untuk menutup setiap celah yang ditemukan.',
      category: 'Cyber',
      subCategory: 'Audit Keamanan',
      duration: '7 hari',
      price: 1400000,
      revisions: 1,
      tags: ['keamanan', 'siber', 'audit', 'pentest', 'website', 'celah'],
      includes: [
        'Pemindaian kerentanan halaman login, formulir input, konfigurasi SSL, dan plugin/CMS',
        'Pemeriksaan file mencurigakan/malware tersembunyi pada direktori website',
        'Dokumen laporan temuan lengkap dengan bukti, tingkat risiko, dan solusi perbaikan',
        '1x sesi penjelasan hasil audit & verifikasi ulang (re-test) setelah celah diperbaiki',
      ],
      tools: ['OWASP ZAP', 'Burp Suite'],
      suitableFor: [
        'Pemilik website WordPress atau toko online yang belum pernah dicek keamanannya',
        'Usaha yang pernah mengalami website lambat tidak wajar atau muncul halaman asing',
        'UMKM yang menyimpan data pesanan dan kontak pelanggan di dalam website',
      ],
      workflowSteps: [
        'Hari 1: Konfirmasi kepemilikan domain & penentuan ruang lingkup pengujian aman',
        'Hari 2–4: Pemindaian celah keamanan aplikasi web, plugin, dan konfigurasi server',
        'Hari 5–6: Analisis temuan & penyusunan laporan perbaikan yang mudah dipahami',
        'Hari 7: Presentasi laporan, diskusi langkah perbaikan, & jadwal cek ulang hasil patch',
      ],
      clientRequirements: [
        'Alamat URL website resmi milik usaha sendiri (wajib pemilik/pengelola sah)',
        'Informasi platform yang digunakan (mis. WordPress, Laravel, atau hosting cPanel)',
        'Catatan keluhan keamanan yang pernah dialami sebelumnya (jika ada)',
      ],
      warranty:
          'Termasuk 1x pengecekan ulang gratis dalam 14 hari setelah tim Anda menerapkan perbaikan.',
      quickBriefOptions: [
        'Website WordPress / WooCommerce',
        'Cek indikasi malware / spam',
        'Audit keamanan halaman login',
        'Termasuk sesi konsultasi hasil',
      ],
    ),
    ServiceOffer(
      id: 's11',
      providerId: 'p6',
      title: 'Backup & Pengamanan Data Usaha',
      description: 'Backup otomatis, pengamanan akun, dan pelatihan staf.',
      detailedDescription:
          'Layanan penataan sistem pencadangan (backup) otomatis untuk file pembukuan, database kasir, dan dokumen penting usaha agar bisnis Anda tetap aman walaupun laptop rusak, HP hilang, atau terkena serangan ransomware.\n\n'
          'Selain mengatur backup harian terjadwal ke penyimpanan cloud pribadi usaha Anda, konsultan juga membantu mengaktifkan pengamanan verifikasi dua langkah (2FA) pada akun-akun vital (email usaha, medsos, WhatsApp Bisnis) serta memberi pelatihan singkat kepada staf.',
      category: 'Cyber',
      subCategory: 'Proteksi Data',
      duration: '5 hari',
      price: 900000,
      revisions: 1,
      tags: ['backup', 'data', 'keamanan', 'akun', 'pelatihan'],
      includes: [
        'Konfigurasi backup otomatis terjadwal untuk folder pembukuan/data usaha ke Cloud',
        'Pengaturan verifikasi 2 langkah (2FA) & pemulihan akun email, medsos, dan WA Bisnis',
        'Simulasi uji coba pemulihan data (restore) untuk memastikan cadangan berfungsi',
        '1 sesi pelatihan daring singkat (45 menit) bagi pemilik & staf tentang anti-phishing',
      ],
      tools: ['Google Drive', 'Autentikator 2FA'],
      suitableFor: [
        'UMKM yang menyimpan seluruh rekap keuangan & nota di satu laptop/HP saja',
        'Toko online yang akun Instagram/WhatsApp-nya diakses oleh beberapa admin staf',
        'Klinik, jasa konsultan, atau distributor dengan arsip data pelanggan penting',
      ],
      workflowSteps: [
        'Hari 1: Pemetaan lokasi data penting usaha & daftar akun bisnis yang perlu diamankan',
        'Hari 2–3: Pengaturan sinkronisasi backup otomatis secara remote & uji pemulihan file',
        'Hari 4: Pengamanan berlapis (2FA & kode cadangan darurat) pada akun utama bisnis',
        'Hari 5: Sesi edukasi keamanan praktis bersama staf & penyerahan SOP ringkas',
      ],
      clientRequirements: [
        'Akun Google/Cloud resmi milik pemilik usaha sebagai tempat penyimpanan backup',
        'Daftar perangkat kerja (laptop/HP admin) yang menyimpan file operasional harian',
        'Jadwal 45 menit untuk sesi panduan singkat bersama pemilik/admin toko',
      ],
      warranty:
          'Garansi bantuan pengecekan konfigurasi backup selama 30 hari setelah selesai.',
      quickBriefOptions: [
        'Backup file Excel & pembukuan',
        'Amankan akun IG & WA Bisnis',
        'Atur akses admin karyawan',
        'Sertakan SOP keamanan ringkas',
      ],
    ),
    ServiceOffer(
      id: 's12',
      providerId: 'p4',
      title: 'Desain Kemasan Produk',
      description: 'Desain label dan kemasan siap cetak untuk produk makanan.',
      detailedDescription:
          'Perancangan desain stiker label, standing pouch, maupun kotak kemasan produk UMKM yang menggugah selera, informatif, serta disusun mengikuti tata letak standar label pangan (nama produk, komposisi, berat bersih, kode PIRT/Halal, tanggal kedaluwarsa).\n\n'
          'File akhir diserahkan dalam format siap naik cetak (CMYK + garis potong/bleed) sesuai ukuran percetakan pilihan Anda, ditambah gambar mockup 3D realistis yang langsung bisa dipakai untuk foto katalog online.',
      category: 'Graphic',
      subCategory: 'Kemasan',
      duration: '7 hari',
      price: 800000,
      revisions: 2,
      tags: ['kemasan', 'label', 'packaging', 'cetak', 'makanan'],
      includes: [
        '2 alternatif konsep desain visual kemasan sesuai karakter produk & segmen harga',
        'Penataan informasi wajib label produk (komposisi, netto, izin edar, kontak usaha)',
        'File master siap cetak beresolusi tinggi (PDF Print CMYK, AI/CDR) sesuai ukuran riil',
        'Gambar mockup 3D kemasan tampak depan untuk foto promosi media sosial/katalog',
      ],
      tools: ['Illustrator', 'Photoshop'],
      suitableFor: [
        'Produk camilan, kopi, sambal botol, bumbu, kue, atau minuman kemasan UMKM',
        'Usaha yang ingin menaikkan nilai jual produk agar layak masuk toko oleh-oleh/ritel',
        'Produsen yang sudah punya produk enak namun label kemasannya masih polos',
      ],
      workflowSteps: [
        'Hari 1: Konfirmasi jenis & ukuran dimensi kemasan (cm/mm) serta teks informasi label',
        'Hari 2–4: Pembuatan 2 konsep desain kemasan lengkap dengan pratinjau mockup',
        'Hari 5–6: Revisi warna, tata letak teks, dan pengecekan ketelitian tulisan pada label',
        'Hari 7: Finalisasi file siap cetak percetakan beserta gambar mockup promosi',
      ],
      clientRequirements: [
        'Jenis kemasan (stiker botol, standing pouch, atau box) beserta ukuran panjang x lebar',
        'Teks wajib di kemasan: merek, varian rasa, berat bersih, komposisi, nomor PIRT/Halal',
        'File logo usaha (bila sudah ada) dan foto produk asli bila ingin ditampilkan',
      ],
      warranty:
          'Garansi penyesuaian ukuran garis potong (bleed) gratis dalam 14 hari jika diminta percetakan.',
      quickBriefOptions: [
        'Kemasan Standing Pouch',
        'Stiker botol / toples',
        'Box / kardus makanan',
        'Butuh mockup foto katalog',
      ],
    ),
    ServiceOffer(
      id: 's13',
      providerId: 'p5',
      title: 'Iklan Meta & Google Bisnis',
      description:
          'Pengelolaan iklan 2 minggu dan optimasi profil Google Bisnis.',
      detailedDescription:
          'Paket kombinasi pemasaran lokal untuk mendatangkan calon pembeli di sekitar lokasi usaha Anda: penataan & optimasi halaman Google Business Profile (Google Maps) agar muncul di pencarian lokal, dipadukan dengan pengaturan kampanye iklan Meta Ads (Instagram & Facebook) tertarget selama 14 hari.\n\n'
          'Tim kami menyiapkan penargetan lokasi/radius, minat calon pembeli, materi teks iklan, serta pemantauan performa harian agar anggaran iklan UMKM Anda bekerja efisien mengarahkan klik langsung ke WhatsApp atau kunjungan toko.',
      category: 'Digital',
      subCategory: 'Iklan & SEO',
      duration: '14 hari',
      price: 1300000,
      revisions: 1,
      tags: ['iklan', 'ads', 'SEO lokal', 'Google Bisnis', 'Meta Ads'],
      includes: [
        'Optimasi lengkap Google Bisnis (deskripsi SEO lokal, kategori, jam buka, foto produk)',
        'Riset audiens lokal & penyiapan 2 variasi materi/copywriting kampanye Meta Ads',
        'Pemantauan & optimasi performa iklan aktif selama 14 hari (di luar saldo iklan Meta)',
        'Laporan transparan hasil jangkauan, jumlah klik WhatsApp/rute Maps, & biaya per hasil',
      ],
      tools: ['Meta Ads Manager', 'Google Business Profile'],
      suitableFor: [
        'Restoran, bengkel, laundry, klinik, atau toko fisik yang menargetkan warga sekitar',
        'UMKM yang pernah beriklan pakai tombol Boost Post tapi hasilnya kurang terukur',
        'Usaha baru buka cabang yang butuh cepat dikenal masyarakat di kotanya',
      ],
      workflowSteps: [
        'Hari 1–2: Audit/klaim titik Google Bisnis & penentuan target radius serta promo iklan',
        'Hari 3–4: Optimasi profil Google Maps + pembuatan 2 variasi materi & setting Meta Ads',
        'Hari 5–13: Penayangan iklan 2 minggu dengan evaluasi & optimasi biaya per klik berkala',
        'Hari 14: Penyerahan laporan lengkap performa iklan & panduan merawat ulasan Google',
      ],
      clientRequirements: [
        'Titik alamat lokasi usaha yang akurat, jam operasional, dan foto tampak depan/produk',
        'Penawaran/produk unggulan yang ingin diiklankan serta nomor WhatsApp tujuan klik',
        'Anggaran saldo tayangan iklan Meta terpisah sesuai kemampuan usaha (fleksibel)',
      ],
      warranty:
          'Garansi laporan transparan langsung dari tangkapan data resmi Meta Ads & Google Bisnis.',
      quickBriefOptions: [
        'Arahkan klik iklan ke WhatsApp',
        'Tingkatkan kunjungan lokasi Maps',
        'Target warga dalam kota/radius',
        'Promosi menu / produk unggulan',
      ],
    ),
  ];

  final Map<String, List<ChatMessage>> _messages = {};
  final List<Order> _orders = [];
  final List<ServiceQuotation> _quotations = [];
  final List<TrackedProject> _projects = [];
  final Set<String> _favoriteOfferIds = {};
  int _quotationSequence = 0;
  int _projectSequence = 0;
  int _orderSequence = 2;

  static const List<String> _autoReplies = [
    'Baik, terima kasih sudah menghubungi kami. Boleh ceritakan kebutuhan usahanya?',
    'Siap, untuk layanan ini bisa kami sesuaikan dengan kebutuhan operasional kamu.',
    'Kalau sudah sesuai, silakan lanjut melalui tombol Pesan Layanan ya.',
    'Terima kasih! Kami segera meninjau detail pesanan dan memulai pengerjaan.',
  ];

  // ---------- Lookup ----------

  ServiceProvider providerById(String id) =>
      providers.firstWhere((p) => p.id == id);

  ServiceOffer offerById(String id) => offers.firstWhere((o) => o.id == id);

  List<ServiceOffer> offersByCategory(String category) => category == 'Semua'
      ? offers
      : offers.where((o) => o.category == category).toList();

  /// Sub-kategori yang tersedia pada satu kategori (urutan data).
  List<String> subCategoriesOf(String category) {
    final result = <String>[];
    for (final o in offers) {
      if (o.category == category && !result.contains(o.subCategory)) {
        result.add(o.subCategory);
      }
    }
    return result;
  }

  /// Daftar kota penyedia (tanpa duplikat), untuk filter lokasi.
  List<String> get locations {
    final result = <String>[];
    for (final p in providers) {
      if (!result.contains(p.location)) result.add(p.location);
    }
    return result;
  }

  List<ServiceOffer> offersOfProvider(String providerId) =>
      offers.where((o) => o.providerId == providerId).toList();

  bool isFavorite(String offerId) => _favoriteOfferIds.contains(offerId);

  void toggleFavorite(String offerId) {
    if (!_favoriteOfferIds.add(offerId)) _favoriteOfferIds.remove(offerId);
    notifyListeners();
  }

  List<ServiceQuotation> get quotations => List.unmodifiable(
      _quotations.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  List<TrackedProject> get projects => List.unmodifiable(
      _projects.toList()..sort((a, b) => b.startedAt.compareTo(a.startedAt)));

  ServiceQuotation createQuotation({
    required ServiceOffer offer,
    required String businessNeed,
    required int budget,
  }) {
    _quotationSequence++;
    final quotation = ServiceQuotation(
      id: 'QTN-${_quotationSequence.toString().padLeft(4, '0')}',
      offer: offer,
      businessNeed: businessNeed.trim(),
      proposedPrice: offer.price,
      requestedBudget: budget,
      proposedDuration: offer.duration,
      revisions: offer.revisions,
      createdAt: DateTime.now(),
    );
    _quotations.add(quotation);
    notifyListeners();
    return quotation;
  }

  TrackedProject? acceptQuotation(ServiceQuotation quotation) {
    if (quotation.status != QuotationStatus.ditawarkan) return null;
    quotation.status = QuotationStatus.diterima;
    _projectSequence++;
    final project = TrackedProject(
      id: 'PRJ-${_projectSequence.toString().padLeft(4, '0')}',
      quotation: quotation,
      startedAt: DateTime.now(),
      milestones: [
        ProjectMilestone(
          title: 'Brief dikonfirmasi',
          description: 'Kebutuhan dan ruang lingkup pekerjaan disepakati.',
          isComplete: true,
          completedAt: DateTime.now(),
        ),
        ProjectMilestone(
          title: 'Pengerjaan',
          description: 'Penyedia mulai mengerjakan layanan.',
        ),
        ProjectMilestone(
          title: 'Review hasil',
          description: 'Periksa hasil dan ajukan revisi bila diperlukan.',
        ),
        ProjectMilestone(
          title: 'Proyek selesai',
          description: 'Hasil akhir disetujui dan proyek ditutup.',
        ),
      ],
    );
    _projects.add(project);
    notifyListeners();
    return project;
  }

  void rejectQuotation(ServiceQuotation quotation) {
    if (quotation.status != QuotationStatus.ditawarkan) return;
    quotation.status = QuotationStatus.ditolak;
    notifyListeners();
  }

  void advanceProject(TrackedProject project) {
    if (project.status == ProjectStatus.selesai) return;
    if (project.status == ProjectStatus.revisi) {
      project.status = ProjectStatus.dikerjakan;
    } else if (project.status == ProjectStatus.dikerjakan) {
      project.status = ProjectStatus.review;
      if (project.milestones.length > 1) {
        project.milestones[1].isComplete = true;
        project.milestones[1].completedAt = DateTime.now();
        project.milestones[2].isComplete = true;
        project.milestones[2].completedAt = DateTime.now();
      }
    } else if (project.status == ProjectStatus.review) {
      project.status = ProjectStatus.selesai;
      for (final milestone in project.milestones) {
        milestone.isComplete = true;
        milestone.completedAt ??= DateTime.now();
      }
    }
    notifyListeners();
  }

  void requestRevision(TrackedProject project) {
    if (project.status != ProjectStatus.review) return;
    project.status = ProjectStatus.revisi;
    if (project.milestones.length > 2) {
      project.milestones[2].isComplete = false;
      project.milestones[2].completedAt = null;
    }
    notifyListeners();
  }

  // ---------- Chat ----------

  List<ChatMessage> messagesWith(String providerId) =>
      List.unmodifiable(_messages[providerId] ?? const <ChatMessage>[]);

  /// Mengecek apakah pengguna sudah pernah mengirim pesan ke penyedia.
  bool hasChatted(String providerId) =>
      (_messages[providerId] ?? const <ChatMessage>[]).any((m) => m.isMe);

  /// Id penyedia yang punya percakapan, terbaru di atas.
  List<String> get conversationIds {
    final ids = _messages.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => e.key)
        .toList();
    ids.sort(
        (a, b) => _messages[b]!.last.time.compareTo(_messages[a]!.last.time));
    return ids;
  }

  void sendMessage(String providerId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _add(providerId, trimmed, isMe: true);

    // Simulasi balasan penyedia setelah 1,5 detik.
    Timer(const Duration(milliseconds: 1500), () {
      final replyCount =
          (_messages[providerId] ?? []).where((m) => !m.isMe).length;
      _add(providerId, _autoReplies[replyCount % _autoReplies.length],
          isMe: false);
    });
  }

  void _add(String providerId, String text,
      {required bool isMe, DateTime? time}) {
    _messages.putIfAbsent(providerId, () => []).add(
          ChatMessage(text: text, isMe: isMe, time: time ?? DateTime.now()),
        );
    notifyListeners();
  }

  // ---------- Pesanan ----------

  List<Order> get orders => List.unmodifiable(
      _orders.toList()..sort((a, b) => b.date.compareTo(a.date)));

  bool hasOrdered(String offerId) =>
      _orders.any((o) => o.offer.id == offerId && o.isActive);

  Order? buy(ServiceOffer offer) {
    return createDetailedOrder(
      offer: offer,
      targetDate: DateTime.now().add(Duration(days: offer.durationDays)),
      attachedBusinessProfile: true,
      selectedFocuses: const [],
      notes: '',
      paymentMethod: _lastPaymentMethod,
      paymentCategory: _lastPaymentCategory,
      paymentReference: 'REF-${DateTime.now().millisecondsSinceEpoch % 1000000}',
    );
  }

  /// Membuat pesanan baru lengkap dengan profil perangkat, spesifikasi,
  /// voucher, dan detail pembayaran.
  Order createDetailedOrder({
    required ServiceOffer offer,
    required DateTime targetDate,
    String? buyerName,
    String? businessName,
    String? businessCategory,
    String? buyerPhone,
    String? buyerEmail,
    String? buyerAddress,
    required bool attachedBusinessProfile,
    required List<String> selectedFocuses,
    required String notes,
    required String paymentMethod,
    required String paymentCategory,
    required String paymentReference,
    String? voucherCode,
    int discountAmount = 0,
    int protectionFee = 0,
  }) {
    _orderSequence++;
    _lastPaymentMethod = paymentMethod;
    _lastPaymentCategory = paymentCategory;

    final resolvedBusinessName =
        (businessName ?? _userProfile.businessName).trim();
    final resolvedCategory =
        (businessCategory ?? _userProfile.businessCategory).trim();
    final snapshot = attachedBusinessProfile
        ? '$resolvedBusinessName ($resolvedCategory) — ${_userProfile.businessDesc}'
        : '';

    final now = DateTime.now();
    final order = Order(
      id: 'ORD-${_orderSequence.toString().padLeft(4, '0')}',
      offer: offer,
      date: now,
      targetDate: targetDate,
      buyerName: (buyerName ?? _userProfile.name).trim(),
      businessName: resolvedBusinessName,
      businessCategory: resolvedCategory,
      buyerPhone: (buyerPhone ?? _userProfile.phone).trim(),
      buyerEmail: (buyerEmail ?? _userProfile.email).trim(),
      buyerAddress: (buyerAddress ?? _userProfile.address).trim(),
      attachedBusinessProfile: attachedBusinessProfile,
      businessProfileSnapshot: snapshot,
      selectedFocuses: List.unmodifiable(selectedFocuses),
      notes: notes.trim(),
      paymentMethod: paymentMethod,
      paymentCategory: paymentCategory,
      paymentReference: paymentReference,
      voucherCode: voucherCode,
      discountAmount: discountAmount,
      protectionFee: protectionFee,
      status: OrderStatus.menunggu,
    );
    _orders.add(order);
    _add(
      offer.providerId,
      'Pesanan baru ${order.id} untuk "${offer.title}" telah dibayar via '
      '$paymentMethod (${formatRupiah(order.totalPaid)}). Menunggu konfirmasi pengerjaan.',
      isMe: true,
      time: now,
    );
    notifyListeners();
    return order;
  }

  /// Simulasi penyedia mengonfirmasi pesanan sehingga masuk tahap pengerjaan.
  void confirmOrderProcessing(Order order) {
    if (order.status != OrderStatus.menunggu) return;
    order.status = OrderStatus.diproses;
    notifyListeners();
  }

  void completeOrder(Order order) {
    if (order.status == OrderStatus.dibatalkan) return;
    order.status = OrderStatus.selesai;
    notifyListeners();
  }

  /// Membatalkan pesanan yang masih berstatus Menunggu.
  bool cancelOrder(Order order, {String? reason}) {
    if (order.status != OrderStatus.menunggu) return false;
    order.status = OrderStatus.dibatalkan;
    order.cancelReason = (reason == null || reason.trim().isEmpty)
        ? 'Dibatalkan oleh pemesan sebelum pengerjaan dimulai'
        : reason.trim();
    order.cancelledAt = DateTime.now();
    _add(
      order.offer.providerId,
      'Pesanan ${order.id} ("${order.offer.title}") telah dibatalkan. '
      'Alasan: ${order.cancelReason}.',
      isMe: true,
    );
    notifyListeners();
    return true;
  }

  /// Penyedia yang pernah dipakai (pesanan aktif/selesai, tidak termasuk batal).
  List<ProviderUsage> get usedProviders {
    final Map<String, List<Order>> grouped = {};
    for (final o in _orders) {
      if (o.status == OrderStatus.dibatalkan) continue;
      grouped.putIfAbsent(o.offer.providerId, () => []).add(o);
    }
    final result = grouped.entries.map((e) {
      final list = e.value..sort((a, b) => b.date.compareTo(a.date));
      return ProviderUsage(
        provider: providerById(e.key),
        orderCount: list.length,
        totalSpent: list.fold(0, (sum, o) => sum + o.totalPaid),
        lastUsed: list.first.date,
      );
    }).toList();
    result.sort((a, b) => b.lastUsed.compareTo(a.lastUsed));
    return result;
  }

  // ---------- Data awal (riwayat contoh) ----------

  void _seed() {
    final now = DateTime.now();

    // Riwayat chat & pesanan sedang diproses dengan Nadia Web Craft (p2)
    _messages['p2'] = [
      ChatMessage(
        text: 'Halo kak, kami ingin website profil untuk usaha kuliner kami.',
        isMe: true,
        time: now.subtract(const Duration(days: 4, hours: 3)),
      ),
      ChatMessage(
        text: 'Halo! Pesanan ORD-0001 sudah kami terima, saat ini sedang masuk tahap penyusunan 5 halaman utama ya.',
        isMe: false,
        time: now.subtract(const Duration(days: 4, hours: 1)),
      ),
    ];
    _orders.add(Order(
      id: 'ORD-0001',
      offer: offerById('s3'),
      date: now.subtract(const Duration(days: 4)),
      targetDate: now.add(const Duration(days: 3)),
      buyerName: _userProfile.name,
      businessName: _userProfile.businessName,
      businessCategory: _userProfile.businessCategory,
      buyerPhone: _userProfile.phone,
      buyerEmail: _userProfile.email,
      buyerAddress: _userProfile.address,
      attachedBusinessProfile: true,
      businessProfileSnapshot:
          '${_userProfile.businessName} (${_userProfile.businessCategory}) — ${_userProfile.businessDesc}',
      selectedFocuses: const [
        'Tombol chat WhatsApp langsung',
        'Sematkan peta Google Maps',
      ],
      notes: 'Tampilkan menu paket katering harian dan lokasi gerai utama.',
      paymentMethod: 'BCA Virtual Account',
      paymentCategory: 'Virtual Account',
      paymentReference: '8801 0812 3456 7890',
      status: OrderStatus.diproses,
    ));

    // Riwayat contoh pesanan dibatalkan (s7 - Kelola Instagram 1 Bulan)
    _orders.add(Order(
      id: 'ORD-0002',
      offer: offerById('s7'),
      date: now.subtract(const Duration(days: 10)),
      targetDate: now.add(const Duration(days: 20)),
      buyerName: _userProfile.name,
      businessName: _userProfile.businessName,
      businessCategory: _userProfile.businessCategory,
      buyerPhone: _userProfile.phone,
      buyerEmail: _userProfile.email,
      buyerAddress: _userProfile.address,
      attachedBusinessProfile: true,
      businessProfileSnapshot:
          '${_userProfile.businessName} (${_userProfile.businessCategory}) — ${_userProfile.businessDesc}',
      selectedFocuses: const ['Fokus tonjolkan promo & harga'],
      notes: 'Persiapan konten promo akhir bulan.',
      paymentMethod: 'QRIS',
      paymentCategory: 'QRIS',
      paymentReference: 'QRIS-MH-20261204',
      status: OrderStatus.dibatalkan,
      cancelReason: 'Jadwal kampanye promosi diundur ke bulan berikutnya',
      cancelledAt: now.subtract(const Duration(days: 10)),
    ));

    // Riwayat chat & pesanan selesai dengan Kreasi Pixel (p4)
    _messages['p4'] = [
      ChatMessage(
        text: 'Halo kak, saya mau buat logo untuk usaha kuliner saya.',
        isMe: true,
        time: now.subtract(const Duration(days: 21, hours: 2)),
      ),
      ChatMessage(
        text: 'Halo! Bisa, kami kirim contoh portofolio ya.',
        isMe: false,
        time: now.subtract(const Duration(days: 21, hours: 1)),
      ),
      ChatMessage(
        text: 'Logo sudah saya terima, terima kasih banyak!',
        isMe: true,
        time: now.subtract(const Duration(days: 16)),
      ),
    ];
    _orders.add(Order(
      id: 'ORD-0000',
      offer: offerById('s6'),
      date: now.subtract(const Duration(days: 20)),
      targetDate: now.subtract(const Duration(days: 15)),
      buyerName: _userProfile.name,
      businessName: _userProfile.businessName,
      businessCategory: _userProfile.businessCategory,
      buyerPhone: _userProfile.phone,
      buyerEmail: _userProfile.email,
      buyerAddress: _userProfile.address,
      attachedBusinessProfile: true,
      businessProfileSnapshot:
          '${_userProfile.businessName} (${_userProfile.businessCategory}) — ${_userProfile.businessDesc}',
      selectedFocuses: const [
        'Gaya ramah & khas kuliner',
        'Cocok untuk stiker & spanduk',
      ],
      notes: 'Warna dominan hangat agar cocok untuk kemasan makanan rumahan.',
      paymentMethod: 'GoPay',
      paymentCategory: 'E-Wallet',
      paymentReference: 'GOPAY-081234567890',
      status: OrderStatus.selesai,
    ));

    // Percakapan yang belum jadi pesanan dengan Bina Usaha (p3)
    _messages['p3'] = [
      ChatMessage(
        text: 'Selamat siang, apakah bisa bantu urus PIRT?',
        isMe: true,
        time: now.subtract(const Duration(days: 2, hours: 3)),
      ),
      ChatMessage(
        text: 'Siang! Bisa kak, biasanya prosesnya 5 hari kerja.',
        isMe: false,
        time: now.subtract(const Duration(days: 2, hours: 2)),
      ),
    ];
  }
}
