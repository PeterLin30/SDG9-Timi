import 'package:flutter/material.dart';

import '../services/order_service.dart';

/// Data contoh per kategori (prototype). Sesuaikan jika perlu.
const Map<String, List<String>> _info = {
  // kategori: [penjelasan, tahapan, persiapan]
  'Web': [
    'Pengerjaan website dimulai dari pengumpulan kebutuhan, dilanjutkan desain, pembuatan, dan pengujian di HP maupun komputer.',
    'Diskusi kebutuhan > Desain tampilan > Pembuatan > Pengujian > Serah terima',
    'Nama dan logo usaha, teks profil, foto produk, serta contoh website yang disukai.',
  ],
  'Mobile': [
    'Pengerjaan aplikasi dimulai dari analisis alur usaha, dilanjutkan desain layar, pengembangan, dan uji coba di perangkat.',
    'Analisis alur > Desain layar > Pengembangan > Uji coba > Serah terima',
    'Daftar fitur utama, data produk, logo usaha, dan contoh aplikasi acuan.',
  ],
  'Cyber': [
    'Layanan keamanan dilakukan setelah pemilik sistem memberi izin, lalu diperiksa, ditangani, dan dilaporkan hasilnya.',
    'Persetujuan akses > Pemeriksaan > Penanganan > Laporan',
    'Alamat website atau server, izin pemeriksaan, dan akses yang diperlukan.',
  ],
  'Graphic': [
    'Desain dibuat dari arahan gaya usaha, diajukan sebagai konsep awal, lalu disempurnakan sebelum file akhir dikirim.',
    'Arahan desain > Konsep awal > Revisi > File akhir',
    'Nama usaha, warna pilihan, logo lama (jika ada), dan referensi desain.',
  ],
  'Digital': [
    'Layanan digital disusun berdasarkan target pelanggan, dikerjakan sesuai rencana, lalu hasilnya dilaporkan.',
    'Penentuan target > Perencanaan > Pelaksanaan > Laporan',
    'Akun media sosial atau website, foto produk, dan target promosi.',
  ],
  'Bisnis': [
    'Pendampingan diawali pemetaan kondisi usaha, dilanjutkan analisis dan penyusunan rekomendasi yang bisa dijalankan.',
    'Pemetaan usaha > Diskusi > Analisis > Rekomendasi',
    'Gambaran usaha, catatan penjualan atau biaya, dan kendala yang dihadapi.',
  ],
};


class _ServiceDetail {
  final String description;
  final String steps;
  final String prepare;
  final int days;
  final List<String> needs;

  const _ServiceDetail(
    this.description,
    this.steps,
    this.prepare,
    this.days,
    this.needs,
  );
}

