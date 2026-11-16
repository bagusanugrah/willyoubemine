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

  const ConnectionTestResult({
    required this.success,
    required this.message,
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
      await tempClient
          .from('app_config')
          .select('id')
          .limit(1)
          .timeout(const Duration(seconds: 10));

      return const ConnectionTestResult(
        success: true,
        message: 'Koneksi Berhasil! Database Supabase terdeteksi dan siap digunakan. ✨',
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
    if (!isInitialized) {
      final prefs = await SharedPreferences.getInstance();
      final cachedPasscode = prefs.getString(_keyCachedPasscode) ?? 'password123';
      return AppConfig.defaults().copyWith(authPasscode: cachedPasscode);
    }

    try {
      final res = await _client!
          .from('app_config')
          .select()
          .eq('id', 1)
          .maybeSingle();

      if (res != null) {
        final config = AppConfig.fromJson(Map<String, dynamic>.from(res));
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyCachedPasscode, config.authPasscode);
        return config;
      }
    } catch (e) {
      debugPrint('Error fetching config from Supabase: $e');
    }

    return AppConfig.defaults();
  }

  Future<bool> updateConfig(AppConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCachedPasscode, config.authPasscode);

    if (!isInitialized) return true;

    try {
      await _client!.from('app_config').upsert(config.toJson());
      return true;
    } catch (e) {
      debugPrint('Error updating config: $e');
      return false;
    }
  }

  // ==========================================
  // SESSIONS CRUD
  // ==========================================
  Future<List<AppSession>> fetchSessions() async {
    if (!isInitialized) {
      return _getMockSessions();
    }

    try {
      final res = await _client!
          .from('sessions')
          .select()
          .order('created_at', ascending: false);

      final list = (res as List)
          .map((item) => AppSession.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (list.isEmpty) {
        return _getMockSessions();
      }
      return list;
    } catch (e) {
      debugPrint('Error fetching sessions: $e');
      return _getMockSessions();
    }
  }

  Future<AppSession?> saveSession(AppSession session) async {
    if (!isInitialized) return session;

    try {
      final json = session.toJson();
      if (session.id.isEmpty) {
        json.remove('id');
        final res = await _client!.from('sessions').insert(json).select().single();
        return AppSession.fromJson(Map<String, dynamic>.from(res));
      } else {
        final res = await _client!
            .from('sessions')
            .update(json)
            .eq('id', session.id)
            .select()
            .single();
        return AppSession.fromJson(Map<String, dynamic>.from(res));
      }
    } catch (e) {
      debugPrint('Error saving session: $e');
      return null;
    }
  }

  Future<bool> deleteSession(String id) async {
    if (!isInitialized) return true;

    try {
      await _client!.from('sessions').delete().eq('id', id);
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
      return _getMockQuestions(sessionId);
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
      return _getMockQuestions(sessionId);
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

  Future<bool> deleteSubmission(String id) async {
    if (!isInitialized) return true;

    try {
      await _client!.from('submissions').delete().eq('id', id);
      return true;
    } catch (e) {
      debugPrint('Error deleting submission: $e');
      return false;
    }
  }

  // Mock sessions for offline / preview
  List<AppSession> _getMockSessions() {
    final now = DateTime.now();
    return [
      AppSession(
        id: 'mock-session-1',
        name: 'Nembak Dia ❤️',
        introTitle: 'Hai Kamu yang Selalu di Hatiku... ❤️',
        introText:
            'Sebelum kamu jawab pertanyaan-pertanyaan ini, ada satu hal yang mau aku jujurin. Dari awal kita ketemu sampai hari ini, kamu selalu berhasil bikin hari-hariku jadi lebih berwarna. Terima kasih ya udah hadir dalam hidupku. Klik tombol di bawah untuk mulai yaa...',
        defaultEndingText: 'Makasih banyak udah mau mengisi dengan tulus yaa :)',
        allowMultipleSubmissions: false,
        isPublished: true,
        isAnswered: false,
        soundUrl: '/music.mp3',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      AppSession(
        id: 'mock-session-2',
        name: 'Ngajak Dinner Malam Minggu 🍷✨',
        introTitle: 'Hai Cantik... Mau Jalan Bareng Ga? 🌹',
        introText:
            'Weekend ini kamu ada acara ga? Aku pengen ajak kamu dinner di tempat yang spesial...',
        defaultEndingText: 'Yeay! Nanti aku jemput jam 7 malam yaa ❤️',
        allowMultipleSubmissions: false,
        isPublished: false,
        isAnswered: false,
        soundUrl: '/music.mp3',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now,
      ),
    ];
  }

  List<Question> _getMockQuestions(String sessionId) {
    return [
      Question(
        id: 'q-demo-1',
        sessionId: sessionId,
        orderIndex: 1,
        questionText:
            'Jujur ya, selama ini kamu ngerasa nyaman dan bahagia ga pas ngobrol bareng aku? 😊',
        type: 'choice',
        isFirst: true,
        options: [
          QuestionOption(
            id: 'opt-demo-1',
            text: 'Nyaman dan seneng banget kok! 🥰',
            nextAction: 'question',
            targetQuestionId: 'q-demo-2',
          ),
          QuestionOption(
            id: 'opt-demo-2',
            text: 'Biasa aja sih sebenernya hehe 🙈',
            nextAction: 'question',
            targetQuestionId: 'q-demo-2',
          ),
        ],
      ),
      Question(
        id: 'q-demo-2',
        sessionId: sessionId,
        orderIndex: 2,
        questionText: 'Mau ga jadi pacar aku? ❤️',
        type: 'choice',
        options: [
          QuestionOption(
            id: 'opt-demo-3',
            text: 'Iya, aku mau jadi pacar kamu! 🥰❤️',
            nextAction: 'ending',
            endingText:
                'Makasih banyak udah mau jadi pacar aku! :) Aku janji bakal selalu berusaha jadi yang terbaik buat kamu, selalu jagain kamu, dan ga bakal bikin kamu nyesel. I love you so much! ❤️✨',
          ),
          QuestionOption(
            id: 'opt-demo-4',
            text: 'Engga dulu yaa... 🥺',
            nextAction: 'question',
            targetQuestionId: 'q-demo-3',
          ),
        ],
      ),
      Question(
        id: 'q-demo-3',
        sessionId: sessionId,
        orderIndex: 3,
        questionText: 'Boleh tahu kenapa kamu belum bisa nerima aku? 🥺',
        type: 'text',
        nextAction: 'ending',
        endingText:
            'Ya meskipun aku sakit hati karena kamu nolak aku, tapi aku hargain keputusan kamu. Makasih ya udah jujur sama perasaan kamu, kamu tetap orang baik di mataku. Semoga kamu selalu bahagia! 😊',
      ),
    ];
  }
}
