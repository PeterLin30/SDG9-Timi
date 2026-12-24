import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'category_services_page.dart' show categoryServiceProviders;
import 'home_page.dart' show primaryColor, lightCyan, textColor;
import 'mobile_services_page.dart' show sampleMobileServices;

const Color _tealDark = Color(0xFF397E82);
const Color _pageBg = Color(0xFFF5F7FA);

// =====================================================
// MODEL
// =====================================================

enum ForumCategory {
  pengalaman('Pengalaman', Icons.lightbulb_outline_rounded),
  review('Review Vendor', Icons.star_outline_rounded),
  kolaborasi('Kolaborasi', Icons.handshake_outlined);

  final String label;
  final IconData icon;

  const ForumCategory(this.label, this.icon);
}

class ForumComment {
  final String author;
  final String text;
  final DateTime createdAt;

  ForumComment({
    required this.author,
    required this.text,
    required this.createdAt,
  });
}

class ForumPost {
  final String id;
  String title;
  String body;
  ForumCategory category;
  final String author;
  final DateTime createdAt;

  /// true jika dibuat oleh pengguna yang sedang login.
  /// Nanti dengan backend: bandingkan authorId dengan uid user.
  final bool isMine;

  // Khusus kategori Review Vendor
  String? vendorName;
  int? rating;

  // Khusus kategori Kolaborasi
  String? city;

  /// Diisi jika post dibuat dari diskusi sebuah event.
  final String? eventName;

  bool isEdited;
  DateTime? editedAt;
  int likes;
  bool liked;
  final List<ForumComment> comments;

  ForumPost({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.author,
    required this.createdAt,
    this.isMine = false,
    this.vendorName,
    this.rating,
    this.city,
    this.eventName,
    this.isEdited = false,
    this.editedAt,
    this.likes = 0,
    this.liked = false,
    List<ForumComment>? comments,
  }) : comments = comments ?? [];
}

// =====================================================
// STORE (in-memory, mudah diganti backend nanti)
// =====================================================

class ForumStore extends ChangeNotifier {
  ForumStore._();
  static final ForumStore instance = ForumStore._();

  static String get currentUser =>
      AuthService.instance.currentUser?.name ?? 'Pengguna MikroHub';

  final List<ForumPost> _posts = _seed();

  List<ForumPost> get posts => List.unmodifiable(_posts);

