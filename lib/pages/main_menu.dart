import 'package:flutter/material.dart';

import '../services/order_service.dart';
import 'forum_page.dart';
import 'home_page.dart' show lightCyan, textColor;
import 'news_page.dart' show NewsPage;
import 'voucher_page.dart' show VoucherPage;

/// Satu opsi pada menu tombol tengah.
class _MainMenuOption {
  final String label;
  final IconData icon;
  final void Function(BuildContext context) onTap;

  const _MainMenuOption(this.label, this.icon, this.onTap);
}

/// Daftar opsi. Opsi pertama tampil paling kiri. Tambahkan opsi baru
/// di akhir list.
final List<_MainMenuOption> _menuOptions = [
  _MainMenuOption('Forum', Icons.forum_rounded, (context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForumPage()),
    );
  }),
  _MainMenuOption('Voucher', Icons.confirmation_number_outlined, (context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VoucherPage()),
    );
  }),
  _MainMenuOption('Berita', Icons.newspaper_rounded, (context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewsPage()),
    );
  }),
];

/// Dipanggil dari tombol tengah bottom navigation.
void showMainMenu(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup menu',
    barrierColor: Colors.black26,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final media = MediaQuery.of(dialogContext);

      const double outerMargin = 20;
      const double innerPadding = 14;
      const double gap = 8;
      const int columns = 4;

      final innerWidth = media.size.width - (outerMargin * 2) - (innerPadding * 2);
      final itemWidth = (innerWidth - gap * (columns - 1)) / columns;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          // 64 = tinggi bottom nav, 38 = ruang untuk tombol tengah
          padding: EdgeInsets.fromLTRB(
            outerMargin,
            0,
            outerMargin,
            64 + media.padding.bottom + 38,
          ),
          child: Material(
            color: Colors.white,
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(innerPadding),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: lightCyan, width: 1.5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Menu Utama',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Wrap rata kiri: opsi pertama (Forum) selalu di kiri
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: gap,
                    runSpacing: 12,
                    children: _menuOptions.map((option) {
                      return _MainMenuButton(
                        option: option,
                        width: itemWidth,
                        onTap: () {
                          Navigator.pop(dialogContext);
                          option.onTap(context);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _MainMenuButton extends StatelessWidget {
  final _MainMenuOption option;
  final double width;
  final VoidCallback onTap;

  const _MainMenuButton({
    required this.option,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: lightCyan,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                option.icon,
                size: 26,
                color: const Color(0xFF397E82),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
