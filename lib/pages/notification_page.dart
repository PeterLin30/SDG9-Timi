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
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final IconData icon;
  final Color iconColor;
  final String category;

  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.icon,
    required this.iconColor,
    required this.category,
    this.isRead = false,
  });

  String get time {
    final difference = DateTime.now().difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays == 1) {
      return 'Kemarin';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }
}

// =====================================================
// SAMPLE NOTIFICATIONS
// =====================================================

List<NotificationItem> _createInitialNotifications() {
  final now = DateTime.now();

  return [
    NotificationItem(
      id: 'notif-001',
      title: 'Voucher Baru!',
      message:
          'Dapatkan diskon menarik untuk layanan UMKM. '
          'Gunakan voucher yang tersedia sebelum masa berlakunya habis.',
      createdAt: now.subtract(const Duration(minutes: 5)),
      icon: Icons.local_offer_rounded,
      iconColor: Colors.orange,
      category: 'Voucher',
    ),
    NotificationItem(
      id: 'notif-002',
      title: 'Promo MikroHub',
      message:
          'Ada penawaran menarik untuk kebutuhan bisnismu. '
          'Jangan lewatkan promo terbaru dari MikroHub.',
      createdAt: now.subtract(const Duration(hours: 1)),
      icon: Icons.campaign_rounded,
      iconColor: notificationPrimary,
      category: 'Promo',
    ),
    NotificationItem(
      id: 'notif-003',
      title: 'Voucher Diskon 20%',
      message:
          'Nikmati potongan harga 20% untuk penggunaan '
          'layanan digital MikroHub. Segera gunakan voucher '
          'sebelum masa berlaku berakhir.',
      createdAt: now.subtract(const Duration(hours: 3)),
      icon: Icons.confirmation_number_rounded,
      iconColor: Colors.deepPurple,
      category: 'Voucher',
    ),
    NotificationItem(
      id: 'notif-004',
      title: 'Promo Spesial UMKM',
      message:
          'Dapatkan penawaran spesial untuk membantu '
          'mengembangkan bisnis UMKM melalui layanan MikroHub.',
      createdAt: now.subtract(const Duration(hours: 5)),
      icon: Icons.discount_rounded,
      iconColor: Colors.deepOrange,
      category: 'Promo',
    ),
    NotificationItem(
      id: 'notif-005',
      title: 'Pesanan Berhasil Dibuat',
      message:
          'Pesanan layanan digital kamu berhasil dibuat. '
          'Silakan periksa halaman aktivitas untuk melihat '
          'detail pesanan.',
      createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      icon: Icons.shopping_bag_rounded,
      iconColor: Colors.green,
      category: 'Pesanan',
    ),
    NotificationItem(
      id: 'notif-006',
      title: 'Pembayaran Berhasil',
      message:
          'Pembayaran transaksi kamu telah berhasil diproses. '
          'Terima kasih telah menggunakan layanan MikroHub.',
      createdAt: now.subtract(const Duration(days: 1, hours: 4)),
      icon: Icons.payments_rounded,
      iconColor: Colors.teal,
      category: 'Pembayaran',
    ),
    NotificationItem(
      id: 'notif-007',
      title: 'Informasi Layanan',
      message:
          'Temukan berbagai layanan digital terbaru '
          'yang dapat membantu mengembangkan bisnismu.',
      createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      icon: Icons.info_outline_rounded,
      iconColor: Colors.blue,
      category: 'Informasi',
      isRead: true,
    ),
    NotificationItem(
      id: 'notif-008',
      title: 'Layanan Baru Tersedia',
      message:
          'MikroHub menghadirkan layanan digital terbaru '
          'untuk membantu kebutuhan dan perkembangan bisnis kamu.',
      createdAt: now.subtract(const Duration(days: 2)),
      icon: Icons.apps_rounded,
      iconColor: Colors.blue,
      category: 'Layanan',
      isRead: true,
    ),
    NotificationItem(
      id: 'notif-009',
      title: 'Tips Mengembangkan UMKM',
      message:
          'Pelajari tips sederhana untuk meningkatkan '
          'jangkauan pemasaran bisnis UMKM.',
      createdAt: now.subtract(const Duration(days: 3)),
      icon: Icons.lightbulb_outline_rounded,
      iconColor: Colors.amber,
      category: 'Artikel',
      isRead: true,
    ),
    NotificationItem(
      id: 'notif-010',
      title: 'Selamat Datang di MikroHub!',
      message:
          'Terima kasih telah bergabung dengan MikroHub. '
          'Temukan berbagai layanan digital dan promo '
          'menarik untuk kebutuhan bisnis kamu.',
      createdAt: now.subtract(const Duration(days: 4)),
      icon: Icons.waving_hand_rounded,
      iconColor: Colors.orange,
      category: 'Informasi',
      isRead: true,
    ),
    NotificationItem(
      id: 'notif-011',
      title: 'Informasi Pemeliharaan Sistem',
      message:
          'Kami melakukan peningkatan sistem untuk '
          'memberikan pengalaman penggunaan aplikasi '
          'yang lebih baik.',
      createdAt: now.subtract(const Duration(days: 8)),
      icon: Icons.settings_rounded,
      iconColor: Colors.blueGrey,
      category: 'Informasi',
      isRead: true,
    ),
  ];
}

