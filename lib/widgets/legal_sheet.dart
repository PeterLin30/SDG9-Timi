import 'package:flutter/material.dart';

import 'auth_input.dart';

enum LegalDoc { terms, privacy }

class _Section {
  const _Section(this.title, this.body);
  final String title;
  final String body;
}

const List<_Section> _termsSections = [
  _Section(
    '1. Tentang MikroHub UMKM',
    'MikroHub UMKM adalah platform yang mempertemukan pemilik UMKM dengan '
        'developer. MikroHub hanya berperan sebagai perantara untuk saling '
        'mengenal dan menemukan mitra; kesepakatan kerja, harga, dan hasil '
        'pekerjaan menjadi tanggung jawab kedua belah pihak.',
  ),
  _Section(
    '2. Akun dan peran',
    'Anda mendaftar sebagai Pemilik UMKM atau Developer. Data yang Anda '
        'berikan harus benar dan terbaru. Anda bertanggung jawab menjaga '
        'kerahasiaan kata sandi dan seluruh aktivitas di akun Anda.',
  ),
  _Section(
    '3. Penggunaan yang diperbolehkan',
    'Gunakan platform hanya untuk memperkenalkan usaha, menawarkan jasa '
        'pengembangan, dan menghubungi calon mitra secara sopan. Dilarang '
        'menipu, menyamar sebagai pihak lain, menyebarkan spam, atau '
        'mengunggah konten yang melanggar hukum.',
  ),
  _Section(
    '4. Informasi profil dan layanan',
    'Informasi usaha, keahlian, dan portofolio yang Anda tampilkan dapat '
        'dilihat pengguna lain. Anda menjamin informasi tersebut benar dan '
        'tidak melanggar hak pihak lain.',
  ),
  _Section(
    '5. Tanggung jawab',
    'MikroHub tidak menjamin hasil kerja sama antara UMKM dan developer. '
        'Mohon lakukan pengecekan dan kesepakatan tertulis sebelum '
        'memulai proyek.',
  ),
  _Section(
    '6. Penangguhan akun',
    'Akun dapat dibatasi atau ditutup apabila melanggar ketentuan ini. '
        'Anda juga dapat berhenti menggunakan layanan kapan saja.',
  ),
];

const List<_Section> _privacySections = [
  _Section(
    '1. Data yang kami kumpulkan',
    'Nama lengkap, nomor telepon, email, peran (Pemilik UMKM atau '
        'Developer), serta informasi profil yang Anda isi sendiri.',
  ),
  _Section(
    '2. Tujuan penggunaan',
    'Data digunakan untuk membuat dan mengamankan akun, menampilkan profil '
        'Anda kepada pengguna lain agar dapat saling terhubung, dan '
        'memberi pemberitahuan terkait layanan.',
  ),
  _Section(
    '3. Data yang terlihat pengguna lain',
    'Nama, peran, dan informasi profil dapat dilihat pengguna lain. Nomor '
        'telepon dan email hanya digunakan untuk akun dan kontak layanan '
        'sesuai pengaturan Anda.',
  ),
  _Section(
    '4. Keamanan',
    'Kami berupaya menjaga data Anda dengan langkah keamanan yang wajar. '
        'Jangan membagikan kata sandi kepada siapa pun.',
  ),
  _Section(
    '5. Hak Anda',
    'Anda dapat memperbarui data profil dan meminta penghapusan akun '
        'beserta datanya kapan saja.',
  ),
];

/// Menampilkan syarat & ketentuan / kebijakan privasi.
/// Mengembalikan `true` jika pengguna menekan "Saya mengerti & setuju".
Future<bool> showLegalSheet(BuildContext context, LegalDoc doc) async {
  final isTerms = doc == LegalDoc.terms;
  final title = isTerms ? 'Syarat & Ketentuan' : 'Kebijakan Privasi';
  final sections = isTerms ? _termsSections : _privacySections;

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scrollController) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD5DADA),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: authTextColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(ctx).pop(false),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              children: [
                for (final s in sections) ...[
                  Text(
                    s.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: authTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: Color(0xFF555555),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: authPrimaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Saya mengerti & setuju',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}
