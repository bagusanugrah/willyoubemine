import 'package:flutter/material.dart';
import '../models/session.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import 'session_detail_screen.dart';
import 'config_screen.dart';
import '../widgets/responsive_layout.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final _supabaseService = SupabaseService();
  List<AppSession> _sessions = [];
  bool _isLoadingSessions = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoadingSessions = true);
    final data = await _supabaseService.fetchSessions();
    if (mounted) {
      setState(() {
        _sessions = data;
        _isLoadingSessions = false;
      });
    }
  }

  Future<void> _createSessionDialog() async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.add_box_rounded, color: Colors.pink),
            SizedBox(width: 8),
            Text('Buat Sesi Baru'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Beri nama untuk sesi ini, misalnya: "Nembak Dia", "Ngajak Dinner", atau "Lamaran Nikah".',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Sesi',
                  hintText: 'Contoh: Ngajak Dinner Malam Minggu 🍷',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.favorite_rounded, color: Colors.pink),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama sesi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newSession = AppSession.create(
                  name: nameController.text.trim(),
                  isPublished: false, // Selalu mulai sebagai Draft hingga pengaturan dilengkapi & disimpan
                );
                await _supabaseService.saveSession(newSession);
                if (ctx.mounted) Navigator.pop(ctx, true);
              }
            },
            child: const Text('Buat Sesi'),
          ),
        ],
      ),
    );

    if (created == true) {
      _loadSessions();
    }
  }

  Future<void> _deleteSession(AppSession session) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Sesi?'),
        content: Text(
          'Yakin ingin menghapus sesi "${session.name}" beserta seluruh pertanyaan dan jawaban di dalamnya?',
        ),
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
      await _supabaseService.deleteSession(session.id);
      _loadSessions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi "${session.name}" berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _publishSession(AppSession session) async {
    if (!session.isSettingsComplete) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Lengkapi & simpan seluruh pengaturan sesi (kecuali Kunci Akses) terlebih dahulu sebelum publish!',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    await _supabaseService.publishSession(session.id);
    _loadSessions();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sesi "${session.name}" sekarang aktif tayang di Web! 🚀'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.pink.shade700,
        ),
      );
    }
  }

  void _openSessionDetail(AppSession session) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => SessionDetailScreen(session: session),
      ),
    );
    _loadSessions();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.favorite_rounded, color: Colors.pink, size: 24),
            const SizedBox(width: 8),
            Text(
              'Will You Be Mine?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
            onPressed: _loadSessions,
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline_rounded),
            tooltip: 'Kunci Aplikasi',
            onPressed: () {
              AuthService().lock();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildSessionsTab(),
          const ConfigScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _currentIndex = idx;
          });
          if (idx == 0) {
            _loadSessions();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers_rounded),
            label: 'Sesi Pertanyaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Pengaturan Global',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 && _supabaseService.isInitialized
          ? FloatingActionButton.extended(
              onPressed: _createSessionDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Sesi Baru'),
            )
          : null,
    );
  }

  Widget _buildSessionsTab() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoadingSessions) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_supabaseService.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 72, color: Colors.amber.shade800),
              const SizedBox(height: 16),
              const Text(
                'Belum Terhubung ke Supabase',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Hubungkan database Supabase kamu di menu Pengaturan Global untuk memuat dan mengelola sesi pertanyaan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => setState(() => _currentIndex = 1),
                icon: const Icon(Icons.settings_rounded),
                label: const Text('Buka Pengaturan Global'),
              ),
            ],
          ),
        ),
      );
    }

    if (_sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_special_outlined, size: 64, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            const Text(
              'Belum ada sesi di database Supabase',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Buat sesi baru untuk nembak, ngajak jalan, atau melamar.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _createSessionDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Sesi Pertama'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSessions,
      child: ResponsiveLayout(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80, top: 8),
          children: [
            // Header stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                'Daftar Sesi & Status Jawaban',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),

            ..._sessions.map((sess) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: sess.isPublished
                        ? Colors.green.shade400
                        : colorScheme.outlineVariant.withOpacity(0.5),
                    width: sess.isPublished ? 1.5 : 1,
                  ),
                ),
                color: sess.isPublished
                    ? Colors.green.shade50.withOpacity(0.3)
                    : colorScheme.surfaceContainerHighest.withOpacity(0.3),
                child: InkWell(
                  onTap: () => _openSessionDetail(sess),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row badges: Published status & Answered status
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
                                      color: sess.isPublished
                                          ? Colors.green.shade100
                                          : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          sess.isPublished
                                              ? Icons.cloud_done_rounded
                                              : Icons.cloud_queue_rounded,
                                          size: 13,
                                          color: sess.isPublished
                                              ? Colors.green.shade800
                                              : Colors.grey.shade800,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          sess.isPublished ? 'TAYANG DI WEB' : 'DRAFT',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: sess.isPublished
                                                ? Colors.green.shade900
                                                : Colors.grey.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Answered badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: sess.isAnswered
                                          ? Colors.pink.shade100
                                          : Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          sess.isAnswered
                                              ? Icons.favorite_rounded
                                              : Icons.hourglass_top_rounded,
                                          size: 13,
                                          color: sess.isAnswered
                                              ? Colors.pink.shade800
                                              : Colors.amber.shade900,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          sess.isAnswered ? 'SUDAH DIJAWAB ❤️' : 'BELUM DIJAWAB',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: sess.isAnswered
                                                ? Colors.pink.shade900
                                                : Colors.amber.shade900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),

                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                              onPressed: () => _deleteSession(sess),
                              tooltip: 'Hapus sesi',
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Title
                        Text(
                          sess.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),

                        Text(
                          sess.introText.trim().isEmpty
                              ? 'Belum ada isi surat pembuka...'
                              : (sess.introText.length > 80
                                  ? '${sess.introText.substring(0, 80)}...'
                                  : sess.introText),
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: sess.introText.trim().isEmpty ? FontStyle.italic : FontStyle.normal,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bottom Actions: Buka Sesi, Jadikan Live
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => _openSessionDetail(sess),
                              icon: const Icon(Icons.tune_rounded, size: 16),
                              label: const Text('Buka & Kelola Sesi'),
                            ),

                            if (!sess.isPublished)
                              OutlinedButton.icon(
                                onPressed: sess.isSettingsComplete
                                    ? () => _publishSession(sess)
                                    : null,
                                icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                                label: const Text('Publish ke Web'),
                              ),
                          ],
                        ),
                        if (!sess.isPublished && !sess.isSettingsComplete) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 14,
                                color: Colors.amber.shade800,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Lengkapi & simpan pengaturan sesi terlebih dahulu agar bisa dipublish.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.amber.shade900,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