  void addPost(ForumPost post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  /// Memperbarui post milik pengguna dan menandainya sebagai telah diedit.
  void updatePost({
    required ForumPost post,
    required String title,
    required String body,
    required ForumCategory category,
    String? vendorName,
    int? rating,
    String? city,
  }) {
    if (!post.isMine) return;
    post.title = title;
    post.body = body;
    post.category = category;
    post.vendorName = vendorName;
    post.rating = rating;
    post.city = city;
    post.isEdited = true;
    post.editedAt = DateTime.now();
    notifyListeners();
  }

  /// Hanya pemilik post yang bisa menghapus.
  void deletePost(ForumPost post) {
    if (!post.isMine) return;
    _posts.remove(post);
    notifyListeners();
  }

  // ---------- Ulasan vendor (dipakai halaman detail vendor) ----------

  static String _norm(String s) => s.trim().toLowerCase();

  /// Semua toko yang terdaftar di halaman layanan (tanpa duplikat).
  /// Review vendor hanya boleh ditujukan ke toko dalam daftar ini.
  late final List<String> vendorNames = <String>{
    ...sampleMobileServices.map((s) => s.provider),
    ...categoryServiceProviders,
  }.toList()
    ..sort();

  /// Nama resmi toko yang cocok dengan [input], atau null jika tidak terdaftar.
  String? registeredVendor(String input) {
    for (final name in vendorNames) {
      if (_norm(name) == _norm(input)) return name;
    }
    return null;
  }

  List<ForumPost> reviewsFor(String vendorName) {
    return _posts
        .where(
          (p) =>
              p.category == ForumCategory.review &&
              p.vendorName != null &&
              _norm(p.vendorName!) == _norm(vendorName),
        )
        .toList();
  }

  double? averageRatingFor(String vendorName) {
    final reviews = reviewsFor(vendorName).where((p) => p.rating != null);
    if (reviews.isEmpty) return null;
    final total = reviews.fold<int>(0, (sum, p) => sum + p.rating!);
    return total / reviews.length;
  }

  void toggleLike(ForumPost post) {
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    notifyListeners();
  }

  void addComment(ForumPost post, String text) {
    post.comments.add(
      ForumComment(
        author: currentUser,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  static List<ForumPost> _seed() {
    final now = DateTime.now();
    return [
      ForumPost(
        id: 'p0',
        title: 'Bagaimana cara menentukan harga jual produk UMKM?',
        body:
            'Saya baru mulai jualan kue kering. Biaya bahan dan kemasan '
            'sudah dihitung, tapi bingung menentukan margin yang wajar '
            'supaya tetap kompetitif.',
        category: ForumCategory.pengalaman,
        author: 'Pengguna MikroHub',
        createdAt: now.subtract(const Duration(minutes: 40)),
        isMine: true,
        likes: 2,
        comments: [
          ForumComment(
            author: 'Rina Snack',
            text: 'Coba hitung juga biaya operasional dan waktu produksi.',
            createdAt: now.subtract(const Duration(minutes: 20)),
          ),
        ],
      ),
      ForumPost(
        id: 'p1',
        title: 'Cari partner percetakan kemasan di Medan',
        body:
            'Halo semua, saya produsen keripik singkong dan sedang mencari '
            'partner percetakan kemasan untuk order kecil (500-1000 pcs). '
            'Ada yang punya rekomendasi atau mau kolaborasi patungan cetak?',
        category: ForumCategory.kolaborasi,
        author: 'Rina Snack',
        createdAt: now.subtract(const Duration(hours: 2)),
        city: 'Medan',
        likes: 8,
        comments: [
          ForumComment(
            author: 'Budi Print',
            text: 'Kami bisa cetak mulai 300 pcs kak, silakan chat ya.',
            createdAt: now.subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      ForumPost(
        id: 'p2',
        title: 'Pengalaman bikin website toko di WebKita Studio',
        body:
            'Awalnya ragu karena belum paham teknis. Ternyata prosesnya '
            'dipandu dari awal, revisi cepat, dan hasilnya sesuai brand. '
            'Penjualan online naik sekitar 30% dalam dua bulan.',
        category: ForumCategory.review,
        author: 'Dewi Batik',
        createdAt: now.subtract(const Duration(hours: 6)),
        vendorName: 'WebKita Studio',
        rating: 5,
        likes: 21,
        comments: [
          ForumComment(
            author: 'Andi',
            text: 'Mantap, boleh tahu kira-kira berapa lama pengerjaannya?',
            createdAt: now.subtract(const Duration(hours: 4)),
          ),
          ForumComment(
            author: 'Dewi Batik',
            text: 'Sekitar dua minggu kak, sudah termasuk revisi.',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
      ),
      ForumPost(
        id: 'p3',
        title: 'Tips menjaga arus kas saat omzet naik turun',
        body:
            'Saya pisahkan rekening usaha dan pribadi, catat semua transaksi '
            'tiap hari, dan sisihkan 10% untuk dana darurat. Ada yang punya '
            'trik lain?',
        category: ForumCategory.pengalaman,
        author: 'Joko Kopi',
        createdAt: now.subtract(const Duration(days: 1)),
        likes: 14,
      ),
      ForumPost(
        id: 'p4',
        title: 'Review jasa desain logo: hasil kurang sesuai brief',
        body:
            'Prosesnya cepat tapi revisi dibatasi sekali saja, jadi hasil '
            'akhir kurang cocok. Pastikan brief detail dan tanyakan jumlah '
            'revisi sebelum bayar.',
        category: ForumCategory.review,
        author: 'Sari Cookies',
        createdAt: now.subtract(const Duration(days: 2)),
        vendorName: 'RuangDesain Digital',
        rating: 3,
        likes: 5,
      ),
    ];
  }
}

String forumTimeAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';
  return '${(diff.inDays / 7).floor()} minggu lalu';
}

// =====================================================
// HALAMAN DAFTAR FORUM
// =====================================================

class ForumPage extends StatefulWidget {
  /// Jika diisi, forum hanya menampilkan diskusi tentang vendor/toko ini.
  final String? vendorName;

  /// Menentukan kategori yang langsung dipilih saat forum dibuka.
  final ForumCategory? initialCategory;

  /// Jika diisi, forum hanya menampilkan diskusi tentang event ini.
  final String? eventName;

  const ForumPage({
    super.key,
    this.eventName,
    this.vendorName,
    this.initialCategory,
  });

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final ForumStore _store = ForumStore.instance;
  final TextEditingController _searchController = TextEditingController();

  ForumCategory? _selectedCategory;
  String _query = '';
  bool _showMine = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _store.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _store.removeListener(_refresh);
    _searchController.dispose();
    super.dispose();
  }

  List<ForumPost> get _filteredPosts {
    final q = _query.trim().toLowerCase();
    return _store.posts.where((post) {
      final matchCategory =
          _selectedCategory == null || post.category == _selectedCategory;
      final matchQuery =
          q.isEmpty ||
          post.title.toLowerCase().contains(q) ||
          post.body.toLowerCase().contains(q) ||
          (post.vendorName?.toLowerCase().contains(q) ?? false) ||
          (post.city?.toLowerCase().contains(q) ?? false);
      final matchVendor =
          widget.vendorName == null ||
          (post.vendorName?.trim().toLowerCase() ==
              widget.vendorName!.trim().toLowerCase());
      final matchMine = !_showMine || post.isMine;
      if (widget.eventName != null && post.eventName != widget.eventName) {
        return false;
      }
      return matchCategory && matchQuery && matchVendor && matchMine;
    }).toList();
  }

  Future<void> _openCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostPage(
          initialCategory: _selectedCategory,
          vendorName: widget.vendorName,
          eventName: widget.eventName,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openEdit(ForumPost post) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreatePostPage(existingPost: post)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(
          widget.eventName != null
              ? 'Diskusi Event'
              : widget.vendorName == null
                  ? 'Forum Diskusi'
                  : 'Diskusi Toko',
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: widget.vendorName == null && widget.eventName == null
            ? PreferredSize(
                preferredSize: const Size.fromHeight(42),
                child: Row(
                  children: [
                    Expanded(child: _buildTopTab('Semua Diskusi', false)),
                    Expanded(
                      child: _buildTopTab(
                        'Diskusi Saya (${_store.posts.where((p) => p.isMine).length})',
                        true,
                      ),
                    ),
                  ],
                ),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.edit_rounded, size: 18),
        label: Text(widget.vendorName == null ? 'Buat Post' : 'Tulis Ulasan'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari topik, vendor, atau kota...',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    filled: true,
                    fillColor: const Color(0xFFE7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (widget.eventName != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.eventName!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _tealDark,
                      ),
                    ),
                  ),
                ],
                if (widget.vendorName != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: lightCyan,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _store.averageRatingFor(widget.vendorName!) == null
                          ? '${widget.vendorName}\nBelum ada ulasan di forum'
                          : '${widget.vendorName}\n★ ${_store.averageRatingFor(widget.vendorName!)!.toStringAsFixed(1)} · ${_store.reviewsFor(widget.vendorName!).length} ulasan di forum',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _tealDark,
                        height: 1.5,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildChip(label: 'Semua', category: null),
                        ...ForumCategory.values.map(
                          (c) => _buildChip(label: c.label, category: c),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                final posts = _filteredPosts;
                if (posts.isEmpty) return const _EmptyState();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
                      child: Text(
                        '${posts.length} diskusi · terbaru di atas',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF777D80),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                        itemCount: posts.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          return _PostCard(
                            post: post,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ForumDetailPage(post: post),
                                ),
                              );
                            },
                            onLike: () => _store.toggleLike(post),
                            onEdit: post.isMine ? () => _openEdit(post) : null,
                            onDelete: post.isMine
                                ? () => confirmDeletePost(context, post)
                                : null,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopTab(String label, bool mineTab) {
    final selected = _showMine == mineTab;
    return InkWell(
      onTap: () => setState(() => _showMine = mineTab),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? Colors.white : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildChip({required String label, required ForumCategory? category}) {
    final selected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedCategory = category),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 10.5,
          color: selected ? Colors.white : textColor,
        ),
        selectedColor: primaryColor,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? primaryColor : lightCyan),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 3),
      ),
    );
  }
}

/// Tombol untuk membuka review sebuah toko di forum.
class VendorReviewButton extends StatelessWidget {
  final String vendorName;

  const VendorReviewButton({super.key, required this.vendorName});

  @override
  Widget build(BuildContext context) {
    final store = ForumStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final count = store.reviewsFor(vendorName).length;
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ForumPage(vendorName: vendorName),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _tealDark,
              side: const BorderSide(color: _tealDark),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: const Icon(Icons.rate_review_outlined, size: 18),
            label: Text(
              'Lihat Review Vendor ($count)',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 56, color: Color(0xFF9EA1A3)),
            SizedBox(height: 12),
            Text(
              'Belum ada diskusi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Coba kata kunci lain atau mulai diskusi baru.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// KARTU POST
// =====================================================

class _PostCard extends StatelessWidget {
  final ForumPost post;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _PostCard({
    required this.post,
    required this.onTap,
    required this.onLike,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = post.category == ForumCategory.review
        ? const Color(0xFF9A6500)
        : post.category == ForumCategory.kolaborasi
            ? const Color(0xFF6550A6)
            : _tealDark;
    final categoryBackground = post.category == ForumCategory.review
        ? const Color(0xFFFFF2D8)
        : post.category == ForumCategory.kolaborasi
            ? const Color(0xFFF0ECFF)
            : const Color(0xFFE2F5F4);

    return Material(
      color: post.isMine ? const Color(0xFFF2FBFA) : Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: post.isMine ? primaryColor : const Color(0xFFE7E9EB),
              width: post.isMine ? 1.2 : 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: post.isMine ? _tealDark : lightCyan,
                    child: Text(
                      post.author.isNotEmpty
                          ? post.author[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: post.isMine ? Colors.white : _tealDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                post.author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                            if (post.isMine) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _tealDark,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Anda',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          forumTimeAgo(post.createdAt),
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onDelete != null)
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                        onSelected: (value) {
                          if (value == 'edit') onEdit?.call();
                          if (value == 'hapus') onDelete?.call();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit post'),
                          ),
                          PopupMenuItem(
                            value: 'hapus',
                            child: Text('Hapus post'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: categoryBackground,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(post.category.icon, size: 11, color: categoryColor),
                        const SizedBox(width: 4),
                        Text(
                          post.category.label,
                          style: TextStyle(
                            fontSize: 9.5,
                            color: categoryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (post.category == ForumCategory.review &&
                      post.vendorName != null) ...[
                    _VendorLine(post: post),
                  ],
                  if (post.category == ForumCategory.kolaborasi &&
                      post.city != null)
                    _CityTag(city: post.city!),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                post.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF666B70),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onLike,
                    child: Row(
                      children: [
                        Icon(
                          post.liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 17,
                          color: post.liked ? Colors.redAccent : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.likes} suka',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF777D80),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 15,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${post.comments.length} komentar',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF777D80),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final ForumCategory category;

  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = category == ForumCategory.review
        ? const Color(0xFF9A6500)
        : category == ForumCategory.kolaborasi
            ? const Color(0xFF6550A6)
            : _tealDark;
    final background = category == ForumCategory.review
        ? const Color(0xFFFFF2D8)
        : category == ForumCategory.kolaborasi
            ? const Color(0xFFF0ECFF)
            : const Color(0xFFE2F5F4);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorLine extends StatelessWidget {
  final ForumPost post;

  const _VendorLine({required this.post});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.storefront_rounded, size: 11, color: Color(0xFF666B70)),
        const SizedBox(width: 3),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 105),
          child: Text(
            post.vendorName ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9.5, color: Color(0xFF666B70)),
          ),
        ),
        const SizedBox(width: 4),
        ForumStarRow(rating: post.rating ?? 0, size: 11),
        const SizedBox(width: 3),
        Text(
          '${post.rating ?? 0}/5',
          style: const TextStyle(fontSize: 9.5, color: textColor),
        ),
      ],
    );
  }
}

class _CityTag extends StatelessWidget {
  final String city;

  const _CityTag({required this.city});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_outlined, size: 11, color: Color(0xFF666B70)),
        const SizedBox(width: 3),
        Text(
          city,
          style: const TextStyle(fontSize: 9.5, color: Color(0xFF666B70)),
        ),
      ],
    );
  }
}

class ForumStarRow extends StatelessWidget {
  final int rating;
  final double size;

  const ForumStarRow({required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: i < rating ? const Color(0xFFFFB300) : Colors.grey.shade400,
        );
      }),
    );
  }
}

// =====================================================
// DETAIL POST + KOMENTAR
// =====================================================

class ForumDetailPage extends StatefulWidget {
  final ForumPost post;

  const ForumDetailPage({super.key, required this.post});

  @override
  State<ForumDetailPage> createState() => _ForumDetailPageState();
}

class _ForumDetailPageState extends State<ForumDetailPage> {
  final ForumStore _store = ForumStore.instance;
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    _store.addComment(widget.post, text);
    _commentController.clear();
    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text('Detail Diskusi'),
        actions: [
          if (post.isMine)
            IconButton(
              tooltip: 'Edit post',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreatePostPage(existingPost: post),
                  ),
                );
              },
            ),
          if (post.isMine)
            IconButton(
              tooltip: 'Hapus post',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final deleted = await confirmDeletePost(context, post);
                if (deleted && context.mounted) Navigator.pop(context);
              },
            ),
        ],
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                return ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Isi post
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _CategoryBadge(category: post.category),
                              if (post.isEdited) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 13,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  post.editedAt == null
                                      ? 'Telah diedit'
                                      : 'Diedit ${forumTimeAgo(post.editedAt!)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            post.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              height: 1.35,
                            ),
                          ),
                          if (post.category == ForumCategory.review &&
                              post.vendorName != null) ...[
                            const SizedBox(height: 10),
                            _VendorLine(post: post),
                          ],
                          if (post.category == ForumCategory.kolaborasi &&
                              post.city != null) ...[
                            const SizedBox(height: 10),
                            _CityTag(city: post.city!),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: lightCyan,
                                child: Text(
                                  post.author.isNotEmpty
                                      ? post.author[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _tealDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                post.author,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                forumTimeAgo(post.createdAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          Text(
                            post.body,
                            style: const TextStyle(
                              fontSize: 14,
                              color: textColor,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => _store.toggleLike(post),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: post.liked
                                  ? Colors.redAccent
                                  : primaryColor,
                              side: BorderSide(
                                color: post.liked
                                    ? Colors.redAccent.withValues(alpha: 0.4)
                                    : lightCyan,
                              ),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: Icon(
                              post.liked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                            ),
                            label: Text(
                              '${post.likes} Suka',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Komentar (${post.comments.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (post.comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Belum ada komentar. Jadilah yang pertama!',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...post.comments.map(
                        (comment) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _CommentTile(comment: comment),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          // Input komentar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: lightCyan, width: 1.2)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendComment(),
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Tulis komentar...',
                          hintStyle: const TextStyle(fontSize: 13),
                          isDense: true,
                          filled: true,
                          fillColor: lightCyan.withValues(alpha: 0.5),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _sendComment,
                      icon: const Icon(Icons.send_rounded),
                      color: primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final ForumComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: lightCyan,
            child: Text(
              comment.author.isNotEmpty ? comment.author[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _tealDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      forumTimeAgo(comment.createdAt),
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: textColor,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// BUAT POST BARU
// =====================================================

class CreatePostPage extends StatefulWidget {
  final ForumCategory? initialCategory;

  /// Jika diisi (mis. dibuka dari halaman detail vendor), kategori otomatis
  /// Review Vendor dan nama vendor terkunci.
  final String? vendorName;
  final ForumPost? existingPost;
  final String? eventName;

  const CreatePostPage({
    super.key,
    this.eventName,
    this.initialCategory,
    this.vendorName,
    this.existingPost,
  });

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _vendorController = TextEditingController();
  final _cityController = TextEditingController();

  late ForumCategory _category;
  int _rating = 0;

  @override
  void initState() {
    super.initState();
    final post = widget.existingPost;
    if (post != null) {
      _category = post.category;
      _titleController.text = post.title;
      _bodyController.text = post.body;
      _vendorController.text = post.vendorName ?? '';
      _cityController.text = post.city ?? '';
      _rating = post.rating ?? 0;
    } else if (widget.vendorName != null) {
      _category = ForumCategory.review;
      _vendorController.text = widget.vendorName!;
    } else {
      _category = widget.initialCategory ?? ForumCategory.pengalaman;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _vendorController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_category == ForumCategory.review && _rating == 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Berikan rating untuk vendor/jasa ini'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final isReview = _category == ForumCategory.review;
    final isCollab = _category == ForumCategory.kolaborasi;

    // Simpan dengan penulisan nama toko yang resmi
    final vendor = isReview
        ? ForumStore.instance.registeredVendor(_vendorController.text)
        : null;

    final existingPost = widget.existingPost;
    if (existingPost != null) {
      ForumStore.instance.updatePost(
        post: existingPost,
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        category: _category,
        vendorName: vendor,
        rating: isReview ? _rating : null,
        city: isCollab ? _cityController.text.trim() : null,
      );
    } else {
      ForumStore.instance.addPost(
        ForumPost(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          category: _category,
          author: ForumStore.currentUser,
          createdAt: DateTime.now(),
          isMine: true,
          eventName: widget.eventName,
          vendorName: vendor,
          rating: isReview ? _rating : null,
          city: isCollab ? _cityController.text.trim() : null,
        ),
      );
    }

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existingPost != null
                ? 'Post berhasil diperbarui'
                : 'Post berhasil dipublikasikan',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _buildVendorField() {
    // Dibuka dari halaman vendor: nama vendor terkunci
    if (widget.vendorName != null) {
      return TextFormField(
        controller: _vendorController,
        readOnly: true,
        decoration: _decoration('Nama vendor / jasa').copyWith(
          suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
        ),
      );
    }

    final store = ForumStore.instance;

    // Dibuka dari forum: cari lalu pilih toko yang terdaftar
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: _vendorController.text),
      optionsBuilder: (TextEditingValue value) {
        final q = value.text.trim().toLowerCase();
        return store.vendorNames.where((n) => n.toLowerCase().contains(q));
      },
      onSelected: (selection) => _vendorController.text = selection,
      fieldViewBuilder: (context, textController, focusNode, onSubmit) {
        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          onChanged: (v) => _vendorController.text = v,
          decoration: _decoration(
            'Nama vendor / jasa',
            hint: 'Cari dan pilih toko terdaftar',
          ),
          validator: (v) => store.registeredVendor(v ?? '') == null
              ? 'Pilih toko yang terdaftar dari daftar'
              : null,
        );
      },
    );
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      hintText: hint ?? label,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF62676B)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD8EEEE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD8EEEE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryColor, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _sectionTitle(int number, String title) {
    return Row(
      children: [
        Container(
          width: 19,
          height: 19,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _tealDark,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryOption(ForumCategory category) {
    final selected = _category == category;
    final color = category == ForumCategory.review
        ? const Color(0xFF9A6500)
        : category == ForumCategory.kolaborasi
            ? const Color(0xFF6550A6)
            : _tealDark;
    final background = category == ForumCategory.review
        ? const Color(0xFFFFF2D8)
        : category == ForumCategory.kolaborasi
            ? const Color(0xFFF0ECFF)
            : const Color(0xFFE2F5F4);

    String description;
    switch (category) {
      case ForumCategory.pengalaman:
        description = 'Bagikan cerita, tips, atau tanya jawab seputar usaha';
      case ForumCategory.review:
        description = 'Nilai vendor atau jasa yang pernah Anda pakai';
      case ForumCategory.kolaborasi:
        description = 'Cari mitra atau peluang kerja sama bisnis lokal';
    }

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () => setState(() => _category = category),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? background : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? color : const Color(0xFFDCEFEF),
            width: selected ? 1.3 : 0.9,
          ),
        ),
        child: Row(
          children: [
            Icon(category.icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.label,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF74797D),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingPost != null;
    final isReview = _category == ForumCategory.review;
    final isCollab = _category == ForumCategory.kolaborasi;

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Post' : 'Buat Post Baru'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.vendorName == null) ...[
                  _sectionTitle(1, 'Pilih jenis diskusi'),
                  const SizedBox(height: 9),
                  ...ForumCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: _buildCategoryOption(category),
                    ),
                  ),
                ],
                if (isCollab) ...[
                  const SizedBox(height: 7),
                  _sectionTitle(widget.vendorName == null ? 2 : 1, 'Lokasi kolaborasi'),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: _cityController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration('Kota / lokasi'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Kota wajib diisi'
                        : null,
                  ),
                ],
                if (isReview) ...[
                  const SizedBox(height: 7),
                  _sectionTitle(widget.vendorName == null ? 2 : 1, 'Vendor yang diulas'),
                  const SizedBox(height: 9),
                  _buildVendorField(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'Rating',
                        style: TextStyle(fontSize: 11.5, color: textColor),
                      ),
                      const SizedBox(width: 8),
                      ...List.generate(5, (i) {
                        final filled = i < _rating;
                        return GestureDetector(
                          onTap: () => setState(() => _rating = i + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              filled
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 23,
                              color: filled
                                  ? const Color(0xFFFFB300)
                                  : Colors.grey.shade400,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                _sectionTitle(
                  widget.vendorName == null
                      ? (isReview || isCollab ? 3 : 2)
                      : (isReview || isCollab ? 2 : 1),
                  'Tulis diskusi',
                ),
                const SizedBox(height: 9),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 100,
                  decoration: _decoration('Judul'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Judul minimal 5 karakter'
                      : null,
                ),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 6,
                  maxLines: 12,
                  decoration: _decoration(
                    'Isi diskusi',
                    hint: 'Isi diskusi',
                  ).copyWith(alignLabelWithHint: true),
                  validator: (v) => (v == null || v.trim().length < 15)
                      ? 'Isi minimal 15 karakter'
                      : null,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF5F6),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: _tealDark,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Akan diposting sebagai ${ForumStore.currentUser}',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: _tealDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    icon: Icon(
                      isEditing ? Icons.save_outlined : Icons.send_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isEditing ? 'Simpan Perubahan' : 'Publikasikan',
                      style: const TextStyle(fontSize: 11.5),
                    ),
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


// =====================================================
// KONFIRMASI HAPUS POST
// =====================================================

/// Menampilkan dialog konfirmasi lalu menghapus post milik sendiri.
/// Mengembalikan true jika post jadi dihapus.
Future<bool> confirmDeletePost(BuildContext context, ForumPost post) async {
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus post?'),
      content: const Text(
        'Post beserta komentarnya akan dihapus permanen. '
        'Jika ini sebuah review vendor, ulasan di halaman vendor juga ikut hilang.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Ya, hapus', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;

  ForumStore.instance.deletePost(post);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('Post berhasil dihapus'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  return true;
}
