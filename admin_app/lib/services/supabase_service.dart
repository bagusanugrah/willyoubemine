import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_config.dart';
import '../models/session.dart';
import '../models/question.dart';
import '../models/submission.dart';

class ConnectionTestResult {
  final bool success;
  final String message;
  final AppConfig? fetchedConfig;

  const ConnectionTestResult({
    required this.success,
    required this.message,
    this.fetchedConfig,
  });
}

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient? _client;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized && _client != null;

  static const String _keySupabaseUrl = 'supabase_url';
  static const String _keySupabaseAnonKey = 'supabase_anon_key';
  static const String _keyCachedPasscode = 'cached_passcode';
  static const String _keyCachedFonnteToken = 'cached_fonnte_token';
  static const String _keyCachedTargetPhone = 'cached_target_phone';

  static const String _defaultUrl = '';
  static const String _defaultKey = '';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_keySupabaseUrl) ?? _defaultUrl;
    final key = prefs.getString(_keySupabaseAnonKey) ?? _defaultKey;

    if (url.isNotEmpty && key.isNotEmpty) {
      try {
        try {
          await Supabase.initialize(
            url: url,
            // ignore: deprecated_member_use
            anonKey: key,
          );
        } catch (_) {}
        _client = SupabaseClient(url, key);
        _isInitialized = true;
      } catch (e) {
        debugPrint('Supabase init error: $e');
        _client = null;
        _isInitialized = false;
      }
    } else {
      _client = null;
      _isInitialized = false;
    }
  }

  Future<bool> connect({required String url, required String anonKey}) async {
    try {
      final cleanUrl = url.trim();
      final cleanKey = anonKey.trim();

      if (cleanUrl.isEmpty || cleanKey.isEmpty) {
        await disconnect();
        return true;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySupabaseUrl, cleanUrl);
      await prefs.setString(_keySupabaseAnonKey, cleanKey);

      try {
        await Supabase.initialize(
          url: cleanUrl,
          // ignore: deprecated_member_use
          anonKey: cleanKey,
        );
      } catch (_) {}
      _client = SupabaseClient(cleanUrl, cleanKey);
      _isInitialized = true;
      return true;
    } catch (e) {
      debugPrint('Error connecting to Supabase: $e');
      return false;
    }
  }

  Future<void> disconnect() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySupabaseUrl);
    await prefs.remove(_keySupabaseAnonKey);
    _client = null;
    _isInitialized = false;
  }

  Future<ConnectionTestResult> testConnection({
    required String url,
    required String anonKey,
  }) async {
    final cleanUrl = url.trim();
    final cleanKey = anonKey.trim();

    if (cleanUrl.isEmpty || cleanKey.isEmpty) {
      return const ConnectionTestResult(
        success: false,
        message: 'URL dan Anon Key tidak boleh kosong.',
      );
    }

    if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
      return const ConnectionTestResult(
        success: false,
        message: 'Project URL harus diawali https:// (contoh: https://xyz.supabase.co)',
      );
    }

    try {
      final tempClient = SupabaseClient(cleanUrl, cleanKey);
      final rows = await tempClient
          .from('app_config')
          .select('*')
          .limit(1)
          .timeout(const Duration(seconds: 10));

      AppConfig fetched;
      if ((rows as List).isNotEmpty) {
        fetched = AppConfig.fromJson(Map<String, dynamic>.from(rows.first));
      } else {
        fetched = AppConfig.defaults().copyWith(
          senderName: 'Bagus',
          recipientName: 'Sondang',
        );
      }

      return ConnectionTestResult(
        success: true,
        message: 'Koneksi Berhasil! Database Supabase terdeteksi dan siap digunakan. ✨',
        fetchedConfig: fetched,
      );
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('relation') && errStr.contains('does not exist')) {
        return const ConnectionTestResult(
          success: false,
          message:
              'Terhubung ke Supabase, namun tabel belum dibuat! Jalankan script supabase_schema.sql di SQL Editor Supabase kamu.',
        );
      } else if (errStr.contains('JWT') ||
          errStr.contains('apikey') ||
          errStr.contains('401') ||
          errStr.contains('403')) {
        return const ConnectionTestResult(
          success: false,
          message: 'Anon Key salah atau ditolak oleh server (Error 401/403).',
        );
      } else if (errStr.contains('TimeoutException') || errStr.contains('timed out')) {
        return const ConnectionTestResult(
          success: false,
          message: 'Koneksi time out. Pastikan Project URL benar dan koneksi internet stabil.',
        );
      }
      return ConnectionTestResult(
        success: false,
        message: 'Gagal terhubung: $errStr',
      );
    }
  }

  Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'url': prefs.getString(_keySupabaseUrl) ?? _defaultUrl,
      'key': prefs.getString(_keySupabaseAnonKey) ?? _defaultKey,
    };
  }

  // ==========================================
  // GLOBAL CONFIG
  // ==========================================
  Future<AppConfig> fetchConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedPasscode = prefs.getString(_keyCachedPasscode) ?? 'password123';
    final cachedToken = prefs.getString(_keyCachedFonnteToken) ?? '';
    final cachedPhone = prefs.getString(_keyCachedTargetPhone) ?? '';

    if (!isInitialized) {
      return AppConfig.defaults().copyWith(
        authPasscode: cachedPasscode,
        fonnteToken: cachedToken,
        targetPhone: cachedPhone,
      );
    }

    try {
      final res = await _client!
          .from('app_config')
          .select()
          .eq('id', 1)
          .maybeSingle();

      if (res != null) {
        final config = AppConfig.fromJson(Map<String, dynamic>.from(res));
        await prefs.setString(_keyCachedPasscode, config.authPasscode);
        if (config.fonnteToken.isNotEmpty) {
          await prefs.setString(_keyCachedFonnteToken, config.fonnteToken);
        }
        if (config.targetPhone.isNotEmpty) {
          await prefs.setString(_keyCachedTargetPhone, config.targetPhone);
        }
        return config;
      }
    } catch (e) {
      debugPrint('Error fetching config from Supabase: $e');
    }

    return AppConfig.defaults().copyWith(
      authPasscode: cachedPasscode,
      fonnteToken: cachedToken,
      targetPhone: cachedPhone,
    );
  }

  Future<bool> updateConfig(AppConfig config) async {
    // 1. Selalu simpan ke penyimpanan lokal HP (SharedPreferences)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCachedPasscode, config.authPasscode);
    await prefs.setString(_keyCachedFonnteToken, config.fonnteToken);
    await prefs.setString(_keyCachedTargetPhone, config.targetPhone);

    // 2. Jika terhubung ke Supabase, sinkronkan ke tabel app_config
    if (isInitialized) {
      try {
        await _client!.from('app_config').upsert(config.toJson());
      } catch (e) {
        if (e.toString().contains('sender_name') || e.toString().contains('recipient_name')) {
          try {
            final fallbackJson = config.toJson()
              ..remove('sender_name')
              ..remove('recipient_name');
            await _client!.from('app_config').upsert(fallbackJson);
          } catch (e2) {
            debugPrint('Warning syncing config to Supabase (fallback): $e2');
          }
        } else {
          debugPrint('Warning syncing config to Supabase: $e');
        }
      }
    }

    return true;
  }

  // ==========================================
  // SESSIONS CRUD
  // ==========================================
  Future<List<AppSession>> fetchSessions() async {
    if (!isInitialized) {
      return [];
    }

    try {
      final res = await _client!
          .from('sessions')
          .select()
          .order('created_at', ascending: false);

      return (res as List)
          .map((item) => AppSession.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('Error fetching sessions: $e');
      return [];
    }
  }

  Future<AppSession?> saveSession(AppSession session) async {
    if (!isInitialized) return session;

    Future<AppSession> upsert(Map<String, dynamic> payload) async {
      if (session.id.isEmpty) {
        payload.remove('id');
        final res = await _client!.from('sessions').insert(payload).select().single();
        return AppSession.fromJson(Map<String, dynamic>.from(res));
      } else {
        final res = await _client!
            .from('sessions')
            .update(payload)
            .eq('id', session.id)
            .select()
            .single();
        return AppSession.fromJson(Map<String, dynamic>.from(res));
      }
    }

    try {
      return await upsert(session.toJson());
    } catch (e) {
      // Fallback jika kolom 'access_key' belum ditambahkan di Supabase dan nilainya kosong
      if (e.toString().contains('access_key') && session.accessKey.isEmpty) {
        try {
          final fallbackJson = session.toJson()..remove('access_key');
          return await upsert(fallbackJson);
        } catch (e2) {
          debugPrint('Error saving session (fallback): $e2');
          return null;
        }
      }
      debugPrint('Error saving session: $e');
      return null;
    }
  }

  Future<bool> deleteSession(String id) async {
    if (!isInitialized) return true;

    try {
      await _client!.from('sessions').delete().eq('id', id);

      // Cek apakah masih ada sesi lain yang sedang tayang (is_published = true)
      final published = await _client!
          .from('sessions')
          .select('id')
          .eq('is_published', true)
          .limit(1);

      if ((published as List).isEmpty) {
        // Jika sesi yang baru dihapus adalah satu-satunya yang publish,
        // otomatis publish sesi terbaru yang pengaturannya sudah lengkap!
        final remainingDrafts = await _client!
            .from('sessions')
            .select()
            .order('created_at', ascending: false);

        for (final item in (remainingDrafts as List)) {
          final candidate = AppSession.fromJson(Map<String, dynamic>.from(item));
          if (candidate.isSettingsComplete) {
            await _client!.from('sessions').update({
              'is_published': true,
              'updated_at': DateTime.now().toIso8601String(),
            }).eq('id', candidate.id);
            break;
          }
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting session: $e');
      return false;
    }
  }

  Future<bool> publishSession(String sessionId) async {
    if (!isInitialized) return true;

    try {
      // 1. Unpublish all other sessions
      await _client!.from('sessions').update({'is_published': false}).neq('id', sessionId);
      // 2. Publish this session
      await _client!.from('sessions').update({'is_published': true}).eq('id', sessionId);
      return true;
    } catch (e) {
      debugPrint('Error publishing session: $e');
      return false;
    }
  }

  // ==========================================
  // QUESTIONS CRUD (PER SESI)
  // ==========================================
  Future<List<Question>> fetchQuestionsBySession(String sessionId) async {
    if (!isInitialized) {
      return [];
    }

    try {
      final res = await _client!
          .from('questions')
          .select()
          .eq('session_id', sessionId)
          .order('order_index', ascending: true);

      return (res as List)
          .map((item) => Question.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('Error fetching questions for session $sessionId: $e');
      return [];
    }
  }

  Future<bool> saveQuestion(Question question) async {
    if (!isInitialized) return true;

    try {
      final json = question.toJson();
      if (question.id.isEmpty) {
        json.remove('id');
        await _client!.from('questions').insert(json);
      } else {
        await _client!.from('questions').update(json).eq('id', question.id);
      }
      return true;
    } catch (e) {
      debugPrint('Error saving question: $e');
      return false;
    }
  }

  Future<bool> deleteQuestion(String id) async {
    if (!isInitialized) return true;

    try {
      await _client!.from('questions').delete().eq('id', id);
      return true;
    } catch (e) {
      debugPrint('Error deleting question: $e');
      return false;
    }
  }

  // ==========================================
  // SUBMISSIONS (GLOBAL & PER SESI)
  // ==========================================
  Future<List<Submission>> fetchSubmissions() async {
    if (!isInitialized) return [];

    try {
      final res = await _client!
          .from('submissions')
          .select()
          .order('created_at', ascending: false);

      return (res as List)
          .map((item) => Submission.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('Error fetching all submissions: $e');
      return [];
    }
  }

  Future<List<Submission>> fetchSubmissionsBySession(String sessionId) async {
    if (!isInitialized) return [];

    try {
      final res = await _client!
          .from('submissions')
          .select()
          .eq('session_id', sessionId)
          .order('created_at', ascending: false);

      return (res as List)
          .map((item) => Submission.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('Error fetching submissions for session $sessionId: $e');
      return [];
    }
  }

  Future<bool> deleteSubmission(String id, [String? sessionId]) async {
    if (!isInitialized) return true;

    try {
      String? targetSessionId = sessionId;
      if (targetSessionId == null || targetSessionId.isEmpty) {
        final sub = await _client!
            .from('submissions')
            .select('session_id')
            .eq('id', id)
            .maybeSingle();
        if (sub != null) {
          targetSessionId = sub['session_id'] as String?;
        }
      }

      await _client!.from('submissions').delete().eq('id', id);

      // Cek apakah masih ada jawaban tersisa untuk sesi ini di database
      if (targetSessionId != null && targetSessionId.isNotEmpty) {
        final remaining = await _client!
            .from('submissions')
            .select('id')
            .eq('session_id', targetSessionId);

        if ((remaining as List).isEmpty) {
          // Otomatis ubah status sesi menjadi Belum Dijawab
          await _client!.from('sessions').update({
            'is_answered': false,
            'updated_at': DateTime.now().toIso8601String(),
          }).eq('id', targetSessionId);
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting submission: $e');
      return false;
    }
  }

  Future<bool> resetSessionAnswerStatus(String sessionId) async {
    if (!isInitialized) return true;

    try {
      await _client!.from('sessions').update({
        'is_answered': false,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', sessionId);
      return true;
    } catch (e) {
      debugPrint('Error resetting session answer status: $e');
      return false;
    }
  }
}
