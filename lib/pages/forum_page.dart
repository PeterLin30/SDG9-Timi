import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_page.dart' show primaryColor, lightCyan, textColor;

const Color _tealDark = Color(0xFF397E82);
const Color _pageBg = Color(0xFFF5F7FA);
const Color _muted = Color(0xFF5F6368);
const Color _neutralChip = Color(0xFFF1F3F4);

// =====================================================
// MODEL
// =====================================================

enum ForumCategory {
  pengalaman(
    'Pengalaman',
    Icons.lightbulb_outline_rounded,
    Color(0xFF2E7378),
    Color(0xFFD9F2F3),
    'Bagikan cerita, tips, atau tanya jawab seputar usaha',
  ),
  review(
    'Review Vendor',
    Icons.star_outline_rounded,
    Color(0xFF9A5B00),
    Color(0xFFFFEFD0),
    'Nilai vendor atau jasa yang pernah Anda pakai',
  ),
  kolaborasi(
    'Kolaborasi',
    Icons.handshake_outlined,
    Color(0xFF5B4BB7),
    Color(0xFFEAE6FA),
    'Cari mitra atau peluang kerja sama bisnis lokal',
  );

  final String label;
  final IconData icon;
  final Color fg;
  final Color bg;
  final String hint;

  const ForumCategory(this.label, this.icon, this.fg, this.bg, this.hint);
}

class ForumComment {
  final String author;
  final String text;
  final DateTime createdAt;

  /// true jika ditulis oleh pengguna yang sedang login.
  final bool isMine;

  ForumComment({
    required this.author,
    required this.text,
    required this.createdAt,
    this.isMine = false,
  });
}

class ForumPost {
  final String id;
  final String title;
  final String body;
  final ForumCategory category;
  final String author;
  final DateTime createdAt;

  /// true jika dibuat oleh pengguna yang sedang login.
  /// Nanti dengan backend: bandingkan authorId dengan uid user.
  final bool isMine;

  // Khusus kategori Review Vendor
  final String? vendorName;
  final int? rating;

  // Khusus kategori Kolaborasi
  final String? city;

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

  static String get currentUser {
    final name = AuthService.instance.currentUser?.name.trim();
    return (name == null || name.isEmpty) ? 'Pengguna MikroHub' : name;
  }

  final List<ForumPost> _posts = _seed();

  List<ForumPost> get posts => List.unmodifiable(_posts);

  List<ForumPost> get myPosts => _posts.where((p) => p.isMine).toList();

