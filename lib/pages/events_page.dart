import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'forum_page.dart';
import 'home_page.dart' show primaryColor, lightCyan, textColor;
import 'notification_page.dart' show NotificationCenter, NotificationItem;

const Color _tealDark = Color(0xFF397E82);
const Color _pageBg = Color(0xFFF5F7FA);
const Color _muted = Color(0xFF5F6368);

const List<String> _monthNames = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];
const List<String> _dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

String _formatDate(DateTime d) =>
    '${_dayNames[d.weekday - 1]}, ${d.day} ${_monthNames[d.month - 1]} ${d.year}';

String _formatClock(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// =====================================================
// MODEL
// =====================================================

enum EventCategory {
  workshop('Workshop', Icons.handyman_rounded, Color(0xFF9A5B00)),
  bazar('Bazar UMKM', Icons.storefront_rounded, Color(0xFFC0392B)),
  pelatihan('Pelatihan Digital', Icons.laptop_mac_rounded, Color(0xFF2563A8)),
  kurasi('Kurasi Produk', Icons.verified_rounded, Color(0xFF2E7D45)),
  networking('Networking', Icons.groups_rounded, Color(0xFF5B48B5)),
  seminar('Seminar', Icons.record_voice_over_rounded, Color(0xFF397E82));

  final String label;
  final IconData icon;
  final Color color;

  const EventCategory(this.label, this.icon, this.color);
}

enum EventFormat {
  offline('Offline', Icons.location_on_outlined),
  online('Online', Icons.videocam_outlined),
  hybrid('Hybrid', Icons.devices_outlined);

  final String label;
  final IconData icon;

  const EventFormat(this.label, this.icon);
}

class MikroEvent {
  final String id;
  final String title;
  final String description;
  final EventCategory category;
  final EventFormat format;
  final DateTime start;
  final DateTime end;
  final String organizer;
  final String speaker;
  final String? address;
  final String? meetingLink;
  final int quota;
  final int baseParticipants;

  bool registered;
  bool saved;
  bool reminder;

  MikroEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.format,
    required this.start,
    required this.end,
    required this.organizer,
    required this.speaker,
    this.address,
    this.meetingLink,
    required this.quota,
    required this.baseParticipants,
    this.registered = false,
    this.saved = false,
    this.reminder = false,
  });

  int get remaining => quota - baseParticipants - (registered ? 1 : 0);
  bool get isPast => end.isBefore(DateTime.now());
  String get timeRange => '${_formatClock(start)} - ${_formatClock(end)} WIB';
  String get place => address ?? 'Online';
}

// =====================================================
// STORE (in-memory, mudah diganti backend nanti)
// =====================================================

class EventStore extends ChangeNotifier {
  EventStore._();
  static final EventStore instance = EventStore._();

  final List<MikroEvent> events = _seed()
    ..sort((a, b) => a.start.compareTo(b.start));

  final Set<String> _notified = {};

  void toggleRegistration(MikroEvent event) {
    if (event.isPast || (!event.registered && event.remaining <= 0)) return;
    event.registered = !event.registered;
    if (!event.registered && !event.saved) event.reminder = false;
    notifyListeners();
  }

  void toggleSaved(MikroEvent event) {
    event.saved = !event.saved;
    if (!event.registered && !event.saved) event.reminder = false;
    notifyListeners();
  }

  void setReminder(MikroEvent event, bool value) {
    event.reminder = value;
    notifyListeners();
    if (value) checkReminders();
  }

  /// Pengingat lokal di dalam aplikasi: event yang dimulai dalam 24 jam
  /// dimasukkan ke halaman Notifikasi (sekali per event).
  void checkReminders() {
    final now = DateTime.now();
    for (final e in events) {
      final soon = e.start.isAfter(now) &&
          e.start.difference(now) <= const Duration(hours: 24);
      if (e.reminder && soon && _notified.add(e.id)) {
        NotificationCenter.instance.addNotification(
          NotificationItem(
            id: 'event-${e.id}',
            title: 'Pengingat Event',
            message: '${e.title} dimulai ${_formatDate(e.start)}, '
                '${e.timeRange}.',
            createdAt: now,
            icon: Icons.event_available_rounded,
            iconColor: _tealDark,
            category: 'Informasi',
          ),
        );
      }
    }
  }

