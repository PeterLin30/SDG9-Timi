import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color primaryColor = Color(0xFF5CC8CC);
const Color lightCyan = Color(0xFFC8F1F3);
const Color textColor = Color(0xFF202124);

class CustomServiceRequest {
  final String name;
  final String category;
  final String description;
  final String budget;
  final String deadline;
  final DateTime createdAt;
  String status;

  CustomServiceRequest({
    required this.name,
    required this.category,
    required this.description,
    required this.budget,
    required this.deadline,
    required this.createdAt,
    this.status = 'Menunggu Penawaran',
  });
}

class CustomServiceRequestPage extends StatefulWidget {
  const CustomServiceRequestPage({super.key});

  @override
  State<CustomServiceRequestPage> createState() =>
      _CustomServiceRequestPageState();
}

class _CustomServiceRequestPageState extends State<CustomServiceRequestPage> {
  static final List<CustomServiceRequest> requests = [];

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();

  final List<String> _categories = [
    'Mobile',
    'Web Development',
    'Cyber Security',
    'Graphic Design',
    'Digital Marketing',
    'Konsultasi Bisnis',
    'Lainnya',
  ];

  String? _selectedCategory;
  DateTime? _selectedDeadline;
  bool _showSuccess = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _selectDeadline() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      helpText: 'Pilih Deadline Pengerjaan',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedDeadline = selected;
      });
    }
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih deadline pengerjaan.')),
      );
      return;
    }

    final request = CustomServiceRequest(
      name: _nameController.text.trim(),
      category: _selectedCategory!,
      description: _descriptionController.text.trim(),
      budget: _budgetController.text.trim(),
      deadline: _formatDate(_selectedDeadline!),
      createdAt: DateTime.now(),
    );

    setState(() {
      requests.insert(0, request);
      _showSuccess = true;

      _nameController.clear();
      _descriptionController.clear();
      _budgetController.clear();

      _selectedCategory = null;
      _selectedDeadline = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Permintaan layanan berhasil dikirim!'),
        backgroundColor: Color(0xFF398D91),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFA),
      appBar: AppBar(
        title: const Text(
          'Request Layanan Custom',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            const SizedBox(height: 22),

            if (_showSuccess) ...[
              _buildSuccessMessage(),
              const SizedBox(height: 18),
            ],

            _buildForm(),

            const SizedBox(height: 28),

            _buildRequestHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: lightCyan,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.design_services_outlined,
              color: Color(0xFF397E82),
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Butuh layanan khusus?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Ajukan kebutuhan jasa sesuai keinginanmu '
                  'dan dapatkan penawaran dari penyedia.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF49696B),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Formulir Permintaan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Lengkapi informasi berikut agar penyedia memahami kebutuhanmu.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),

            const SizedBox(height: 20),

            _buildLabel('Nama Layanan'),

            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration(
                'Contoh: Pembuatan Website Toko Online',
                Icons.edit_outlined,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama layanan harus diisi'
                  : null,
            ),

            const SizedBox(height: 17),

            _buildLabel('Kategori Layanan'),

            DropdownButtonFormField<String>(
              value: _selectedCategory,
              isExpanded: true,
              decoration: _inputDecoration(
                'Pilih kategori layanan',
                Icons.category_outlined,
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Pilih kategori layanan' : null,
            ),

            const SizedBox(height: 17),

            _buildLabel('Deskripsi Kebutuhan'),

            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: _inputDecoration(
                'Jelaskan layanan yang kamu butuhkan secara detail...',
                Icons.description_outlined,
              ),
              validator: (value) => value == null || value.trim().length < 10
                  ? 'Deskripsi minimal 10 karakter'
                  : null,
            ),

            const SizedBox(height: 17),

            _buildLabel('Anggaran (Rp)'),

            TextFormField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _inputDecoration(
                'Contoh: 1000000',
                Icons.account_balance_wallet_outlined,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Masukkan perkiraan anggaran'
                  : null,
            ),

            const SizedBox(height: 17),

            _buildLabel('Deadline Pengerjaan'),

            InkWell(
              onTap: _selectDeadline,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: _inputDecoration(
                  'Pilih tanggal penyelesaian',
                  Icons.calendar_month_outlined,
                ),
                child: Text(
                  _selectedDeadline == null
                      ? 'Pilih tanggal deadline'
                      : _formatDate(_selectedDeadline!),
                  style: TextStyle(
                    fontSize: 13,
                    color: _selectedDeadline == null
                        ? Colors.grey.shade600
                        : textColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submitRequest,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  'Kirim Permintaan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade500),
      prefixIcon: Icon(icon, size: 19, color: const Color(0xFF579DA0)),
      filled: true,
      fillColor: const Color(0xFFFAFCFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F7EA),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Permintaan berhasil dikirim dan masuk ke daftar permintaanmu.',
              style: TextStyle(fontSize: 12, color: Color(0xFF27643A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Permintaan Saya',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const SizedBox(height: 12),

        if (requests.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 38,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Belum ada permintaan layanan',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  'Permintaan yang kamu kirim akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          )
        else
          ...requests.map(_buildRequestCard),
      ],
    );
  }

  Widget _buildRequestCard(CustomServiceRequest request) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            request.category,
            style: const TextStyle(fontSize: 12, color: Color(0xFF579DA0)),
          ),

          const SizedBox(height: 10),

          Text(
            'Anggaran: Rp ${request.budget}',
            style: const TextStyle(fontSize: 12),
          ),

          const SizedBox(height: 4),

          Text(
            'Deadline: ${request.deadline}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              request.status,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF9B6A10),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
