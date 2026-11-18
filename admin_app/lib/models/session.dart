import 'submission.dart';

class AppSession {
  final String id;
  final String name;
  final String introTitle;
  final String introText;
  final String defaultEndingText;
  final bool allowMultipleSubmissions;
  final bool isPublished;
  final bool isAnswered;
  final String accessKey;
  final String soundUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Submission> submissions;

  AppSession({
    required this.id,
    required this.name,
    required this.introTitle,
    required this.introText,
    required this.defaultEndingText,
    required this.allowMultipleSubmissions,
    required this.isPublished,
    required this.isAnswered,
    this.accessKey = '',
    required this.soundUrl,
    required this.createdAt,
    required this.updatedAt,
    this.submissions = const [],
  });

  factory AppSession.create({
    required String name,
    String? introTitle,
    String? introText,
    String? defaultEndingText,
    bool allowMultipleSubmissions = false,
    bool isPublished = false,
    String accessKey = '',
  }) {
    final now = DateTime.now();
    return AppSession(
      id: '',
      name: name,
      introTitle: introTitle ?? 'Hai Kamu yang Selalu di Hatiku... ❤️',
      introText: introText ??
          'Sebelum kamu jawab pertanyaan-pertanyaan ini, ada satu hal yang mau aku jujurin. Dari awal kita ketemu sampai hari ini, kamu selalu berhasil bikin hari-hariku jadi lebih berwarna. Terima kasih ya udah hadir dalam hidupku. Klik tombol di bawah untuk mulai yaa...',
      defaultEndingText:
          defaultEndingText ?? 'Makasih banyak udah mau mengisi dengan tulus yaa :)',
      allowMultipleSubmissions: allowMultipleSubmissions,
      isPublished: isPublished,
      isAnswered: false,
      accessKey: accessKey,
      soundUrl: '/music.mp3',
      createdAt: now,
      updatedAt: now,
    );
  }

  factory AppSession.fromJson(Map<String, dynamic> json) {
    return AppSession(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Sesi Tanpa Nama',
      introTitle: json['intro_title'] as String? ?? 'Hai Kamu... ❤️',
      introText: json['intro_text'] as String? ?? '',
      defaultEndingText: json['default_ending_text'] as String? ?? '',
      allowMultipleSubmissions: json['allow_multiple_submissions'] as bool? ?? false,
      isPublished: json['is_published'] as bool? ?? false,
      isAnswered: json['is_answered'] as bool? ?? false,
      accessKey: json['access_key'] as String? ?? '',
      soundUrl: json['sound_url'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'intro_title': introTitle,
      'intro_text': introText,
      'default_ending_text': defaultEndingText,
      'allow_multiple_submissions': allowMultipleSubmissions,
      'is_published': isPublished,
      'is_answered': isAnswered,
      'access_key': accessKey,
      'sound_url': soundUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  AppSession copyWith({
    String? id,
    String? name,
    String? introTitle,
    String? introText,
    String? defaultEndingText,
    bool? allowMultipleSubmissions,
    bool? isPublished,
    bool? isAnswered,
    String? accessKey,
    String? soundUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Submission>? submissions,
  }) {
    return AppSession(
      id: id ?? this.id,
      name: name ?? this.name,
      introTitle: introTitle ?? this.introTitle,
      introText: introText ?? this.introText,
      defaultEndingText: defaultEndingText ?? this.defaultEndingText,
      allowMultipleSubmissions:
          allowMultipleSubmissions ?? this.allowMultipleSubmissions,
      isPublished: isPublished ?? this.isPublished,
      isAnswered: isAnswered ?? this.isAnswered,
      accessKey: accessKey ?? this.accessKey,
      soundUrl: soundUrl ?? this.soundUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      submissions: submissions ?? this.submissions,
    );
  }
}