  void addPost(ForumPost post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  /// Hanya pemilik post yang bisa menghapus.
  void deletePost(ForumPost post) {
    if (!post.isMine) return;
    _posts.remove(post);
    notifyListeners();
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
        isMine: true,
      ),
    );
    notifyListeners();
  }

  /// Hanya pemilik komentar yang bisa menghapus.
  void deleteComment(ForumPost post, ForumComment comment) {
    if (!comment.isMine) return;
    post.comments.remove(comment);
    notifyListeners();
  }

  // ---------- Vendor / toko ----------

  final Set<String> _registeredVendors = {};

  static String _norm(String s) => s.trim().toLowerCase();

  /// Daftarkan nama vendor/penyedia layanan agar muncul sebagai saran
  /// saat menulis review di forum.
  void registerVendors(Iterable<String> names) {
    _registeredVendors.addAll(
      names.map((n) => n.trim()).where((n) => n.isNotEmpty),
    );
  }

  List<String> get vendorNames {
    final map = <String, String>{};
    for (final n in _registeredVendors) {
      map[_norm(n)] = n;
    }
    for (final p in _posts) {
      final v = p.vendorName;
      if (p.category == ForumCategory.review &&
          v != null &&
          v.trim().isNotEmpty) {
        map.putIfAbsent(_norm(v), () => v.trim());
      }
    }
    return map.values.toList()..sort();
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

  static List<ForumPost> _seed() {
    final now = DateTime.now();
    return [
      ForumPost(
        id: 'p5',
        title: 'Bagaimana cara menentukan harga jual produk UMKM?',
        body:
            'Saya baru mulai jualan kue kering. Biaya bahan dan kemasan sudah '
            'dihitung, tapi bingung menentukan margin yang wajar supaya tetap '
            'bersaing. Ada yang punya rumus sederhana?',
        category: ForumCategory.pengalaman,
        author: currentUser,
        createdAt: now.subtract(const Duration(minutes: 40)),
        isMine: true,
        likes: 2,
        comments: [
          ForumComment(
            author: 'Joko Kopi',
            text:
                'Coba hitung HPP dulu, lalu tambah margin 30-50% sesuai '
                'kompetitor di sekitarmu.',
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
            createdAt: now.subtract(const Duration(hours: 1, minutes: 30)),
          ),
          ForumComment(
            author: 'Rina Snack',
            text: 'Terima kasih kak, saya hubungi lewat chat sekarang.',
            createdAt: now.subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      ForumPost(
        id: 'p2',
        title: 'Website company profile selesai 2 minggu, hasilnya memuaskan',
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
        title: 'Desain logo cepat, tapi revisi hanya sekali',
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
// KOMPONEN KECIL (dipakai ulang di semua halaman)
// =====================================================

/// Label kecil berbentuk pil: kategori, vendor, kota, "Anda", "Penulis".
class _Pill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color fg;
  final Color bg;

  const _Pill({
    required this.label,
    required this.fg,
    required this.bg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: fg),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YouBadge extends StatelessWidget {
  const _YouBadge();

  @override
  Widget build(BuildContext context) {
    return const _Pill(label: 'Anda', fg: Colors.white, bg: _tealDark);
  }
}

class _AuthorBadge extends StatelessWidget {
  const _AuthorBadge();

  @override
  Widget build(BuildContext context) {
    return const _Pill(label: 'Penulis', fg: _tealDark, bg: lightCyan);
  }
}

class ForumStarRow extends StatelessWidget {
  final int rating;
  final double size;

  const ForumStarRow({super.key, required this.rating, this.size = 16});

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

/// Baris "siapa": avatar + nama + (badge Anda) + waktu.
class _AuthorHeader extends StatelessWidget {
  final String author;
  final DateTime time;
  final bool isMine;
  final Widget? trailing;

  const _AuthorHeader({
    required this.author,
    required this.time,
    required this.isMine,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: isMine ? _tealDark : lightCyan,
          child: Text(
            author.isNotEmpty ? author[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isMine ? Colors.white : _tealDark,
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
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (isMine) ...[const SizedBox(width: 6), const _YouBadge()],
                ],
              ),
              const SizedBox(height: 1),
              Text(
                forumTimeAgo(time),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Baris "tentang apa": kategori + vendor + rating, atau kota.
class _ContextChips extends StatelessWidget {
  final ForumPost post;

  const _ContextChips({required this.post});

  @override
  Widget build(BuildContext context) {
    final c = post.category;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Pill(label: c.label, icon: c.icon, fg: c.fg, bg: c.bg),
        if (c == ForumCategory.review && post.vendorName != null)
          _Pill(
            label: post.vendorName!,
            icon: Icons.storefront_rounded,
            fg: _muted,
            bg: _neutralChip,
          ),
        if (c == ForumCategory.review && post.rating != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ForumStarRow(rating: post.rating!, size: 14),
              const SizedBox(width: 4),
              Text(
                '${post.rating}/5',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _muted,
                ),
              ),
            ],
          ),
        if (c == ForumCategory.kolaborasi && post.city != null)
          _Pill(
            label: post.city!,
            icon: Icons.location_on_outlined,
            fg: _muted,
            bg: _neutralChip,
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: const Color(0xFF9EA1A3)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =====================================================
// HALAMAN DAFTAR FORUM
// =====================================================

class ForumPage extends StatefulWidget {
  /// Jika diisi, forum hanya menampilkan diskusi tentang vendor/toko ini.
  final String? vendorName;

  const ForumPage({super.key, this.vendorName});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage>
    with SingleTickerProviderStateMixin {
  final ForumStore _store = ForumStore.instance;
  final TextEditingController _searchController = TextEditingController();
  late final TabController _tab;

  ForumCategory? _selectedCategory; // null = Semua
  String _query = '';

  bool get _isVendorMode => widget.vendorName != null;

  /// Tab "Diskusi Saya" aktif (tidak berlaku di mode toko).
  bool get _onlyMine => !_isVendorMode && _tab.index == 1;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tab.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ForumPost> _filteredPosts() {
    final q = _query.trim().toLowerCase();
    return _store.posts.where((post) {
      if (_onlyMine && !post.isMine) return false;

      if (_isVendorMode) {
        final same =
            post.vendorName?.trim().toLowerCase() ==
            widget.vendorName!.trim().toLowerCase();
        if (!same) return false;
      }

      if (_selectedCategory != null && post.category != _selectedCategory) {
        return false;
      }

      if (q.isEmpty) return true;
      return post.title.toLowerCase().contains(q) ||
          post.body.toLowerCase().contains(q) ||
          (post.vendorName?.toLowerCase().contains(q) ?? false) ||
          (post.city?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _openCreate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostPage(
          initialCategory: _selectedCategory,
          vendorName: widget.vendorName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final posts = _filteredPosts();
        final myCount = _store.myPosts.length;

        return Scaffold(
          backgroundColor: _pageBg,
          appBar: AppBar(
            title: Text(_isVendorMode ? 'Diskusi Toko' : 'Forum Diskusi'),
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            bottom: _isVendorMode
                ? null
                : TabBar(
                    controller: _tab,
                    indicatorColor: Colors.white,
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: Colors.white,
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelColor: Colors.white,
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: [
                      const Tab(text: 'Semua Diskusi'),
                      Tab(text: 'Diskusi Saya ($myCount)'),
                    ],
                  ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openCreate,
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_rounded),
            label: Text(_isVendorMode ? 'Tulis Ulasan' : 'Buat Post'),
          ),
          body: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildList(posts)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Cari topik, vendor, atau kota...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, size: 22),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
              isDense: true,
              filled: true,
              fillColor: lightCyan.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (_isVendorMode)
            _buildVendorBanner()
          else
            SizedBox(
              height: 34,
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
          if (_onlyMine) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 15, color: _muted),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Hanya menampilkan diskusi yang Anda buat.',
                    style: TextStyle(fontSize: 11.5, color: _muted),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVendorBanner() {
    final name = widget.vendorName!;
    final avg = _store.averageRatingFor(name);
    final count = _store.reviewsFor(name).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightCyan,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_rounded, size: 22, color: _tealDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _tealDark,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (avg != null) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFFFB300),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${avg.toStringAsFixed(1)} · $count ulasan di forum',
                        style: const TextStyle(fontSize: 11.5, color: _muted),
                      ),
                    ] else
                      const Text(
                        'Belum ada ulasan di forum',
                        style: TextStyle(fontSize: 11.5, color: _muted),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({required String label, required ForumCategory? category}) {
    final selected = _selectedCategory == category;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedCategory = category),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 12,
          color: selected ? Colors.white : textColor,
        ),
        selectedColor: primaryColor,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? primaryColor : lightCyan),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _buildList(List<ForumPost> posts) {
    if (posts.isEmpty) {
      if (_isVendorMode && _query.isEmpty) {
        return _EmptyState(
          icon: Icons.forum_outlined,
          title: 'Belum ada diskusi tentang toko ini',
          message: 'Jadilah yang pertama membagikan pengalaman Anda.',
          actionLabel: 'Tulis Ulasan',
          onAction: _openCreate,
        );
      }
      if (_onlyMine && _query.isEmpty && _selectedCategory == null) {
        return _EmptyState(
          icon: Icons.edit_note_rounded,
          title: 'Anda belum membuat diskusi',
          message: 'Diskusi yang Anda buat akan muncul di sini.',
          actionLabel: 'Buat Diskusi',
          onAction: _openCreate,
        );
      }
      return const _EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Diskusi tidak ditemukan',
        message: 'Coba kata kunci atau kategori lain.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      itemCount: posts.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              _onlyMine
                  ? '${posts.length} diskusi milik Anda'
                  : '${posts.length} diskusi · terbaru di atas',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF50565C),
              ),
            ),
          );
        }

        final post = posts[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PostCard(
            post: post,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ForumDetailPage(post: post)),
              );
            },
            onLike: () => _store.toggleLike(post),
            onDelete: post.isMine
                ? () => confirmDeletePost(context, post)
                : null,
          ),
        );
      },
    );
  }
}

// =====================================================
// KARTU POST
//   urutan: siapa -> apa (judul) -> tentang apa (chip) -> isi -> aksi
// =====================================================

class _PostCard extends StatelessWidget {
  final ForumPost post;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback? onDelete;

  const _PostCard({
    required this.post,
    required this.onTap,
    required this.onLike,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final mine = post.isMine;

    return Material(
      color: mine ? const Color(0xFFF2FBFB) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: mine ? primaryColor : const Color(0xFFE6E8EA),
          width: mine ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. SIAPA
              _AuthorHeader(
                author: post.author,
                time: post.createdAt,
                isMine: mine,
                trailing: onDelete == null
                    ? null
                    : SizedBox(
                        width: 32,
                        height: 32,
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          tooltip: 'Opsi',
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            size: 20,
                            color: Colors.grey,
                          ),
                          onSelected: (_) => onDelete!(),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'hapus',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Hapus post',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 10),

              // 2. METADATA KATEGORI
              _ContextChips(post: post),
              const SizedBox(height: 10),

              // 3. JUDUL
              Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),

              // 4. ISI
              Text(
                post.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 6),
              const Divider(height: 1),

              // 5. AKSI
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onLike,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 2,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            post.liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: post.liked ? Colors.redAccent : Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${post.likes} suka',
                            style: TextStyle(
                              fontSize: 12,
                              color: post.liked ? Colors.redAccent : _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 17,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${post.comments.length} komentar',
                    style: const TextStyle(fontSize: 12, color: _muted),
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

  Future<void> _deleteComment(ForumComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus komentar?'),
        content: const Text('Komentar Anda akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Ya, hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) _store.deleteComment(widget.post, comment);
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
                    _buildPostBlock(post),
                    const SizedBox(height: 22),
                    Text(
                      'Komentar (${post.comments.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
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
                          child: _CommentTile(
                            comment: comment,
                            isPostAuthor: comment.author == post.author,
                            onDelete: comment.isMine
                                ? () => _deleteComment(comment)
                                : null,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildPostBlock(ForumPost post) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: post.isMine ? const Color(0xFFF2FBFB) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: post.isMine ? primaryColor : const Color(0xFFE6E8EA),
          width: post.isMine ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. SIAPA
          _AuthorHeader(
            author: post.author,
            time: post.createdAt,
            isMine: post.isMine,
          ),
          const SizedBox(height: 14),

          // 2. APA
          Text(
            post.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),

          // 3. TENTANG APA
          _ContextChips(post: post),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),

          // 4. ISI
          Text(
            post.body,
            style: const TextStyle(fontSize: 14, color: textColor, height: 1.7),
          ),
          const SizedBox(height: 16),

          // 5. AKSI
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => _store.toggleLike(post),
                style: OutlinedButton.styleFrom(
                  foregroundColor: post.liked ? Colors.redAccent : primaryColor,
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
                  '${post.likes} suka',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 17,
                color: Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                '${post.comments.length} komentar',
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: lightCyan, width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Berkomentar sebagai ${ForumStore.currentUser}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: _muted),
              ),
              const SizedBox(height: 6),
              Row(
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
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final ForumComment comment;
  final bool isPostAuthor;
  final VoidCallback? onDelete;

  const _CommentTile({
    required this.comment,
    required this.isPostAuthor,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final mine = comment.isMine;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFF2FBFB) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: mine ? primaryColor.withValues(alpha: 0.6) : const Color(0xFFE6E8EA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: mine ? _tealDark : lightCyan,
                child: Text(
                  comment.author.isNotEmpty
                      ? comment.author[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: mine ? Colors.white : _tealDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      comment.author,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    if (mine) const _YouBadge(),
                    if (isPostAuthor) const _AuthorBadge(),
                    Text(
                      forumTimeAgo(comment.createdAt),
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onDelete,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.text,
            style: const TextStyle(fontSize: 13, color: textColor, height: 1.5),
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

  /// Jika diisi (mis. dibuka dari halaman detail toko), kategori otomatis
  /// Review Vendor dan nama vendor terkunci.
  final String? vendorName;

  const CreatePostPage({super.key, this.initialCategory, this.vendorName});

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

  bool get _vendorLocked => widget.vendorName != null;

  @override
  void initState() {
    super.initState();
    if (_vendorLocked) {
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

    ForumStore.instance.addPost(
      ForumPost(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        category: _category,
        author: ForumStore.currentUser,
        createdAt: DateTime.now(),
        isMine: true,
        vendorName: isReview ? _vendorController.text.trim() : null,
        rating: isReview ? _rating : null,
        city: isCollab ? _cityController.text.trim() : null,
      ),
    );

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Post berhasil dipublikasikan'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _stepTitle(int step, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _tealDark,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$step',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryOption(ForumCategory c) {
    final selected = _category == c;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? c.bg : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? c.fg : lightCyan,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _category = c),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(c.icon, color: c.fg),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.label,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.hint,
                        style: const TextStyle(fontSize: 11.5, color: _muted),
                      ),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle_rounded, color: c.fg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVendorField() {
    // Dibuka dari halaman toko: nama vendor terkunci
    if (_vendorLocked) {
      return TextFormField(
        controller: _vendorController,
        readOnly: true,
        decoration: _decoration('Nama vendor / jasa').copyWith(
          suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
        ),
      );
    }

    String? validate(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Nama vendor wajib diisi' : null;

    // Dibuka dari forum: ketik bebas, ada saran dari vendor yang dikenal
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue value) {
        final q = value.text.trim().toLowerCase();
        final names = ForumStore.instance.vendorNames;
        if (q.isEmpty) return names;
        return names.where((n) => n.toLowerCase().contains(q));
      },
      onSelected: (selection) => _vendorController.text = selection,
      fieldViewBuilder: (context, textController, focusNode, onSubmit) {
        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => _vendorController.text = v,
          decoration: _decoration(
            'Nama vendor / jasa',
            hint: 'Pilih dari saran atau ketik nama vendor',
          ),
          validator: validate,
        );
      },
    );
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lightCyan),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lightCyan),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final needsDetail =
        _category == ForumCategory.review ||
        _category == ForumCategory.kolaborasi;
    var step = 1;

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(_vendorLocked ? 'Tulis Ulasan' : 'Buat Post Baru'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Langkah: jenis diskusi
                if (!_vendorLocked) ...[
                  _stepTitle(step++, 'Pilih jenis diskusi'),
                  ...ForumCategory.values.map(_categoryOption),
                  const SizedBox(height: 14),
                ],

                // Langkah: detail khusus kategori
                if (needsDetail) ...[
                  _stepTitle(
                    step++,
                    _category == ForumCategory.review
                        ? 'Vendor yang diulas'
                        : 'Lokasi kolaborasi',
                  ),
                  if (_category == ForumCategory.review) ...[
                    _buildVendorField(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          'Rating',
                          style: TextStyle(fontSize: 14, color: textColor),
                        ),
                        const SizedBox(width: 8),
                        ...List.generate(5, (i) {
                          final filled = i < _rating;
                          return GestureDetector(
                            onTap: () => setState(() => _rating = i + 1),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Icon(
                                filled
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 32,
                                color: filled
                                    ? const Color(0xFFFFB300)
                                    : Colors.grey.shade400,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ] else
                    TextFormField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoration(
                        'Kota / lokasi',
                        hint: 'Contoh: Medan',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Kota wajib diisi'
                          : null,
                    ),
                  const SizedBox(height: 18),
                ],

                // Langkah: isi diskusi
                _stepTitle(step++, 'Tulis diskusi'),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 100,
                  decoration: _decoration('Judul'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Judul minimal 5 karakter'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 6,
                  maxLines: 12,
                  decoration: _decoration(
                    'Isi diskusi',
                    hint:
                        'Ceritakan pengalaman, review, atau ajakan kolaborasi...',
                  ).copyWith(alignLabelWithHint: true),
                  validator: (v) => (v == null || v.trim().length < 15)
                      ? 'Isi minimal 15 karakter'
                      : null,
                ),
                const SizedBox(height: 16),

                // Identitas pengirim
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lightCyan.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: _tealDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Akan diposting sebagai ${ForumStore.currentUser}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: _tealDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Publikasikan'),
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
        'Jika ini sebuah review vendor, ulasan di halaman toko juga ikut hilang.',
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
