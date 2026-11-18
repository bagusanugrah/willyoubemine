import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/session.dart';
import '../models/question.dart';
import '../models/submission.dart';
import '../services/supabase_service.dart';
import 'question_editor_screen.dart';
import '../widgets/responsive_layout.dart';

class SessionDetailScreen extends StatefulWidget {
  final AppSession session;

  const SessionDetailScreen({
    super.key,
    required this.session,
  });

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  final _supabaseService = SupabaseService();
  late AppSession _session;

  late TextEditingController _nameController;
  late TextEditingController _introTitleController;
  late TextEditingController _introTextController;
  late TextEditingController _defaultEndingController;
  late TextEditingController _accessKeyController;
  bool _allowMultipleSubmissions = false;

  List<Question> _questions = [];
  List<Submission> _submissions = [];
  bool _isLoading = true;
  bool _isSavingSettings = false;

  bool get _areRequiredFieldsFilled =>
      _nameController.text.trim().isNotEmpty &&
      _introTitleController.text.trim().isNotEmpty &&
      _introTextController.text.trim().isNotEmpty &&
      _defaultEndingController.text.trim().isNotEmpty;

  bool get _hasUnsavedChanges =>
      _nameController.text.trim() != _session.name.trim() ||
      _introTitleController.text.trim() != _session.introTitle.trim() ||
      _introTextController.text.trim() != _session.introText.trim() ||
      _defaultEndingController.text.trim() != _session.defaultEndingText.trim() ||
      _accessKeyController.text.trim() != _session.accessKey.trim() ||
      _allowMultipleSubmissions != _session.allowMultipleSubmissions;

  /// Publish hanya boleh jika seluruh pengaturan wajib sudah terisi dan tersimpan (tidak ada perubahan tertunda)
  bool get _canPublish =>
      _session.isSettingsComplete && !_hasUnsavedChanges && !_isSavingSettings;

  void _onSettingsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _nameController = TextEditingController(text: _session.name);
    _introTitleController = TextEditingController(text: _session.introTitle);
    _introTextController = TextEditingController(text: _session.introText);
    _defaultEndingController = TextEditingController(text: _session.defaultEndingText);
    _accessKeyController = TextEditingController(text: _session.accessKey);
    _allowMultipleSubmissions = _session.allowMultipleSubmissions;

    _nameController.addListener(_onSettingsChanged);
    _introTitleController.addListener(_onSettingsChanged);
    _introTextController.addListener(_onSettingsChanged);
    _defaultEndingController.addListener(_onSettingsChanged);
    _accessKeyController.addListener(_onSettingsChanged);