// =====================================================
// NOTIFICATION CENTER
// =====================================================

class NotificationCenter extends ChangeNotifier {
  NotificationCenter._();

  static final NotificationCenter instance = NotificationCenter._();

  final List<NotificationItem> _notifications = _createInitialNotifications();

  List<NotificationItem> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((item) => !item.isRead).length;

  // Tandai satu notifikasi sudah dibaca.
  void markAsRead(NotificationItem item) {
    final index = _notifications.indexWhere(
      (notification) => notification.id == item.id,
    );

    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index].isRead = true;
    notifyListeners();
  }

  // Tandai semua notifikasi sudah dibaca.
  void markAllAsRead() {
    bool hasChanges = false;

    for (final item in _notifications) {
      if (!item.isRead) {
        item.isRead = true;
        hasChanges = true;
      }
    }

    if (hasChanges) {
      notifyListeners();
    }
  }

  // Hapus satu notifikasi.
  void removeNotification(String id) {
    final previousLength = _notifications.length;

    _notifications.removeWhere((item) => item.id == id);

    if (_notifications.length != previousLength) {
      notifyListeners();
    }
  }

  // Hapus semua notifikasi.
  void clearAllNotifications() {
    if (_notifications.isEmpty) return;

    _notifications.clear();
    notifyListeners();
  }

  // Tambahkan notifikasi baru.
  void addNotification(NotificationItem item) {
    _notifications.add(item);

    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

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
          label: '$count notifikasi belum dibaca',
          button: true,
          child: IconButton(
            tooltip: 'Notifikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationPage()),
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
                if (count > 0)
                  Positioned(
                    top: -9,
                    right: -9,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 21,
                        minHeight: 21,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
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
// NOTIFICATION PAGE
// =====================================================

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  String _getDateGroup(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final notificationDate = DateTime(date.year, date.month, date.day);

    final difference = today.difference(notificationDate).inDays;

    if (difference == 0) return 'Hari Ini';
    if (difference == 1) return 'Kemarin';
    if (difference < 7 && difference > 1) return 'Minggu Ini';

    return 'Sebelumnya';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: notificationText,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: notificationText,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          AnimatedBuilder(
            animation: NotificationCenter.instance,
            builder: (context, child) {
              final center = NotificationCenter.instance;

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (center.unreadCount > 0)
                    TextButton(
                      onPressed: center.markAllAsRead,
                      child: const Text(
                        'Baca Semua',
                        style: TextStyle(
                          color: notificationPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (center.notifications.isNotEmpty)
                    IconButton(
                      tooltip: 'Hapus semua notifikasi',
                      onPressed: center.clearAllNotifications,
                      icon: const Icon(
                        Icons.delete_sweep_outlined,
                        color: notificationSecondary,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: NotificationCenter.instance,
          builder: (context, child) {
            final center = NotificationCenter.instance;
            final notifications = center.notifications;

            if (notifications.isEmpty) {
              return _buildEmptyState();
            }

            // Urutkan notifikasi berdasarkan waktu terbaru.
            final sortedNotifications = [...notifications]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            // Kelompokkan berdasarkan waktu.
            final Map<String, List<NotificationItem>> grouped = {};

            for (final item in sortedNotifications) {
              final group = _getDateGroup(item.createdAt);

              grouped.putIfAbsent(group, () => []);
              grouped[group]!.add(item);
            }

            const groupOrder = [
              'Hari Ini',
              'Kemarin',
              'Minggu Ini',
              'Sebelumnya',
            ];

            return Column(
              children: [
                // RINGKASAN NOTIFIKASI
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 15),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: notificationPrimary,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          '${center.unreadCount} belum dibaca'
                          ' • ${notifications.length} total notifikasi',
                          style: const TextStyle(
                            fontSize: 12,
                            color: notificationSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      for (final group in groupOrder)
                        if (grouped.containsKey(group)) ...[
                          _buildGroupHeader(group, grouped[group]!.length),
                          const SizedBox(height: 9),
                          for (final item in grouped[group]!)
                            _buildNotificationCard(context, item),
                          const SizedBox(height: 13),
                        ],
                    ],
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
  // GROUP HEADER
  // ===================================================

  Widget _buildGroupHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(left: 3, right: 3, top: 5),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: notificationText,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: notificationLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 10,
                color: notificationText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // NOTIFICATION CARD
  // ===================================================

  Widget _buildNotificationCard(BuildContext context, NotificationItem item) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: const Color(0xFFE85D5D),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) {
        NotificationCenter.instance.removeNotification(item.id);
      },
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 9),
        color: item.isRead ? Colors.white : const Color(0xFFEAF9F9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(
            color: item.isRead ? const Color(0xFFEEEEEE) : notificationLight,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            NotificationCenter.instance.markAsRead(item);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NotificationDetailPage(notification: item),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ICON
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: item.iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(item.icon, color: item.iconColor, size: 22),
                ),
                const SizedBox(width: 11),

                // KONTEN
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
                          if (!item.isRead)
                            Container(
                              width: 8,
                              height: 8,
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
                        children: [
                          Text(
                            item.time,
                            style: const TextStyle(
                              fontSize: 10,
                              color: notificationSecondary,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: notificationLight.withOpacity(0.65),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              item.category,
                              style: const TextStyle(
                                fontSize: 9,
                                color: notificationText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // TOMBOL HAPUS SATU NOTIFIKASI
                IconButton(
                  tooltip: 'Hapus notifikasi',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: notificationSecondary,
                  ),
                  onPressed: () {
                    NotificationCenter.instance.removeNotification(item.id);
                  },
                ),
              ],
            ),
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
                color: notificationLight.withOpacity(0.6),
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
                fontWeight: FontWeight.w700,
                color: notificationText,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Semua notifikasi sudah dibersihkan. '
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
// NOTIFICATION DETAIL PAGE
// =====================================================

class NotificationDetailPage extends StatelessWidget {
  final NotificationItem notification;

  const NotificationDetailPage({super.key, required this.notification});

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: notificationText,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: notificationText,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Hapus notifikasi',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: notificationSecondary,
            ),
            onPressed: () {
              NotificationCenter.instance.removeNotification(notification.id);
              Navigator.pop(context);
            },
          ),
        ],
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

              const SizedBox(height: 28),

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
                    color: notificationText,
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
                  const SizedBox(width: 10),
                  Text(
                    _formatDate(notification.createdAt),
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

              // STATUS DIBACA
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
