import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../services/fonnte_service.dart';
import '../widgets/responsive_layout.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();

  late TextEditingController _fonnteTokenController;
  late TextEditingController _targetPhoneController;
  late TextEditingController _passcodeController;
  late TextEditingController _senderNameController;
  late TextEditingController _recipientNameController;

  // Supabase Credentials
  late TextEditingController _supabaseUrlController;
  late TextEditingController _supabaseKeyController;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isTestingFonnte = false;
  bool _isTestingSupabase = false;
  bool? _supabaseTestPassed;
  String? _supabaseTestMessage;
  String _lastTestedUrl = '';
  String _lastTestedKey = '';

  @override
  void initState() {
    super.initState();
    _fonnteTokenController = TextEditingController();
    _targetPhoneController = TextEditingController();
    _passcodeController = TextEditingController();
    _senderNameController = TextEditingController();
    _recipientNameController = TextEditingController();
    _supabaseUrlController = TextEditingController();
    _supabaseKeyController = TextEditingController();

    _supabaseUrlController.addListener(_onSupabaseCredentialsChanged);
    _supabaseKeyController.addListener(_onSupabaseCredentialsChanged);

    _loadData();
  }

  @override
  void dispose() {
    _supabaseUrlController.removeListener(_onSupabaseCredentialsChanged);
    _supabaseKeyController.removeListener(_onSupabaseCredentialsChanged);
    _fonnteTokenController.dispose();
    _targetPhoneController.dispose();
    _passcodeController.dispose();
    _senderNameController.dispose();
    _recipientNameController.dispose();
    _supabaseUrlController.dispose();
    _supabaseKeyController.dispose();
    super.dispose();
  }

  void _onSupabaseCredentialsChanged() {
    final currentUrl = _supabaseUrlController.text.trim();
    final currentKey = _supabaseKeyController.text.trim();

    if (currentUrl != _lastTestedUrl || currentKey != _lastTestedKey) {
      if (_supabaseTestPassed != false) {
        setState(() {
          _supabaseTestPassed = false;
          _supabaseTestMessage =
              'Kredensial diubah. Klik "Cek Koneksi Supabase" sebelum menyimpan.';
        });
      }
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final creds = await _supabaseService.getSavedCredentials();
    final savedUrl = creds['url'] ?? '';
    final savedKey = creds['key'] ?? '';
    _supabaseUrlController.text = savedUrl;
    _supabaseKeyController.text = savedKey;

    if (_supabaseService.isInitialized && savedUrl.isNotEmpty && savedKey.isNotEmpty) {
      _supabaseTestPassed = true;
      _supabaseTestMessage = 'Terhubung ke database Supabase.';
      _lastTestedUrl = savedUrl;
      _lastTestedKey = savedKey;
    } else {
      _supabaseTestPassed = null;
      _supabaseTestMessage = null;
      _lastTestedUrl = '';
      _lastTestedKey = '';
    }

    final config = await _supabaseService.fetchConfig();
    _fonnteTokenController.text = config.fonnteToken;
    _targetPhoneController.text = config.targetPhone;
    _passcodeController.text = config.authPasscode;
    _senderNameController.text = config.senderName;
    _recipientNameController.text = config.recipientName;

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testSupabaseConnection() async {
    final url = _supabaseUrlController.text.trim();
    final key = _supabaseKeyController.text.trim();

    if (url.isEmpty || key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan Project URL dan Anon Key terlebih dahulu!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isTestingSupabase = true;
      _supabaseTestMessage = null;
    });

    final result = await _supabaseService.testConnection(url: url, anonKey: key);

    if (mounted) {
      setState(() {
        _isTestingSupabase = false;
        _supabaseTestPassed = result.success;
        _supabaseTestMessage = result.message;
        if (result.success) {
          _lastTestedUrl = url;
          _lastTestedKey = key;

          // Otomatis muat nilai Dari & Untuk dari database Supabase saat koneksi berhasil
          final fetched = result.fetchedConfig;
          if (fetched != null) {
            if (_senderNameController.text.trim().isEmpty) {
              _senderNameController.text = fetched.senderName;
            }
            if (_recipientNameController.text.trim().isEmpty) {
              _recipientNameController.text = fetched.recipientName;
            }
          }
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor:
              result.success ? Colors.green.shade700 : Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    final url = _supabaseUrlController.text.trim();
    final key = _supabaseKeyController.text.trim();
    final hasSupabaseInput = url.isNotEmpty || key.isNotEmpty;

    if (hasSupabaseInput && _supabaseTestPassed != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Koneksi Supabase belum teruji! Klik "Cek Koneksi Supabase" terlebih dahulu.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    if (url.isNotEmpty && key.isNotEmpty) {
      await _supabaseService.connect(
        url: url,
        anonKey: key,
      );
    } else {
      await _supabaseService.disconnect();
      _senderNameController.clear();
      _recipientNameController.clear();
    }

    final newConfig = AppConfig(
      id: 1,
      authPasscode: _passcodeController.text.trim(),
      fonnteToken: _fonnteTokenController.text.trim(),
      targetPhone: _targetPhoneController.text.trim(),
      senderName: _senderNameController.text.trim(),
      recipientName: _recipientNameController.text.trim(),
      soundUrl: '',
    );

    await _supabaseService.updateConfig(newConfig);
    await AuthService().updatePasscode(_passcodeController.text.trim());

    if (mounted) {
      setState(() => _isSaving = false);

      final isSynced = _supabaseService.isInitialized;
      final msg = isSynced
          ? 'Pengaturan disimpan di perangkat & disinkronkan ke Supabase! ✨'
          : 'Pengaturan berhasil disimpan di perangkat lokal! ✨';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _testFonnte() async {
    final token = _fonnteTokenController.text.trim();
    final phone = _targetPhoneController.text.trim();

    if (token.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi Token Fonnte dan Nomor WhatsApp terlebih dahulu!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isTestingFonnte = true);

    final result = await FonnteService.sendTestMessage(
      token: token,
      targetPhone: phone,
    );

    if (mounted) {
      setState(() => _isTestingFonnte = false);

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                result['success'] == true
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: result['success'] == true ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(result['success'] == true ? 'Test Berhasil!' : 'Test Gagal'),
            ],
          ),
          content: Text(result['message'] ?? ''),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ResponsiveLayout(
      maxWidth: 720,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40, top: 12),
          children: [
            // ==========================================
            // CARD 0: SAMPUL AMPLOP SURAT WEB (DARI & UNTUK)
            // ==========================================
            _buildSectionHeader(
              icon: Icons.mail_outline_rounded,
              title: 'Sampul Amplop Surat Web',
              subtitle:
                  'Mengatur teks "Dari ... untuk ..." di sampul amplop web (terisi otomatis dari Supabase saat terhubung).',
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _senderNameController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Dari',
                        hintText: 'Nama pengirim (otomatis terisi saat Supabase terhubung)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _recipientNameController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Untuk',
                        hintText: 'Nama penerima (otomatis terisi saat Supabase terhubung)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.favorite_outline_rounded),
                      ),
                    ),
                    if (_senderNameController.text.trim().isNotEmpty ||
                        _recipientNameController.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Pratinjau Sampul: "Dari ${_senderNameController.text.trim()} untuk ${_recipientNameController.text.trim()}"',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ==========================================
            // CARD 1: FONNTE WHATSAPP NOTIFICATION
            // ==========================================
            _buildSectionHeader(
              icon: Icons.chat_rounded,
              title: 'Notifikasi WhatsApp via Fonnte',
              subtitle: 'Jawaban dari semua sesi otomatis dikirim ke nomor WhatsApp ini.',
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.cloud_done_rounded, color: Colors.green.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Penyimpanan Lokal: Token & nomor WA disimpan di perangkat HP (seperti file .env) dan disinkronkan ke Supabase jika terhubung.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextFormField(
                      controller: _fonnteTokenController,
                      decoration: const InputDecoration(
                        labelText: 'Token Akun Fonnte',
                        hintText: 'Dapatkan dari dashboard fonnte.com',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.key_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _targetPhoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp Kamu (Target)',
                        hintText: 'Contoh: 081234567890 atau 6281234567890',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone_iphone_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _isTestingFonnte ? null : _testFonnte,
                      icon: _isTestingFonnte
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(_isTestingFonnte
                          ? 'Mengirim Test...'
                          : 'Test Kirim Notifikasi WhatsApp Sekarang'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ==========================================
            // CARD 2: KODE AUTENTIKASI DASHBOARD
            // ==========================================
            _buildSectionHeader(
              icon: Icons.password_rounded,
              title: 'Kode Autentikasi Aplikasi',
              subtitle: 'Kode rahasia untuk membuka aplikasi admin ini.',
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _passcodeController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Autentikasi Admin',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Kode tidak boleh kosong' : null,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ==========================================
            // CARD 3: KONEKSI SUPABASE
            // ==========================================
            _buildSectionHeader(
              icon: Icons.storage_rounded,
              title: 'Koneksi Supabase',
              subtitle: 'Disimpan di perangkat lokal HP kamu (seperti file .env) untuk menghubungkan admin app.',
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: _supabaseService.isInitialized
                            ? Colors.green.shade50
                            : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _supabaseService.isInitialized
                              ? Colors.green.shade200
                              : Colors.amber.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _supabaseService.isInitialized
                                ? Icons.check_circle_rounded
                                : Icons.cloud_off_rounded,
                            color: _supabaseService.isInitialized
                                ? Colors.green.shade700
                                : Colors.amber.shade800,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _supabaseService.isInitialized
                                  ? 'Terhubung ke Supabase. Sesi & jawaban tersinkronisasi.'
                                  : 'Belum Terhubung (Mode Demo Lokal). Masukkan kredensial Supabase milikmu.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _supabaseService.isInitialized
                                    ? Colors.green.shade900
                                    : Colors.amber.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextFormField(
                      controller: _supabaseUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Supabase Project URL',
                        hintText: 'https://xyz.supabase.co',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _supabaseKeyController,
                      decoration: const InputDecoration(
                        labelText: 'Supabase Anon Key',
                        hintText: 'eyJhbGciOiJIUzI1Ni...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.vpn_key_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isTestingSupabase ? null : _testSupabaseConnection,
                            icon: _isTestingSupabase
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.wifi_find_rounded),
                            label: Text(
                              _isTestingSupabase ? 'Menguji Koneksi...' : 'Cek Koneksi Supabase',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_supabaseTestMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _supabaseTestPassed == true
                              ? Colors.green.shade50
                              : (_supabaseTestPassed == false
                                  ? Colors.red.shade50
                                  : Colors.amber.shade50),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _supabaseTestPassed == true
                                ? Colors.green.shade300
                                : (_supabaseTestPassed == false
                                    ? Colors.red.shade300
                                    : Colors.amber.shade300),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _supabaseTestPassed == true
                                  ? Icons.check_circle_rounded
                                  : (_supabaseTestPassed == false
                                      ? Icons.error_outline_rounded
                                      : Icons.info_outline_rounded),
                              color: _supabaseTestPassed == true
                                  ? Colors.green.shade700
                                  : (_supabaseTestPassed == false
                                      ? Colors.red.shade700
                                      : Colors.amber.shade800),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _supabaseTestMessage!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _supabaseTestPassed == true
                                      ? Colors.green.shade900
                                      : (_supabaseTestPassed == false
                                          ? Colors.red.shade900
                                          : Colors.amber.shade900),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            Builder(
              builder: (ctx) {
                final url = _supabaseUrlController.text.trim();
                final key = _supabaseKeyController.text.trim();
                final hasSupabaseInput = url.isNotEmpty || key.isNotEmpty;
                final canSave = !hasSupabaseInput || _supabaseTestPassed == true;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!canSave)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock_clock_rounded,
                                color: Colors.orange.shade800, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tombol simpan terkunci: Kamu harus menguji koneksi dengan tombol "Cek Koneksi Supabase" dan berhasil terhubung terlebih dahulu.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: (_isSaving || !canSave) ? null : _saveConfig,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        _isSaving ? 'Menyimpan...' : 'Simpan Pengaturan (Lokal Perangkat)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
