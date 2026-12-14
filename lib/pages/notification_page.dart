import 'package:flutter/material.dart';

// =====================================================
// MIKROHUB NOTIFICATION CONFIGURATION
// =====================================================

const Color notificationPrimary = Color(0xFF5CC8CC);
const Color notificationLight = Color(0xFFC8F1F3);
const Color notificationBackground = Color(0xFFF7FAFA);
const Color notificationText = Color(0xFF263238);
const Color notificationSecondary = Color(0xFF8A9699);

// =====================================================
// NOTIFICATION MODEL
// =====================================================

class NotificationItem {
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color iconColor;
  final String category;

  bool isRead;

  NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconColor,
    required this.category,
    this.isRead = false,
  });
}

// =====================================================
// NOTIFICATION CENTER
// =====================================================

class NotificationCenter extends ChangeNotifier {
  NotificationCenter._();

  static final NotificationCenter instance = NotificationCenter._();

  final List<NotificationItem> notifications = [
    // VOUCHER
    NotificationItem(
      title: 'Voucher Baru!',
      message:
          'Dapatkan diskon menarik untuk layanan UMKM. '
          'Gunakan voucher yang tersedia sebelum masa '
          'berlakunya habis.',
      time: '5 menit lalu',
      icon: Icons.local_offer_rounded,
      iconColor: Colors.orange,
      category: 'Voucher',
    ),

    NotificationItem(
      title: 'Voucher Diskon 20%',
      message:
          'Nikmati potongan harga 20% untuk penggunaan '
          'layanan digital MikroHub. Segera gunakan voucher '
          'sebelum masa berlaku berakhir.',
      time: '3 jam lalu',
      icon: Icons.confirmation_number_rounded,
      iconColor: Colors.deepPurple,
      category: 'Voucher',
    ),

    // PROMO
    NotificationItem(
      title: 'Promo MikroHub',
      message:
          'Ada penawaran menarik untuk kebutuhan bisnismu. '
          'Jangan lewatkan promo terbaru dari MikroHub.',
      time: '1 jam lalu',
      icon: Icons.campaign_rounded,
      iconColor: notificationPrimary,
      category: 'Promo',
    ),

    NotificationItem(
      title: 'Promo Spesial UMKM',
      message:
          'Dapatkan penawaran spesial untuk membantu '
          'mengembangkan bisnis UMKM melalui layanan MikroHub.',
      time: '5 jam lalu',
      icon: Icons.discount_rounded,
      iconColor: Colors.deepOrange,
      category: 'Promo',
    ),

    // PESANAN
    NotificationItem(
      title: 'Pesanan Berhasil Dibuat',
      message:
          'Pesanan layanan digital kamu berhasil dibuat. '
          'Silakan periksa halaman aktivitas untuk melihat '
          'detail pesanan.',
      time: 'Kemarin',
      icon: Icons.shopping_bag_rounded,
      iconColor: Colors.green,
      category: 'Pesanan',
    ),

    // PEMBAYARAN
    NotificationItem(
      title: 'Pembayaran Berhasil',
      message:
          'Pembayaran transaksi kamu telah berhasil diproses. '
          'Terima kasih telah menggunakan layanan MikroHub.',
      time: 'Kemarin',
      icon: Icons.payments_rounded,
      iconColor: Colors.teal,
      category: 'Pembayaran',
    ),

    // INFORMASI LAYANAN
    NotificationItem(
      title: 'Informasi Layanan',
      message:
          'Temukan berbagai layanan digital terbaru '
          'yang dapat membantu mengembangkan bisnismu.',
      time: 'Kemarin',
      icon: Icons.info_outline_rounded,
      iconColor: Colors.blue,
      category: 'Informasi',
      isRead: true,
    ),

    NotificationItem(
      title: 'Layanan Baru Tersedia',
      message:
          'MikroHub menghadirkan layanan digital terbaru '
          'untuk membantu kebutuhan dan perkembangan bisnis kamu.',
      time: '2 hari lalu',
      icon: Icons.apps_rounded,
      iconColor: Colors.blue,
      category: 'Layanan',
      isRead: true,
    ),

    // ARTIKEL
    NotificationItem(
      title: 'Tips Mengembangkan UMKM',
      message:
          'Pelajari tips sederhana untuk meningkatkan '
          'jangkauan pemasaran bisnis UMKM.',
      time: '2 hari lalu',
      icon: Icons.lightbulb_outline_rounded,
      iconColor: Colors.amber,
      category: 'Artikel',
      isRead: true,
    ),

    NotificationItem(
      title: 'Tips Bisnis Mingguan',
      message:
          'Pelajari strategi pemasaran digital sederhana '
          'untuk meningkatkan jangkauan dan peluang '
          'penjualan bisnismu.',
      time: '3 hari lalu',
      icon: Icons.lightbulb_rounded,
      iconColor: Colors.amber,
      category: 'Artikel',
      isRead: true,
    ),

    // INFORMASI UMUM
    NotificationItem(
      title: 'Selamat Datang di MikroHub!',
      message:
          'Terima kasih telah bergabung dengan MikroHub. '
          'Temukan berbagai layanan digital dan promo '
          'menarik untuk kebutuhan bisnis kamu.',
      time: '4 hari lalu',
      icon: Icons.waving_hand_rounded,
      iconColor: Colors.orange,
      category: 'Informasi',
      isRead: true,
    ),

    NotificationItem(
      title: 'Informasi Pemeliharaan Sistem',
      message:
          'Kami melakukan peningkatan sistem untuk '
          'memberikan pengalaman penggunaan aplikasi '
          'yang lebih baik.',
      time: '5 hari lalu',
      icon: Icons.settings_rounded,
      iconColor: Colors.blueGrey,
      category: 'Informasi',
      isRead: true,
    ),
  ];

