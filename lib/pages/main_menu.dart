import 'package:flutter/material.dart';

import 'events_page.dart';
import 'forum_page.dart';
import 'hpp_calculator_page.dart';
import 'home_page.dart' show primaryColor, lightCyan, textColor;
import 'news_page.dart' show NewsPage;
import 'voucher_page.dart' show VoucherPage;

/// Opsi menu utama. Tambahkan opsi baru di akhir list -> muncul di sebelah
/// kanan Forum.
class _MainMenuOption {
  final String label;
  final IconData icon;
  final void Function(BuildContext context) onTap;

  const _MainMenuOption(this.label, this.icon, this.onTap);
}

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
  _MainMenuOption('Event', Icons.event_rounded, (context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EventsPage()),
    );
  }),
  _MainMenuOption('Hitung HPP', Icons.calculate_outlined, (context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HppCalculatorPage()),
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
      final bottomInset = MediaQuery.of(dialogContext).padding.bottom;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          // 64 = tinggi bottom nav, 22 = tombol tengah yang menonjol
          padding: EdgeInsets.fromLTRB(20, 0, 20, 64 + bottomInset + 38),
          child: Material(
            color: Colors.white,
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                  const SizedBox(height: 10),
                  // Wrap + alignment start -> item pertama selalu di kiri
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: 8,
                    runSpacing: 12,
                    children: _menuOptions.map((option) {
                      return _MainMenuButton(
                        option: option,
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
  final VoidCallback onTap;

  const _MainMenuButton({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 64,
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
              style: TextStyle(
                fontSize: 11,
                color: textColor,
                fontWeight: FontWeight.w500,
                backgroundColor: Colors.transparent,
                decorationColor: primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
