import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'chat_page.dart';
import 'profile_page.dart';
import 'voucher_page.dart';
import 'news_page.dart';
import 'promo_detail_page.dart';
import 'aktivitas.dart';
import 'mobile_services_page.dart';
import 'category_services_page.dart';
import 'notification_page.dart';
import '../services/order_service.dart';
import 'custom_service_request_page.dart' show CustomServiceRequestPage;
import 'main_menu.dart';

const Color primaryColor = Color(0xFF5CC8CC);
const Color lightCyan = Color(0xFFC8F1F3);
const Color textColor = Color(0xFF202124);

class ServiceItem {
  final String title;
  final String description;
  final IconData icon;

  const ServiceItem(this.title, this.description, this.icon);
}

class PromoItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const PromoItem(this.title, this.subtitle, this.icon);
}

class NewsItem {
  final String title;
  final String date;
  final IconData icon;

  const NewsItem(this.title, this.date, this.icon);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    OrderStore.instance.requestedTab.addListener(_onTabRequested);
  }

  @override
  void dispose() {
    OrderStore.instance.requestedTab.removeListener(_onTabRequested);
    super.dispose();
  }

  // Pindah tab jika ada permintaan (mis. setelah pesanan dibuat -> Aktivitas).
  void _onTabRequested() {
    final tab = OrderStore.instance.requestedTab.value;
    if (tab == null) return;
    OrderStore.instance.requestedTab.value = null;
    if (mounted) setState(() => _selectedIndex = tab);
  }

  final List<ServiceItem> _services = const [
    ServiceItem(
      'Mobile',
      'Pembuatan aplikasi mobile untuk kebutuhan bisnis.',
      LucideIcons.smartphone,
    ),
    ServiceItem(
      'Web',
      'Pembuatan website profesional untuk UMKM.',
      LucideIcons.globe,
    ),
    ServiceItem(
      'Cyber',
      'Solusi keamanan dan perlindungan data digital.',
      LucideIcons.shieldCheck,
    ),
    ServiceItem(
      'Graphic',
      'Desain logo, poster, dan kebutuhan visual bisnis.',
      LucideIcons.palette,
    ),
    ServiceItem(
      'Digital',
      'Strategi pemasaran dan promosi secara digital.',
      LucideIcons.megaphone,
    ),
    ServiceItem(
      'Bisnis',
      'Konsultasi dan pengembangan usaha UMKM.',
      LucideIcons.store,
    ),
    ServiceItem(
      'See All',
      'Lihat seluruh layanan yang tersedia.',
      LucideIcons.grid2x2,
    ),
  ];

  final List<PromoItem> _promos = const [
    PromoItem(
      'Promo UMKM',
      'Penawaran menarik untuk usahamu',
      Icons.storefront_rounded,
    ),
    PromoItem(
      'Paket Hemat',
      'Solusi digital lebih terjangkau',
      Icons.local_offer_rounded,
    ),
    PromoItem(
      'Promo Desain',
      'Tingkatkan identitas bisnismu',
      Icons.design_services_rounded,
    ),
  ];

  final List<NewsItem> _news = const [
    NewsItem(
      'Tips Mengembangkan Bisnis UMKM di Era Digital',
      '28 Oktober 2026',
      Icons.trending_up_rounded,
    ),
    NewsItem(
      'Pentingnya Website untuk Bisnis Lokal',
      '25 Oktober 2026',
      Icons.language_rounded,
    ),
    NewsItem(
      'Strategi Branding agar UMKM Lebih Dikenal',
      '22 Oktober 2026',
      Icons.lightbulb_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeContent(),
            const ChatPage(),
            const ActivityPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // =====================================================
  // NAVIGASI HALAMAN LAYANAN
  // =====================================================

  void _openServicePage(BuildContext context, String category) {
    if (category == 'Mobile') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MobileServicesPage()),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryServicesPage(category: category),
      ),
    );
  }

  // =====================================================
  // HOME CONTENT
  // =====================================================

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),

        // COLUMN UTAMA HOME
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= WELCOME =================

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Welcome
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome,',
                        style: TextStyle(fontSize: 19, color: textColor),
                      ),
                      Text(
                        'Pengguna MikroHub',
                        style: TextStyle(
                          fontSize: 18,
                          color: textColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Notification Icon
                const NotificationBell(),
              ],
            ),

            const SizedBox(height: 16),

            // ================= SERVICES =================
            _buildServices(),

            const SizedBox(height: 16),

            // ================= CUSTOM REQUEST =================
            _buildCustomRequestCard(),

            const SizedBox(height: 22),

            // ================= PROMO =================
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Promo'),

                const SizedBox(height: 10),

                _buildPromos(),
              ],
            ),

            const SizedBox(height: 16),

            // ================= VOUCHER =================
            _buildVoucherButton(),

            const SizedBox(height: 22),

            // ================= NEWS =================
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ROW JUDUL NEWS DAN SEE ALL
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'News',
                        style: TextStyle(
                          fontSize: 21,
                          color: textColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NewsPage(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: lightCyan),
                        minimumSize: const Size(0, 34),
                      ),
                      child: const Text(
                        'SEE ALL',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // COLUMN DAFTAR NEWS
                Column(
                  children: _news.map((news) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildNewsCard(news),
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // CUSTOM SERVICE REQUEST
  // =====================================================

  Widget _buildCustomRequestCard() {
    return Material(
      color: lightCyan,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CustomServiceRequestPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.clipboardList,
                  color: Color(0xFF397E82),
                  size: 23,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Butuh Layanan Khusus?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Ajukan kebutuhan jasa sesuai keinginanmu.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF49696B)),
                    ),

                    SizedBox(height: 7),

                    Text(
                      'REQUEST SEKARANG',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF267E83),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: Color(0xFF397E82),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // =====================================================
  // SERVICES
  // =====================================================

  Widget _buildServices() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double itemHeight = 72;
        const double spacing = 8;

        const EdgeInsets contentPadding = EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        );

        final availableWidth = constraints.maxWidth - contentPadding.horizontal;

        final columns = ((availableWidth + spacing) / 68).floor().clamp(
          1,
          _services.length,
        );

        final rows = (_services.length / columns).ceil();

        final containerHeight =
            contentPadding.vertical +
            (rows * itemHeight) +
            ((rows - 1) * spacing);

        return Container(
          width: double.infinity,
          height: containerHeight,
          padding: contentPadding,
          decoration: BoxDecoration(
            color: lightCyan,
            borderRadius: BorderRadius.circular(6),
          ),
          child: GridView.count(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: 0,
            childAspectRatio: (availableWidth / columns) / itemHeight,
            children: _services.map((service) {
              final bool isSeeAll = service.title == 'See All';

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (isSeeAll) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AllServicesPage(
                            services: _services
                                .where((item) => item.title != 'See All')
                                .toList(),
                          ),
                        ),
                      );
                    } else {
                      _openServicePage(context, service.title);
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF616D70),
                        child: Icon(service.icon, size: 23),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        service.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, color: textColor),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // =====================================================
  // PROMO
  // =====================================================

  Widget _buildPromos() {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(right: 4),
        itemCount: _promos.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),

        itemBuilder: (context, index) {
          final promo = _promos[index];

          return SizedBox(
            width: 150,
            child: Material(
              color: lightCyan,
              borderRadius: BorderRadius.circular(6),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PromoDetailPage(
                        title: promo.title,
                        subtitle: promo.subtitle,
                        icon: promo.icon,
                      ),
                    ),
                  );
                },

                // COLUMN DALAM CARD PROMO
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        promo.icon,
                        size: 27,
                        color: const Color(0xFF397E82),
                      ),

                      const Spacer(),

                      Text(
                        promo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        promo.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =====================================================
  // VOUCHER
  // =====================================================

  Widget _buildVoucherButton() {
    return Material(
      color: const Color(0xFF9CE3E7),
      borderRadius: BorderRadius.circular(5),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VoucherPage()),
          );
        },
        child: const SizedBox(
          height: 42,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),

            // ROW VOUCHER
            child: Row(
              children: [
                Icon(Icons.confirmation_number_outlined, size: 23),

                SizedBox(width: 6),

                Expanded(
                  child: Text(
                    'Voucher Coupon',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ),

                Icon(Icons.arrow_circle_right_outlined, size: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // NEWS CARD
  // =====================================================

  Widget _buildNewsCard(NewsItem news) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HomeNewsDetailPage(news: news),
            ),
          );
        },

        // ROW NEWS CARD
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  news.icon,
                  color: const Color(0xFF397E82),
                  size: 30,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      news.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      news.date,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // BOTTOM NAVIGATION
  // =====================================================

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: primaryColor.withValues(alpha: 0.8),
            width: 1.2,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // ROW NAVIGATION
              Row(
                children: [
                  _buildNavItem(0, Icons.home_rounded, 'Home'),

                  _buildNavItem(1, Icons.chat_rounded, 'Pesan'),

                  const SizedBox(width: 60),

                  _buildNavItem(2, Icons.receipt_long_rounded, 'Aktivitas'),

                  _buildNavItem(3, Icons.person_rounded, 'Profil'),
                ],
              ),

              // TOMBOL TENGAH
              Positioned(
                top: -22,
                child: Material(
                  color: const Color(0xFF9CE3E7),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => showMainMenu(context),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // NAV ITEM
  // =====================================================

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool selected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 25,
                color: selected ? primaryColor : const Color(0xFFD2D4D5),
              ),

              const SizedBox(height: 2),

              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: selected ? primaryColor : const Color(0xFF9EA1A3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// DETAIL NEWS
// =====================================================

class HomeNewsDetailPage extends StatelessWidget {
  final NewsItem news;

  const HomeNewsDetailPage({super.key, required this.news});

  String get articleContent {
    switch (news.title) {
      case 'Tips Mengembangkan Bisnis UMKM di Era Digital':
        return 'Perkembangan teknologi digital memberikan '
            'kesempatan bagi pelaku UMKM untuk menjangkau lebih '
            'banyak pelanggan. Pemanfaatan media sosial, pemasaran '
            'digital, dan layanan online dapat membantu bisnis '
            'meningkatkan visibilitasnya.\n\n'
            'Pelaku usaha dapat memulai dengan menentukan target '
            'pasar, membuat konten yang relevan, menjaga kualitas '
            'produk, serta memberikan pelayanan yang baik kepada '
            'pelanggan. Evaluasi secara berkala juga penting untuk '
            'mengetahui strategi yang paling efektif.';

      case 'Pentingnya Website untuk Bisnis Lokal':
        return 'Website dapat menjadi pusat informasi resmi bagi '
            'bisnis lokal. Melalui website, pelanggan dapat '
            'mengenal produk, melihat informasi layanan, serta '
            'menemukan cara menghubungi pemilik usaha.\n\n'
            'Website yang informatif dan mudah digunakan dapat '
            'membantu meningkatkan kepercayaan pelanggan. Pastikan '
            'informasi produk, kontak, harga, dan jam operasional '
            'diperbarui secara berkala.';

      case 'Strategi Branding agar UMKM Lebih Dikenal':
        return 'Branding membantu bisnis memiliki identitas yang '
            'mudah dikenali oleh pelanggan. Identitas tersebut '
            'dapat dibangun melalui nama merek, logo, warna, gaya '
            'komunikasi, dan kualitas pelayanan yang konsisten.\n\n'
            'UMKM sebaiknya memahami karakteristik target pasar '
            'sebelum menentukan strategi branding. Gunakan identitas '
            'yang konsisten pada kemasan, media sosial, dan materi '
            'promosi agar pelanggan lebih mudah mengingat bisnis.';

      default:
        return 'Baca informasi dan tips berikut untuk membantu '
            'mengembangkan bisnis serta memahami peluang di era '
            'digital.\n\n'
            'Sesuaikan strategi dengan kebutuhan usaha, pahami '
            'pelanggan, dan lakukan evaluasi secara berkala agar '
            'pengembangan bisnis dapat berjalan lebih terarah.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Detail Berita'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: lightCyan,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(news.icon, size: 80, color: const Color(0xFF397E82)),
            ),

            const SizedBox(height: 20),

            Text(
              news.date,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 10),

            Text(
              news.title,
              style: const TextStyle(
                color: textColor,
                fontSize: 23,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 12),

            Text(
              articleContent,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.8,
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Kembali ke Beranda'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// ALL SERVICES PAGE
// =====================================================

class AllServicesPage extends StatelessWidget {
  final List<ServiceItem> services;

  const AllServicesPage({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Semua Layanan'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: services.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = services[index];

          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                if (service.title == 'Mobile') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MobileServicesPage(),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CategoryServicesPage(category: service.title),
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: lightCyan,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        service.icon,
                        size: 27,
                        color: const Color(0xFF397E82),
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            service.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