/// Data contoh per layanan (prototype). Kunci = nama layanan.
/// Layanan yang belum terdaftar memakai teks per kategori di atas.
const Map<String, _ServiceDetail> _serviceDetail = {
  // Web
  'Website Company Profile': _ServiceDetail(
    'Website profil usaha berisi halaman beranda, tentang, layanan, dan kontak agar usaha tampil profesional di internet.',
    'Diskusi kebutuhan > Desain tampilan > Pembuatan halaman > Pengujian > Serah terima',
    'Nama dan logo usaha, teks profil, foto usaha atau produk, dan kontak.',
    14,
    ['Halaman tentang usaha', 'Galeri foto', 'Formulir kontak'],
  ),
  'Toko Online UMKM': _ServiceDetail(
    'Toko online dengan katalog produk, keranjang, dan alur pemesanan yang bisa dipakai pelanggan dari HP.',
    'Diskusi kebutuhan > Desain toko > Input produk > Pengujian pemesanan > Serah terima',
    'Daftar produk, harga, foto produk, dan informasi pengiriman.',
    21,
    ['Katalog produk', 'Keranjang belanja', 'Pembayaran online'],
  ),
  'Landing Page Promosi': _ServiceDetail(
    'Satu halaman promosi yang fokus mengajak pengunjung membeli atau menghubungi usaha.',
    'Tentukan tujuan promosi > Desain halaman > Pembuatan > Pengujian > Serah terima',
    'Materi promosi, foto produk, penawaran, dan nomor WhatsApp.',
    7,
    ['Tombol WhatsApp', 'Penawaran promo', 'Testimoni'],
  ),
  'Website Booking dan Reservasi': _ServiceDetail(
    'Website agar pelanggan bisa memilih jadwal dan memesan layanan sendiri tanpa chat satu per satu.',
    'Diskusi alur booking > Desain > Pembuatan jadwal > Pengujian > Serah terima',
    'Daftar layanan, jam operasional, kapasitas, dan kontak admin.',
    21,
    ['Jadwal reservasi', 'Notifikasi pesanan', 'Daftar layanan'],
  ),
  'Perbaikan dan Maintenance Website': _ServiceDetail(
    'Perbaikan masalah pada website yang sudah ada, seperti error, tampilan rusak, atau pembaruan konten.',
    'Pemeriksaan masalah > Perbaikan > Pengujian > Laporan perbaikan',
    'Alamat website, akses admin, dan daftar masalah yang dialami.',
    7,
    ['Perbaiki error', 'Perbarui konten', 'Percepat website'],
  ),
  // Cyber
  'Audit Keamanan Website': _ServiceDetail(
    'Pemeriksaan celah keamanan website dengan izin pemilik, hasilnya dilaporkan beserta saran perbaikan.',
    'Persetujuan akses > Pemeriksaan > Analisis temuan > Laporan dan saran',
    'Alamat website, izin pemeriksaan, dan akses yang dibutuhkan.',
    7,
    ['Cek celah keamanan', 'Laporan temuan', 'Saran perbaikan'],
  ),
  'Setup SSL dan HTTPS': _ServiceDetail(
    'Pemasangan sertifikat SSL agar website memakai HTTPS dan tampil aman di browser.',
    'Pemeriksaan domain > Pemasangan sertifikat > Pengalihan ke HTTPS > Pengujian',
    'Nama domain dan akses ke hosting atau server.',
    3,
    ['Pasang sertifikat', 'Alihkan ke HTTPS', 'Pengujian ulang'],
  ),
  'Backup dan Pemulihan Data': _ServiceDetail(
    'Pengaturan cadangan data berkala dan uji pemulihan agar data usaha aman jika terjadi gangguan.',
    'Pendataan data penting > Pengaturan backup > Uji pemulihan > Panduan penggunaan',
    'Daftar data penting, lokasi penyimpanan, dan akses sistem.',
    5,
    ['Backup otomatis', 'Uji pemulihan', 'Panduan singkat'],
  ),
  'Security Awareness UMKM': _ServiceDetail(
    'Pelatihan singkat agar pemilik dan karyawan mengenali penipuan online, phishing, dan kebiasaan password yang aman.',
    'Penjajakan kebutuhan > Penyusunan materi > Sesi pelatihan > Evaluasi',
    'Jumlah peserta, jadwal pelatihan, dan contoh kendala keamanan yang pernah terjadi.',
    7,
    ['Materi phishing', 'Kebiasaan password', 'Tanya jawab'],
  ),
  'Konfigurasi Firewall Dasar': _ServiceDetail(
    'Pengaturan aturan firewall dasar untuk membatasi akses yang tidak diperlukan ke server atau jaringan usaha.',
    'Persetujuan akses > Pemetaan layanan > Pengaturan aturan > Pengujian > Dokumentasi',
    'Akses server atau router, daftar layanan yang dipakai, dan izin konfigurasi.',
    5,
    ['Batasi akses', 'Blokir port tidak perlu', 'Dokumentasi aturan'],
  ),
  // Graphic
  'Desain Logo UMKM': _ServiceDetail(
    'Pembuatan logo sesuai karakter usaha, lengkap dengan file untuk digital dan cetak.',
    'Arahan desain > Konsep awal > Revisi > File akhir',
    'Nama usaha, warna pilihan, logo lama (jika ada), dan contoh logo yang disukai.',
    5,
    ['Logo baru', 'Variasi warna', 'File siap cetak'],
  ),
  'Desain Feed Instagram': _ServiceDetail(
    'Template desain feed yang seragam agar akun usaha tampil rapi dan mudah dikenali.',
    'Arahan gaya > Konsep awal > Revisi > File akhir',
    'Logo, warna usaha, foto produk, dan contoh isi postingan.',
    5,
    ['Template feed', 'Postingan promo', 'Cover highlight'],
  ),
  'Desain Banner dan Spanduk': _ServiceDetail(
    'Desain banner atau spanduk dengan ukuran sesuai kebutuhan cetak.',
    'Arahan desain > Konsep awal > Revisi > File siap cetak',
    'Teks yang dicantumkan, logo, ukuran cetak, dan kontak usaha.',
    4,
    ['Ukuran cetak', 'Teks promosi', 'File siap cetak'],
  ),
  'Desain Kemasan Produk': _ServiceDetail(
    'Desain kemasan yang menampilkan identitas usaha dan informasi produk, siap diberikan ke percetakan.',
    'Arahan desain > Konsep awal > Revisi > File siap cetak',
    'Ukuran kemasan, logo, komposisi atau informasi produk, dan referensi desain.',
    10,
    ['Label produk', 'Informasi komposisi', 'File siap cetak'],
  ),
  'Desain Company Profile': _ServiceDetail(
    'Desain dokumen profil usaha yang rapi untuk dikirim ke calon pelanggan atau mitra.',
    'Pengumpulan materi > Konsep awal > Revisi > File akhir',
    'Teks profil, logo, foto usaha, dan daftar layanan atau produk.',
    7,
    ['Profil usaha', 'Daftar layanan', 'Format PDF'],
  ),
  // Digital
  'Paket Kelola Instagram': _ServiceDetail(
    'Pengelolaan akun Instagram usaha secara rutin, dari rencana konten, unggahan, sampai laporan.',
    'Penentuan target > Rencana konten > Unggahan rutin > Laporan',
    'Akses akun Instagram, foto produk, dan target promosi.',
    30,
    ['Konten rutin', 'Balas komentar', 'Laporan bulanan'],
  ),
  'Optimasi SEO Website': _ServiceDetail(
    'Penyesuaian website agar lebih mudah ditemukan di Google lewat kata kunci dan perbaikan teknis.',
    'Analisis kata kunci > Perbaikan halaman > Perbaikan teknis > Laporan',
    'Alamat website, akses admin, dan kata kunci yang diinginkan.',
    14,
    ['Riset kata kunci', 'Perbaiki judul halaman', 'Laporan hasil'],
  ),
  'Iklan Digital Meta Ads': _ServiceDetail(
    'Pembuatan dan pengelolaan iklan Facebook dan Instagram sesuai target pelanggan.',
    'Penentuan target > Pembuatan materi iklan > Penayangan > Laporan',
    'Akun Meta bisnis, materi promosi, target pelanggan, dan anggaran iklan.',
    14,
    ['Tambah pelanggan', 'Materi iklan', 'Laporan hasil'],
  ),
  'Foto Produk untuk Marketplace': _ServiceDetail(
    'Pemotretan dan penyuntingan foto produk agar menarik di marketplace.',
    'Persiapan produk > Pemotretan > Penyuntingan > Pengiriman file',
    'Produk yang akan difoto, jumlah produk, dan contoh gaya foto.',
    5,
    ['Foto latar putih', 'Foto suasana', 'Penyuntingan'],
  ),
  'Pembuatan Konten Promosi': _ServiceDetail(
    'Pembuatan materi promosi berupa gambar atau video pendek untuk media sosial.',
    'Penentuan target > Perencanaan > Pembuatan konten > Laporan',
    'Foto atau video produk, pesan promosi, dan akun media sosial.',
    7,
    ['Gambar promosi', 'Video pendek', 'Caption'],
  ),
  // Bisnis
  'Konsultasi Pengembangan UMKM': _ServiceDetail(
    'Sesi konsultasi untuk memetakan kondisi usaha dan menyusun langkah pengembangan.',
    'Pemetaan usaha > Diskusi > Analisis > Rekomendasi',
    'Gambaran usaha, catatan penjualan, dan kendala yang dihadapi.',
    7,
    ['Strategi penjualan', 'Keuangan usaha', 'Branding'],
  ),
  'Penyusunan Business Plan': _ServiceDetail(
    'Penyusunan dokumen rencana bisnis berisi analisis pasar, strategi, dan proyeksi keuangan.',
    'Pemetaan usaha > Pengumpulan data > Penyusunan dokumen > Revisi',
    'Gambaran usaha, data penjualan atau biaya, dan target yang ingin dicapai.',
    14,
    ['Analisis pasar', 'Proyeksi keuangan', 'Rencana pemasaran'],
  ),
  'Pendampingan Branding UMKM': _ServiceDetail(
    'Pendampingan membangun identitas usaha, dari nama, pesan, sampai tampilan agar mudah diingat.',
    'Pemetaan usaha > Diskusi > Penyusunan arahan branding > Rekomendasi',
    'Gambaran usaha, target pelanggan, dan materi branding yang sudah ada.',
    14,
    ['Identitas usaha', 'Pesan utama', 'Panduan tampilan'],
  ),
  'Analisis Keuangan Usaha': _ServiceDetail(
    'Pemeriksaan catatan keuangan untuk melihat untung rugi, arus kas, dan peluang penghematan.',
    'Pengumpulan catatan > Analisis > Diskusi > Rekomendasi',
    'Catatan penjualan dan biaya, serta daftar utang piutang jika ada.',
    7,
    ['Untung rugi', 'Arus kas', 'Saran penghematan'],
  ),
  'Konsultasi Strategi Penjualan': _ServiceDetail(
    'Konsultasi menyusun cara menambah penjualan, dari menentukan target pelanggan sampai rencana promosi.',
    'Pemetaan penjualan > Diskusi > Analisis > Rencana tindakan',
    'Data penjualan, produk andalan, dan kendala penjualan saat ini.',
    7,
    ['Target pelanggan', 'Rencana promosi', 'Harga produk'],
  ),
  // Mobile
  'Pembuatan Aplikasi Android': _ServiceDetail(
    'Pembuatan aplikasi Android sesuai alur usaha, dari analisis sampai uji coba di perangkat.',
    'Analisis alur > Desain layar > Pengembangan > Uji coba > Serah terima',
    'Daftar fitur utama, data produk, logo usaha, dan contoh aplikasi acuan.',
    30,
    ['Daftar produk', 'Login pengguna', 'Notifikasi'],
  ),
  'Aplikasi Kasir (POS) Mobile': _ServiceDetail(
    'Aplikasi kasir di HP untuk mencatat penjualan, stok, dan laporan harian.',
    'Analisis alur kasir > Desain layar > Pengembangan > Uji coba > Serah terima',
    'Daftar produk dan harga, data stok, dan contoh nota atau struk.',
    30,
    ['Catat penjualan', 'Stok barang', 'Laporan harian'],
  ),
  'UI/UX Design Aplikasi Mobile': _ServiceDetail(
    'Perancangan tampilan dan alur layar aplikasi mobile dalam bentuk desain, bukan aplikasi jadi.',
    'Riset kebutuhan > Alur layar > Desain tampilan > Revisi > File desain',
    'Daftar fitur, gambaran pengguna, dan contoh aplikasi acuan.',
    14,
    ['Alur layar', 'Desain tampilan', 'Prototype'],
  ),
  'Maintenance Aplikasi': _ServiceDetail(
    'Perawatan aplikasi yang sudah berjalan, mencakup perbaikan error dan pembaruan kecil.',
    'Pemeriksaan masalah > Perbaikan > Uji coba > Laporan',
    'Aplikasi atau kode sumber, daftar masalah, dan akses yang diperlukan.',
    7,
    ['Perbaiki error', 'Pembaruan kecil', 'Laporan perbaikan'],
  ),
  'Publikasi Aplikasi ke Play Store': _ServiceDetail(
    'Bantuan menyiapkan dan menerbitkan aplikasi yang sudah jadi ke Google Play. Layanan ini tidak membuat aplikasinya.',
    'Pemeriksaan file aplikasi > Persiapan ikon dan screenshot > Pengisian listing > Pengajuan publikasi',
    'File aplikasi siap rilis, akun Google Play Developer, ikon, dan screenshot.',
    7,
    ['Cek file aplikasi', 'Ikon dan screenshot', 'Isi listing'],
  ),
  'Aplikasi Pemesanan Online': _ServiceDetail(
    'Aplikasi agar pelanggan bisa melihat produk dan memesan langsung dari HP.',
    'Analisis alur pemesanan > Desain layar > Pengembangan > Uji coba > Serah terima',
    'Daftar produk, harga, logo usaha, dan cara pembayaran yang dipakai.',
    30,
    ['Katalog produk', 'Keranjang', 'Status pesanan'],
  ),
};

