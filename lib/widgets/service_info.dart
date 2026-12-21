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

int estimatedDays(String category) {
  switch (category) {
    case 'Mobile':
      return 30;
    case 'Web':
      return 14;
    default:
      return 7;
  }
}

List<String> quickNeeds(String category) {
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

  const ServiceExtraInfo({
    super.key,
    required this.category,
    this.description,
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
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description != null) _block('Ringkasan', description!),
          _block('Penjelasan pengerjaan', data[0]),
          _block('Tahapan', data[1]),
          _block('Yang perlu disiapkan', data[2]),
          _block('Estimasi', 'Sekitar ${estimatedDays(category)} hari'),
          _block(
            'Ketentuan',
            'Pembatalan hanya bisa dilakukan saat status Menunggu.',
          ),
        ],
      ),
    );
  }
}