  static List<MikroEvent> _seed() {
    final today = DateTime.now();
    // Tanggal relatif terhadap hari ini supaya data contoh selalu relevan.
    DateTime at(int days, int hour) =>
        DateTime(today.year, today.month, today.day + days, hour);

    MikroEvent event(
      String id,
      String title,
      EventCategory category,
      EventFormat format,
      int days,
      int hour,
      String organizer,
      String speaker,
      int quota,
      int participants,
      String description, {
      String? address,
      String? link,
    }) {
      return MikroEvent(
        id: id,
        title: title,
        category: category,
        format: format,
        start: at(days, hour),
        end: at(days, hour + 3),
        organizer: organizer,
        speaker: speaker,
        quota: quota,
        baseParticipants: participants,
        description: description,
        address: address,
        meetingLink: link,
      );
    }

    return [
      event(
        'e1', 'Workshop Foto Produk dengan Ponsel',
        EventCategory.workshop, EventFormat.offline, 1, 9,
        'FotoProduk Studio', 'Tim FotoProduk Studio', 30, 22,
        'Praktik langsung mengatur cahaya, latar, dan komposisi agar foto '
            'produk lebih menarik di marketplace. Bawa ponsel dan 2-3 produk.',
        address: 'Aula UMKM Center, Jl. Contoh No. 10, Medan',
      ),
      event(
        'e2', 'Pelatihan SEO untuk Toko Online',
        EventCategory.pelatihan, EventFormat.online, 3, 13,
        'RankUp Digital', 'Tim RankUp Digital', 100, 64,
        'Belajar riset kata kunci dan menulis judul produk agar toko lebih '
            'mudah ditemukan di mesin pencari.',
        link: 'https://meet.example.com/seo-umkm',
      ),
      event(
        'e3', 'Bazar UMKM Akhir Pekan',
        EventCategory.bazar, EventFormat.offline, 6, 10,
        'Komunitas UMKM Medan', 'Panitia Bazar', 50, 50,
        'Bazar produk lokal: kuliner, kriya, dan fesyen. Terbuka untuk pelaku '
            'UMKM yang ingin membuka stan.',
        address: 'Lapangan Contoh, Medan',
      ),
      event(
        'e4', 'Kurasi Produk Siap Ekspor',
        EventCategory.kurasi, EventFormat.hybrid, 10, 9,
        'Forum Kurator Lokal', 'Tim Kurator', 25, 11,
        'Sesi penilaian kemasan, legalitas, dan konsistensi mutu produk '
            'sebelum masuk pasar yang lebih luas.',
        address: 'Gedung Serbaguna Contoh, Medan',
        link: 'https://meet.example.com/kurasi',
      ),
      event(
        'e5', 'Networking Night Pelaku Usaha',
        EventCategory.networking, EventFormat.offline, 14, 18,
        'Komunitas UMKM Medan', 'Para pelaku UMKM', 40, 19,
        'Kenalan, tukar pengalaman, dan cari mitra kolaborasi bisnis lokal.',
        address: 'Kafe Contoh, Medan',
      ),
      event(
        'e6', 'Seminar Desain Kemasan yang Menjual',
        EventCategory.seminar, EventFormat.hybrid, 35, 10,
        'BungkusBrand', 'Tim BungkusBrand', 80, 33,
        'Memahami bahan, label, dan desain kemasan yang sesuai target pasar.',
        address: 'Ruang Seminar Contoh, Deli Serdang',
        link: 'https://meet.example.com/kemasan',
      ),
      event(
        'e7', 'Pelatihan Keamanan Akun Usaha',
        EventCategory.pelatihan, EventFormat.online, -5, 14,
        'CyberCerdas', 'Tim CyberCerdas', 60, 48,
        'Mengamankan akun bisnis dari phishing dan pencurian kata sandi.',
        link: 'https://meet.example.com/keamanan',
      ),
    ];
  }
}

// =====================================================
// HALAMAN KALENDER EVENT
// =====================================================