int estimatedDays(String category, [String? serviceName]) {
  final detail = _serviceDetail[serviceName];
  if (detail != null) return detail.days;
  switch (category) {
    case 'Mobile':
      return 30;
    case 'Web':
      return 14;
    default:
      return 7;
  }
}

List<String> quickNeeds(String category, [String? serviceName]) {
  final detail = _serviceDetail[serviceName];
  if (detail != null) return detail.needs;
  switch (category) {
    case 'Web':
    case 'Mobile':
      return ['Katalog produk', 'Pemesanan online', 'Perbaikan sistem'];
    case 'Cyber':
      return ['Cek keamanan', 'Perlindungan data', 'Edukasi tim'];
    case 'Graphic':
      return ['Identitas baru', 'Materi promosi', 'Siap cetak'];
    case 'Digital':
      return ['Tambah pelanggan', 'Konten rutin', 'Iklan'];
    default:
      return ['Strategi penjualan', 'Keuangan usaha', 'Branding'];
  }
}

String statusInfo(String status) {
  switch (status) {
    case statusMenunggu:
      return 'Menunggu konfirmasi penyedia. Pesanan masih bisa dibatalkan.';
    case statusBerlangsung:
      return 'Penyedia sedang mengerjakan pesanan Anda.';
    case statusSelesai:
      return 'Pekerjaan sudah selesai.';
    default:
      return 'Pesanan ini sudah dibatalkan.';
  }
}

/// Penjelasan lengkap layanan agar pengguna yakin sebelum bertransaksi.
class ServiceExtraInfo extends StatelessWidget {
  final String category;
  final String? description;
  final String? serviceName;

  const ServiceExtraInfo({
    super.key,
    required this.category,
    this.description,
    this.serviceName,
  });

  Widget _block(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(fontSize: 13, height: 1.5)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final data = _info[category] ?? _info['Bisnis']!;
    final detail = _serviceDetail[serviceName];
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description != null) _block('Ringkasan', description!),
          _block('Penjelasan pengerjaan', detail?.description ?? data[0]),
          _block('Tahapan', detail?.steps ?? data[1]),
          _block('Yang perlu disiapkan', detail?.prepare ?? data[2]),
          _block('Estimasi', 'Sekitar ${estimatedDays(category, serviceName)} hari'),
          _block(
            'Ketentuan',
            'Pembatalan hanya bisa dilakukan saat status Menunggu.',
          ),
        ],
      ),
    );
  }
}