  // JUMLAH NOTIFIKASI BELUM DIBACA
  int get unreadCount {
    return notifications.where((item) => !item.isRead).length;
  }

  // TANDAI SATU NOTIFIKASI SUDAH DIBACA
  void markAsRead(NotificationItem item) {
    if (item.isRead) return;

    item.isRead = true;
    notifyListeners();
  }

  // TANDAI SEMUA NOTIFIKASI SUDAH DIBACA
  void markAllAsRead() {
    bool hasChanges = false;

    for (final item in notifications) {
      if (!item.isRead) {
        item.isRead = true;
        hasChanges = true;
      }
    }

    if (hasChanges) {
      notifyListeners();
    }
  }

  // TAMBAH NOTIFIKASI BARU
  void addNotification(NotificationItem item) {
    notifications.insert(0, item);
    notifyListeners();
  }
}

// =====================================================
// NOTIFICATION BELL - HOME PAGE
// =====================================================

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: NotificationCenter.instance,
      builder: (context, child) {
        final count = NotificationCenter.instance.unreadCount;

        return Semantics(
          label: count > 0
              ? '$count notifikasi belum dibaca'
              : 'Tidak ada notifikasi baru',
          button: true,
          child: IconButton(
            tooltip: 'Notifikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationPage(),
                ),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  size: 30,
                  color: notificationText,
                ),

                // BADGE MERAH DI KANAN ATAS LONCENG
                if (count > 0)
                  Positioned(
                    top: -9,
                    right: -9,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 22,
                        minHeight: 22,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3030),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// =====================================================
// NOTIFICATION PAGE - DAFTAR NOTIFIKASI
// =====================================================

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: notificationText,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: notificationText,
          ),
        ),

        actions: [
          AnimatedBuilder(
            animation: NotificationCenter.instance,
            builder: (context, child) {
              final count = NotificationCenter.instance.unreadCount;

              if (count == 0) {
                return const SizedBox.shrink();
              }

              return TextButton(
                onPressed: () {
                  NotificationCenter.instance.markAllAsRead();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua notifikasi sudah dibaca.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text(
                  'Baca Semua',
                  style: TextStyle(
                    color: notificationPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: AnimatedBuilder(
          animation: NotificationCenter.instance,
          builder: (context, child) {
            final notifications = NotificationCenter.instance.notifications;

            final unreadCount = NotificationCenter.instance.unreadCount;

            // EMPTY STATE
            if (notifications.isEmpty) {
              return _buildEmptyState();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFORMASI NOTIFIKASI
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 17,
                        color: notificationPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        unreadCount > 0
                            ? '$unreadCount notifikasi belum dibaca'
                            : 'Semua notifikasi sudah dibaca',
                        style: const TextStyle(
                          fontSize: 12,
                          color: notificationSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // LIST NOTIFIKASI
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];

                      return _buildNotificationCard(context, item);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ===================================================
  // NOTIFICATION CARD
  // ===================================================

  Widget _buildNotificationCard(BuildContext context, NotificationItem item) {
    return Card(
      elevation: 0,
      color: item.isRead ? Colors.white : const Color(0xFFEAF9F9),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: item.isRead ? const Color(0xFFEEEEEE) : notificationLight,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),

        // LANGSUNG PINDAH KE HALAMAN DETAIL
        onTap: () {
          NotificationCenter.instance.markAsRead(item);

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return NotificationDetailPage(notification: item);
              },
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ICON NOTIFIKASI
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.iconColor, size: 22),
              ),

              const SizedBox(width: 12),

              // KONTEN NOTIFIKASI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: notificationText,
                            ),
                          ),
                        ),

                        // TITIK NOTIFIKASI BELUM DIBACA
                        if (!item.isRead)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: notificationPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      item.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: notificationSecondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.time,
                          style: const TextStyle(
                            fontSize: 10,
                            color: notificationSecondary,
                          ),
                        ),
                        Text(
                          item.category,
                          style: const TextStyle(
                            fontSize: 10,
                            color: notificationPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right_rounded,
                color: notificationSecondary,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================================================
  // EMPTY STATE
  // ===================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                color: notificationLight.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: notificationPrimary,
                size: 55,
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Belum Ada Notifikasi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: notificationText,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Informasi promo, voucher, dan aktivitas '
              'terbaru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: notificationSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// NOTIFICATION DETAIL PAGE - HALAMAN TERPISAH
// =====================================================

class NotificationDetailPage extends StatelessWidget {
  final NotificationItem notification;

  const NotificationDetailPage({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: notificationText,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Detail Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: notificationText,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),

              // ICON
              Center(
                child: Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: notificationLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    notification.icon,
                    size: 40,
                    color: notification.iconColor,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // KATEGORI
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: notificationLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  notification.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF388E92),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // JUDUL
              Text(
                notification.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: notificationText,
                ),
              ),

              const SizedBox(height: 10),

              // WAKTU
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: notificationSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    notification.time,
                    style: const TextStyle(
                      fontSize: 12,
                      color: notificationSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Divider(color: Color(0xFFEEEEEE)),

              const SizedBox(height: 22),

              // ISI NOTIFIKASI
              const Text(
                'Informasi Notifikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: notificationText,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                notification.message,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  color: notificationSecondary,
                ),
              ),

              const SizedBox(height: 30),

              // STATUS SUDAH DIBACA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: notificationPrimary,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Notifikasi telah dibaca',
                      style: TextStyle(fontSize: 12, color: notificationText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