enum _MineFilter { all, registered, saved }

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final EventStore _store = EventStore.instance;
  final TextEditingController _search = TextEditingController();

  bool _loading = true;
  bool _mineTab = false;
  bool _calendarView = false;
  _MineFilter _mineFilter = _MineFilter.all;
  EventCategory? _category;
  DateTime? _month; // null = semua bulan
  DateTime? _date; // null = semua tanggal

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Simulasi pengambilan data; ganti dengan panggilan API nanti.
  Future<void> _load() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _store.checkReminders();
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Semua filter kecuali bulan/tanggal (dipakai juga untuk titik kalender).
  List<MikroEvent> get _matching {
    final q = _search.text.trim().toLowerCase();
    return _store.events.where((e) {
      if (_mineTab) {
        final mine = switch (_mineFilter) {
          _MineFilter.all => e.registered || e.saved,
          _MineFilter.registered => e.registered,
          _MineFilter.saved => e.saved,
        };
        if (!mine) return false;
      }
      if (_category != null && e.category != _category) return false;
      if (q.isEmpty) return true;
      return [e.title, e.organizer, e.place, e.speaker, e.category.label]
          .any((text) => text.toLowerCase().contains(q));
    }).toList();
  }

  List<MikroEvent> get _visible {
    return _matching.where((e) {
      if (_date != null) return _sameDay(e.start, _date!);
      if (_month != null) {
        return e.start.year == _month!.year && e.start.month == _month!.month;
      }
      // Tanpa filter waktu: event yang sudah lewat disembunyikan,
      // kecuali di "Event Saya".
      return _mineTab || !e.isPast;
    }).toList();
  }

  void _setView(bool calendar) {
    setState(() {
      _calendarView = calendar;
      final now = DateTime.now();
      if (calendar) {
        final base = _date ?? _month ?? now;
        _month = DateTime(base.year, base.month);
      }
    });
  }

  void _shiftMonth(int step) {
    final base = _month ?? _date ?? DateTime.now();
    setState(() {
      _month = DateTime(base.year, base.month + step);
      _date = null;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _month = DateTime(picked.year, picked.month);
    });
  }

  void _resetFilters() {
    _search.clear();
    setState(() {
      _category = null;
      _date = null;
      _month = _calendarView
          ? DateTime(DateTime.now().year, DateTime.now().month)
          : null;
      _mineFilter = _MineFilter.all;
    });
  }

  void _showAll() {
    _search.clear();
    setState(() {
      _mineTab = false;
      _calendarView = false;
      _category = null;
      _date = null;
      _month = null;
      _mineFilter = _MineFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text('Kalender Event'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final events = _visible;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _buildFilters(),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: primaryColor),
                      SizedBox(height: 12),
                      Text('Memuat event...', style: TextStyle(color: _muted)),
                    ],
                  ),
                )
              else ...[
                if (_calendarView) _buildCalendar(),
                if (events.isEmpty)
                  _buildEmpty()
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                    child: Text(
                      _date != null
                          ? '${events.length} event pada ${_formatDate(_date!)}'
                          : '${events.length} event',
                      style: const TextStyle(fontSize: 12, color: _muted),
                    ),
                  ),
                  ...events.map(
                    (e) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _EventCard(event: e),
                    ),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters() {
    final shown = _month;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Semua Event')),
                ButtonSegment(value: true, label: Text('Event Saya')),
              ],
              selected: {_mineTab},
              onSelectionChanged: (v) => setState(() => _mineTab = v.first),
            ),
          ),
          if (_mineTab) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  _chip('Semua', _mineFilter == _MineFilter.all,
                      () => _mineFilter = _MineFilter.all),
                  _chip('Terdaftar', _mineFilter == _MineFilter.registered,
                      () => _mineFilter = _MineFilter.registered),
                  _chip('Disimpan', _mineFilter == _MineFilter.saved,
                      () => _mineFilter = _MineFilter.saved),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari judul, penyelenggara, lokasi...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => setState(_search.clear),
                    ),
              isDense: true,
              filled: true,
              fillColor: lightCyan.withValues(alpha: 0.45),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in <EventCategory?>[null, ...EventCategory.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _chip(c?.label ?? 'Semua', _category == c,
                        () => _category = c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  shown == null
                      ? 'Semua bulan'
                      : '${_monthNames[shown.month - 1]} ${shown.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
              IconButton(
                tooltip: 'Pilih tanggal',
                visualDensity: VisualDensity.compact,
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded, color: _tealDark),
              ),
              IconButton(
                tooltip: _calendarView ? 'Tampilan daftar' : 'Tampilan bulan',
                visualDensity: VisualDensity.compact,
                onPressed: () => _setView(!_calendarView),
                icon: Icon(
                  _calendarView
                      ? Icons.view_agenda_outlined
                      : Icons.calendar_view_month_rounded,
                  color: _tealDark,
                ),
              ),
            ],
          ),
          if (_date != null || (!_calendarView && _month != null))
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                label: Text(
                  _date != null ? _formatDate(_date!) : 'Filter bulan aktif',
                  style: const TextStyle(fontSize: 11),
                ),
                onDeleted: () => setState(() {
                  _date = null;
                  if (!_calendarView) _month = null;
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback apply) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(apply),
      labelStyle: TextStyle(
        fontSize: 11,
        color: selected ? Colors.white : textColor,
      ),
      selectedColor: _tealDark,
      backgroundColor: Colors.white,
      side: const BorderSide(color: lightCyan),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildCalendar() {
    final month = _month ?? DateTime(DateTime.now().year, DateTime.now().month);
    final leading = DateTime(month.year, month.month).weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final eventDays = _matching
        .where((e) =>
            e.start.year == month.year && e.start.month == month.month)
        .map((e) => e.start.day)
        .toSet();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final name in _dayNames)
                Expanded(
                  child: Center(
                    child: Text(name,
                        style: const TextStyle(fontSize: 11, color: _muted)),
                  ),
                ),
            ],
          ),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            padding: const EdgeInsets.only(top: 6),
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.15,
            children: [
              for (var i = 0; i < leading; i++) const SizedBox.shrink(),
              for (var day = 1; day <= days; day++)
                _dayCell(
                  DateTime(month.year, month.month, day),
                  eventDays.contains(day),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayCell(DateTime day, bool hasEvent) {
    final selected = _date != null && _sameDay(day, _date!);
    final today = _sameDay(day, DateTime.now());
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => setState(() {
        _date = selected ? null : day;
        _month = DateTime(day.year, day.month);
      }),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selected ? _tealDark : null,
          borderRadius: BorderRadius.circular(8),
          border: today ? Border.all(color: primaryColor) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : textColor,
              ),
            ),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: !hasEvent
                    ? Colors.transparent
                    : selected
                        ? Colors.white
                        : _tealDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.event_busy_rounded, size: 56, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            _date != null
                ? 'Tidak ada event pada ${_formatDate(_date!)}'
                : _mineTab
                    ? 'Belum ada event yang sesuai di Event Saya'
                    : 'Tidak ada event yang sesuai',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: _resetFilters,
                child: const Text('Reset filter'),
              ),
              FilledButton(
                onPressed: _showAll,
                style: FilledButton.styleFrom(backgroundColor: _tealDark),
                child: const Text('Lihat semua event'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================
// KARTU EVENT
// =====================================================

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _eventBadges(MikroEvent e) => [
      _Badge(e.category.icon, e.category.label, e.category.color),
      _Badge(e.format.icon, e.format.label, _muted),
      if (e.registered)
        const _Badge(Icons.check_circle_rounded, 'Terdaftar', Color(0xFF2E7D45)),
      if (e.saved)
        const _Badge(Icons.bookmark_rounded, 'Disimpan', Color(0xFF9A5B00)),
      if (e.isPast) const _Badge(Icons.history_rounded, 'Selesai', _muted),
    ];

class _EventCard extends StatelessWidget {
  final MikroEvent event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 76,
                decoration: BoxDecoration(
                  color: event.category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(event.category.icon,
                    color: event.category.color, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatDate(event.start)}\n${event.timeRange}',
                      style: const TextStyle(fontSize: 11.5, color: _muted),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _eventBadges(event),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.remaining > 0
                          ? 'Sisa kuota: ${event.remaining} dari ${event.quota}'
                          : 'Kuota penuh',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: event.remaining > 0 ? _tealDark : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: event.saved ? 'Hapus simpanan' : 'Simpan event',
                visualDensity: VisualDensity.compact,
                onPressed: () => EventStore.instance.toggleSaved(event),
                icon: Icon(
                  event.saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: _tealDark,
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
// DETAIL EVENT
// =====================================================

class EventDetailPage extends StatelessWidget {
  final MikroEvent event;

  const EventDetailPage({super.key, required this.event});

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _toggleRegistration(BuildContext context) async {
    if (event.registered) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Batalkan pendaftaran?'),
          content: Text(event.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Tidak'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Ya, batalkan'),
            ),
          ],
        ),
      );
      if (yes != true || !context.mounted) return;
    }
    EventStore.instance.toggleRegistration(event);
    _message(
      context,
      event.registered ? 'Pendaftaran berhasil' : 'Pendaftaran dibatalkan',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = EventStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final isVendor =
            ForumStore.instance.registeredVendor(event.organizer) != null;
        final canRegister =
            !event.isPast && (event.registered || event.remaining > 0);

        return Scaffold(
          backgroundColor: _pageBg,
          appBar: AppBar(
            title: const Text('Detail Event'),
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: event.saved ? 'Hapus simpanan' : 'Simpan event',
                onPressed: () => store.toggleSaved(event),
                icon: Icon(
                  event.saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: canRegister
                    ? () => _toggleRegistration(context)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      event.registered ? Colors.redAccent : _tealDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  event.isPast
                      ? 'Event sudah berakhir'
                      : event.registered
                          ? 'Batalkan Pendaftaran'
                          : event.remaining > 0
                              ? 'Daftar Event'
                              : 'Kuota Penuh',
                ),
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: event.category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(event.category.icon,
                    size: 72, color: event.category.color),
              ),
              const SizedBox(height: 14),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: _eventBadges(event)),
              const SizedBox(height: 14),
              _section('Jadwal & kuota', [
                Text('${_formatDate(event.start)}, ${event.timeRange}'),
                const SizedBox(height: 4),
                Text('Sisa kuota: ${event.remaining} dari ${event.quota}'),
              ]),
              _section('Deskripsi', [
                Text(event.description, style: const TextStyle(height: 1.5)),
              ]),
              _section('Narasumber & penyelenggara', [
                Text('Narasumber: ${event.speaker}'),
                const SizedBox(height: 4),
                Text('Penyelenggara: ${event.organizer}'),
                if (isVendor) ...[
                  const SizedBox(height: 10),
                  VendorReviewButton(vendorName: event.organizer),
                ],
              ]),
              _section('Lokasi', [
                if (event.address != null) Text(event.address!),
                if (event.meetingLink != null) ...[
                  if (event.address != null) const SizedBox(height: 8),
                  if (!event.registered)
                    const Text(
                      'Tautan meeting tampil setelah Anda mendaftar.',
                      style: TextStyle(color: _muted),
                    )
                  else
                    Row(
                      children: [
                        Expanded(child: SelectableText(event.meetingLink!)),
                        IconButton(
                          tooltip: 'Salin tautan',
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: event.meetingLink!),
                            );
                            _message(context, 'Tautan disalin');
                          },
                        ),
                      ],
                    ),
                ],
              ]),
              if ((event.registered || event.saved) && !event.isPast)
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: SwitchListTile(
                    title: const Text('Ingatkan saya'),
                    subtitle: const Text(
                      'Muncul di Notifikasi 24 jam sebelum event',
                    ),
                    value: event.reminder,
                    onChanged: (v) => store.setReminder(event, v),
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ForumPage(
                      eventName: event.title,
                      initialCategory: event.category ==
                              EventCategory.networking
                          ? ForumCategory.kolaborasi
                          : ForumCategory.pengalaman,
                    ),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _tealDark,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.forum_outlined),
                label: const Text('Buka Diskusi Event'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}