    _loadData();
  }

  @override
  void dispose() {
    _nameController.removeListener(_onSettingsChanged);
    _introTitleController.removeListener(_onSettingsChanged);
    _introTextController.removeListener(_onSettingsChanged);
    _defaultEndingController.removeListener(_onSettingsChanged);
    _accessKeyController.removeListener(_onSettingsChanged);
    _nameController.dispose();
    _introTitleController.dispose();
    _introTextController.dispose();
    _defaultEndingController.dispose();
    _accessKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final questions = await _supabaseService.fetchQuestionsBySession(_session.id);
    final submissions = await _supabaseService.fetchSubmissionsBySession(_session.id);

    if (mounted) {
      setState(() {
        _questions = questions;
        _submissions = submissions;
        // Jika seluruh submission sudah dihapus, otomatis tandai status sesi belum dijawab
        if (submissions.isEmpty) {
          _session = _session.copyWith(isAnswered: false);
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _resetAnswerStatus() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Status Jawaban?'),
        content: const Text(
          'Status sesi akan diubah kembali menjadi "Belum Dijawab", sehingga halaman web bisa diakses dan diisi kembali.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset Status'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabaseService.resetSessionAnswerStatus(_session.id);
      setState(() {
        _session = _session.copyWith(isAnswered: false);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status sesi di-reset menjadi Belum Dijawab! Web bisa diisi kembali. ✨'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _saveSessionSettings() async {
    if (!_areRequiredFieldsFilled) {
      final missing = <String>[];
      if (_nameController.text.trim().isEmpty) missing.add('Nama Sesi');
      if (_introTitleController.text.trim().isEmpty) missing.add('Judul Surat Pembuka');
      if (_introTextController.text.trim().isEmpty) missing.add('Isi Surat Pembuka');
      if (_defaultEndingController.text.trim().isEmpty) missing.add('Pesan Akhir Default');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wajib diisi terlebih dahulu: ${missing.join(', ')}'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() => _isSavingSettings = true);

    final updated = _session.copyWith(
      name: _nameController.text.trim(),
      introTitle: _introTitleController.text.trim(),
      introText: _introTextController.text.trim(),
      defaultEndingText: _defaultEndingController.text.trim(),
      accessKey: _accessKeyController.text.trim(),
      allowMultipleSubmissions: _allowMultipleSubmissions,
    );

    final result = await _supabaseService.saveSession(updated);

    if (mounted) {
      setState(() {
        _isSavingSettings = false;
        if (result != null) _session = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result != null
              ? 'Pengaturan sesi berhasil disimpan! ✨'
              : 'Gagal menyimpan pengaturan sesi.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: result != null ? Colors.green.shade700 : Colors.red,
        ),
      );
    }
  }

  Future<void> _togglePublish() async {
    final newPublishState = !_session.isPublished;
    if (newPublishState && !_canPublish) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !_areRequiredFieldsFilled
                  ? 'Lengkapi seluruh pengaturan sesi (kecuali Kunci Akses) lalu simpan dulu sebelum publish!'
                  : 'Simpan perubahan pengaturan sesi terlebih dahulu sebelum publish!',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
      return;
    }

    if (newPublishState) {
      await _supabaseService.publishSession(_session.id);
    } else {
      await _supabaseService.saveSession(_session.copyWith(isPublished: false));
    }

    setState(() {
      _session = _session.copyWith(isPublished: newPublishState);
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newPublishState
              ? 'Sesi "${_session.name}" sekarang aktif tayang di Web! 🚀'
              : 'Sesi diubah menjadi Draft.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: newPublishState ? Colors.pink.shade700 : Colors.grey.shade800,
        ),
      );
    }
  }

  void _openQuestionEditor([Question? q]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (ctx) => QuestionEditorScreen(
          sessionId: _session.id,
          question: q,
          existingQuestions: _questions,
        ),
      ),
    );

    if (changed == true) {
      _loadData();
    }
  }

  Future<void> _deleteQuestion(Question q) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pertanyaan?'),
        content: Text('Yakin ingin menghapus: "${q.questionText}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabaseService.deleteQuestion(q.id);
      _loadData();
    }
  }

  Future<void> _deleteSubmission(Submission sub, int number) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Jawaban #$number?'),
        content: const Text(
          'Yakin ingin menghapus jawaban ini secara permanen? Jika ini adalah satu-satunya jawaban pada sesi ini, status sesi akan otomatis kembali menjadi "Belum Dijawab".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabaseService.deleteSubmission(sub.id, _session.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Jawaban #$number berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      _loadData();
    }
  }

  Future<void> _deleteThisSession() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Sesi Ini?'),
        content: Text(
          'Yakin ingin menghapus sesi "${_session.name}"? Seluruh pertanyaan dan riwayat jawaban di sesi ini akan dihapus permanen dari Supabase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabaseService.deleteSession(_session.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi "${_session.name}" berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isAnswered = _session.isAnswered || _submissions.isNotEmpty;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_session.name),
          actions: [
            IconButton(
              icon: Icon(
                _session.isPublished
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_upload_outlined,
                color: _session.isPublished
                    ? Colors.green
                    : (_canPublish ? null : Colors.grey.shade400),
              ),
              tooltip: _session.isPublished
                  ? 'Sedang Tayang di Web'
                  : (_canPublish
                      ? 'Publish ke Web'
                      : 'Lengkapi & simpan pengaturan sesi terlebih dahulu'),
              onPressed: (_session.isPublished || _canPublish) ? _togglePublish : null,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
              tooltip: 'Hapus Sesi',
              onPressed: _deleteThisSession,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.settings_outlined), text: 'Pengaturan Sesi'),
              Tab(icon: Icon(Icons.quiz_outlined), text: 'Pertanyaan'),
              Tab(icon: Icon(Icons.mark_chat_read_outlined), text: 'Jawaban Masuk'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildSettingsTab(theme, colorScheme, isAnswered),
                  _buildQuestionsTab(theme, colorScheme),
                  _buildSubmissionsTab(theme, colorScheme),
                ],
              ),
      ),
    );
  }

  // ========================================================
  // TAB 1: PENGATURAN SESI & SURAT PEMBUKA
  // ========================================================
  Widget _buildSettingsTab(ThemeData theme, ColorScheme colorScheme, bool isAnswered) {
    return ResponsiveLayout(
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40, top: 12),
        children: [
          // Banner Status Sesi
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Badges: Published & Answered
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _session.isPublished
                                    ? Colors.green.shade100
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _session.isPublished
                                        ? Icons.check_circle_rounded
                                        : Icons.pause_circle_outline_rounded,
                                    size: 14,
                                    color: _session.isPublished
                                        ? Colors.green.shade800
                                        : Colors.grey.shade800,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _session.isPublished ? 'TAYANG DI WEB' : 'DRAFT (OFFLINE)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: _session.isPublished
                                          ? Colors.green.shade900
                                          : Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isAnswered ? Colors.pink.shade100 : Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isAnswered ? Icons.favorite_rounded : Icons.hourglass_top_rounded,
                                    size: 14,
                                    color: isAnswered ? Colors.pink.shade800 : Colors.amber.shade900,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isAnswered ? 'SUDAH DIJAWAB ❤️' : 'BELUM DIJAWAB',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isAnswered ? Colors.pink.shade900 : Colors.amber.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _session.isPublished
                              ? (_hasUnsavedChanges
                                  ? 'Ada perubahan yang belum disimpan. Klik Simpan Pengaturan Sesi.'
                                  : 'Sesi ini aktif di halaman utama web pacarmu.')
                              : (!_areRequiredFieldsFilled
                                  ? 'Lengkapi semua pengaturan sesi (kecuali Kunci Akses) lalu simpan dulu sebelum publish.'
                                  : (_hasUnsavedChanges
                                      ? 'Klik Simpan Pengaturan Sesi terlebih dahulu untuk mengaktifkan tombol Publish.'
                                      : 'Pengaturan lengkap & tersimpan. Siap dipublish ke web!')),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: (!_session.isPublished && !_canPublish) || _hasUnsavedChanges
                                ? Colors.amber.shade900
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FilledButton.tonal(
                        onPressed: (_session.isPublished || _canPublish) ? _togglePublish : null,
                        child: Text(_session.isPublished ? 'Jadikan Draft' : 'Publish Web'),
                      ),
                      if (isAnswered) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _resetAnswerStatus,
                          icon: const Icon(Icons.restart_alt_rounded, size: 16),
                          label: const Text('Reset Jawaban', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Nama Sesi
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Sesi *',
              hintText: 'Contoh: Nembak Dia ❤️ / Ngajak Dinner / Lamaran Nikah',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.favorite_rounded, color: Colors.pink),
            ),
          ),
          const SizedBox(height: 16),

          // Teks Pembuka
          TextFormField(
            controller: _introTitleController,
            decoration: const InputDecoration(
              labelText: 'Judul Surat Pembuka *',
              hintText: 'Contoh: Hai Manis... ❤️',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.favorite_rounded, color: Colors.pink),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _introTextController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Isi Teks / Surat Pembuka *',
              hintText: 'Tuliskan pesan pembuka yang dibaca sebelum pertanyaan dimulai...',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),

          // Pesan Akhir Default
          TextFormField(
            controller: _defaultEndingController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Pesan Akhir Default *',
              hintText: 'Pesan jika pilihan tidak memiliki teks akhir kustom.',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.flag_rounded),
            ),
          ),
          const SizedBox(height: 16),

          // Kunci Akses Kustom (Opsional)
          TextFormField(
            controller: _accessKeyController,
            decoration: const InputDecoration(
              labelText: 'Kunci Akses Sesi (Opsional)',
              hintText: 'Contoh: sondang123 (kosongkan jika tanpa kunci)',
              helperText:
                  'Jika diisi, penerima wajib mengetik kunci ini tepat di atas tombol "Mulai Pertanyaan" agar tidak diisi orang lain.',
              helperMaxLines: 2,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.vpn_key_rounded, color: Colors.amber),
            ),
          ),
          const SizedBox(height: 16),

          // Toggle Anti-Spam (Sekali isi)
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
            ),
            child: SwitchListTile(
              value: !_allowMultipleSubmissions,
              onChanged: (val) {
                setState(() {
                  _allowMultipleSubmissions = !val;
                });
              },
              title: const Text(
                'Batasi Hanya 1 Kali Isi (Anti-Spam WA)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                !_allowMultipleSubmissions
                    ? 'Si cewe hanya bisa mengisi sesi ini 1 kali.'
                    : 'Si cewe dapat mengisi berkali-kali.',
                style: TextStyle(
                  fontSize: 12,
                  color: !_allowMultipleSubmissions ? Colors.green.shade700 : Colors.orange.shade800,
                ),
              ),
              secondary: Icon(
                !_allowMultipleSubmissions ? Icons.shield_rounded : Icons.lock_open_rounded,
                color: !_allowMultipleSubmissions ? Colors.green : Colors.orange,
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (!_areRequiredFieldsFilled) ...[
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Wajib mengisi semua kolom bertanda (*) sebelum menyimpan dan publish.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ] else if (_hasUnsavedChanges) ...[
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Simpan perubahan terlebih dahulu agar tombol Publish Web aktif.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Tombol Simpan
          FilledButton.icon(
            onPressed: (_isSavingSettings || !_areRequiredFieldsFilled)
                ? null
                : _saveSessionSettings,
            icon: const Icon(Icons.save_rounded),
            label: Text(
              _isSavingSettings ? 'Menyimpan...' : 'Simpan Pengaturan Sesi',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: _deleteThisSession,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            label: const Text(
              'Hapus Sesi Ini',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: Colors.red.shade300),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================
  // TAB 2: DAFTAR PERTANYAAN
  // ========================================================
  Widget _buildQuestionsTab(ThemeData theme, ColorScheme colorScheme) {
    return ResponsiveLayout(
      maxWidth: 720,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openQuestionEditor(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Pertanyaan'),
        ),
        body: _questions.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.quiz_outlined, size: 64, color: colorScheme.outlineVariant),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum ada pertanyaan di sesi ini',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Klik tombol Tambah Pertanyaan di bawah untuk mulai.'),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80, top: 12),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final q = _questions[index];
                  final isChoice = q.type == 'choice';

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
                    ),
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '#${q.orderIndex}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                    ),

                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isChoice ? Colors.blue.shade100 : Colors.teal.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isChoice ? 'Pilihan Ganda' : 'Isian Teks',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isChoice ? Colors.blue.shade900 : Colors.teal.shade900,
                                        ),
                                      ),
                                    ),

                                    if (q.isFirst)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.pink.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.star_rounded, size: 12, color: Colors.pink.shade800),
                                            const SizedBox(width: 2),
                                            Text(
                                              'Mulai Dari Sini',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.pink.shade900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),

                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                    onPressed: () => _openQuestionEditor(q),
                                    tooltip: 'Edit',
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.all(6),
                                    constraints: const BoxConstraints(),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                    onPressed: () => _deleteQuestion(q),
                                    tooltip: 'Hapus',
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.all(6),
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          Text(
                            q.questionText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          if (isChoice) ...[
                            Column(
                              children: q.options.map((opt) {
                                final isEnding = opt.nextAction == 'ending';
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.arrow_right_rounded, size: 18),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: theme.textTheme.bodyMedium,
                                            children: [
                                              TextSpan(
                                                text: '${opt.text} ',
                                                style: const TextStyle(fontWeight: FontWeight.w600),
                                              ),
                                              TextSpan(
                                                text: isEnding
                                                    ? '➔ Halaman Akhir ("${opt.endingText ?? ''}")'
                                                    : '➔ Lanjut ke ID: ${opt.targetQuestionId ?? '-'}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isEnding ? Colors.purple : Colors.blue.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ] else ...[
                            Row(
                              children: [
                                Icon(
                                  q.nextAction == 'ending'
                                      ? Icons.flag_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: q.nextAction == 'ending' ? Colors.purple : Colors.blue,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    q.nextAction == 'ending'
                                        ? 'Setelah isi ➔ Halaman Akhir ("${q.endingText ?? ''}")'
                                        : 'Setelah isi ➔ Lanjut ke pertanyaan ID: ${q.targetQuestionId ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: q.nextAction == 'ending' ? Colors.purple : Colors.blue.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  // Helper untuk formatting tanggal aman tanpa melempar exception unhandled
  String _formatDateTime(DateTime dt) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
    } catch (_) {
      try {
        return DateFormat('dd MMM yyyy, HH:mm').format(dt);
      } catch (_) {
        return dt.toString().split('.').first;
      }
    }
  }

  // ========================================================
  // TAB 3: JAWABAN MASUK (SUBMISSIONS KHUSUS SESI INI)
  // ========================================================
  Widget _buildSubmissionsTab(ThemeData theme, ColorScheme colorScheme) {
    if (_submissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mark_email_unread_outlined, size: 64, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Jawaban untuk Sesi Ini',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Begitu si cewe mengirim jawaban di sesi "${_session.name}",\nhasilnya akan otomatis tersimpan dan muncul di sini.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withOpacity(0.8),
              ),
            ),
          ],
        ),
      );
    }

    return ResponsiveLayout(
      maxWidth: 720,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 40, top: 12),
        itemCount: _submissions.length,
        itemBuilder: (context, index) {
          final sub = _submissions[index];
          final dateFormatted = _formatDateTime(sub.createdAt);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
            ),
            color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorScheme.primaryContainer,
                              ),
                              child: Icon(
                                Icons.mark_chat_read_rounded,
                                size: 18,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jawaban #${_submissions.length - index}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    dateFormatted,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: Colors.red.shade400,
                        onPressed: () => _deleteSubmission(sub, _submissions.length - index),
                        tooltip: 'Hapus jawaban',
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  ...sub.answers.map((ans) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ans.questionText,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colorScheme.outlineVariant.withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              ans.answer,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  if (sub.finalEndingText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.flag_rounded, size: 16, color: colorScheme.secondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pesan Akhir Ditampilkan: "${sub.finalEndingText}"',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: colorScheme.onSecondaryContainer,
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
          );
        },
      ),
    );
  }
}
