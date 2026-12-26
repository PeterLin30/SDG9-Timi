import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/order_service.dart' show formatRupiah;
import 'home_page.dart' show primaryColor, lightCyan, textColor;

/// Kalkulator HPP (Harga Pokok Produksi) dan harga jual per produk.
class HppCalculatorPage extends StatefulWidget {
  const HppCalculatorPage({super.key});

  @override
  State<HppCalculatorPage> createState() => _HppCalculatorPageState();
}

class _HppCalculatorPageState extends State<HppCalculatorPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _material = TextEditingController();
  final _labor = TextEditingController();
  final _overhead = TextEditingController();
  final _units = TextEditingController();

  int _margin = 30;
  Map<String, dynamic>? _result;
  List<Map<String, dynamic>> _history = [];

  /// Riwayat dipisah per akun.
  String get _storageKey =>
      'hpp_history_${AuthService.instance.currentUser?.email ?? 'demo'}';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _name.dispose();
    _material.dispose();
    _labor.dispose();
    _overhead.dispose();
    _units.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (mounted) setState(() => _history = list);
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_history));
    } catch (_) {}
  }

  int _value(TextEditingController c) => int.tryParse(c.text) ?? 0;

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final total = _value(_material) + _value(_labor) + _value(_overhead);
    final units = _value(_units);
    final hpp = (total / units).ceil();
    // Harga jual dibulatkan ke atas ke kelipatan Rp100.
    final price = (hpp * (100 + _margin) / 10000).ceil() * 100;

    setState(() {
      _result = {
        'name': _name.text.trim(),
        'total': total,
        'units': units,
        'margin': _margin,
        'hpp': hpp,
        'price': price,
      };
    });
  }

  /// Hasil lama disembunyikan saat input diubah.
  void _clearResult() {
    if (_result != null) setState(() => _result = null);
  }

  void _showMessage(String message, {Color? color}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color),
      );
  }

  void _save() {
    setState(() {
      _history.insert(0, _result!);
      _result = null;
    });
    _persist();
    _showMessage('Perhitungan disimpan.');
  }

  /// Meminta konfirmasi sebelum menghapus riwayat.
  Future<void> _delete(int index) async {
    final item = _history[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus perhitungan?'),
        content: Text(
          'Perhitungan "${item['name']}" akan dihapus dan tidak dapat '
          'dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ya, hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _history.remove(item));
    _persist();
    _showMessage('Perhitungan dihapus.', color: Colors.red);
  }

  void _reset() {
    _formKey.currentState!.reset();
    for (final c in [_name, _material, _labor, _overhead, _units]) {
      c.clear();
    }
    setState(() {
      _margin = 30;
      _result = null;
    });
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = true,
    String? Function(String)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ]
            : null,
        onChanged: (_) => _clearResult(),
        validator: (v) => validator?.call((v ?? '').trim()),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(Map<String, dynamic> r) {
    final profit = (r['price'] as int) - (r['hpp'] as int);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightCyan,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _row('Total biaya produksi', formatRupiah(r['total'] as int)),
          _row('HPP per unit', formatRupiah(r['hpp'] as int)),
          _row('Saran harga jual', formatRupiah(r['price'] as int), bold: true),
          _row('Keuntungan per unit', formatRupiah(profit)),
          _row(
            'Keuntungan jika semua terjual',
            formatRupiah(profit * (r['units'] as int)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Perhitungan'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator HPP'),
        actions: [
          IconButton(
            onPressed: _reset,
            tooltip: 'Kosongkan form',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field(
                      _name,
                      'Nama produk',
                      number: false,
                      validator: (v) =>
                          v.isEmpty ? 'Nama produk wajib diisi' : null,
                    ),
                    _field(
                      _material,
                      'Biaya bahan baku (Rp)',
                      validator: (v) => (int.tryParse(v) ?? 0) <= 0
                          ? 'Isi biaya bahan baku'
                          : null,
                    ),
                    _field(_labor, 'Biaya tenaga kerja (Rp, opsional)'),
                    _field(_overhead, 'Biaya lain: listrik, kemasan (opsional)'),
                    _field(
                      _units,
                      'Jumlah produk dihasilkan',
                      validator: (v) => (int.tryParse(v) ?? 0) <= 0
                          ? 'Jumlah produk minimal 1'
                          : null,
                    ),
                  ],
                ),
              ),
              const Text('Keuntungan dari HPP'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [20, 30, 50, 100].map((m) {
                  return ChoiceChip(
                    label: Text('$m%'),
                    selected: _margin == m,
                    selectedColor: lightCyan,
                    onSelected: (_) => setState(() {
                      _margin = m;
                      _result = null;
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _calculate,
                  style: FilledButton.styleFrom(backgroundColor: primaryColor),
                  child: const Text('Hitung'),
                ),
              ),
              if (_result != null) _resultCard(_result!),
              const SizedBox(height: 22),
              const Text(
                'Riwayat Perhitungan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              if (_history.isEmpty)
                const Text(
                  'Belum ada perhitungan tersimpan.',
                  style: TextStyle(color: Colors.grey),
                ),
              for (var i = 0; i < _history.length; i++)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(_history[i]['name'] as String),
                    subtitle: Text(
                      'HPP ${formatRupiah(_history[i]['hpp'] as int)} · '
                      'Jual ${formatRupiah(_history[i]['price'] as int)} '
                      '(${_history[i]['margin']}%)',
                    ),
                    trailing: IconButton(
                      onPressed: () => _delete(i),
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
