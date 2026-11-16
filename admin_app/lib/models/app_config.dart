class AppConfig {
  final int id;
  final String authPasscode;
  final String fonnteToken;
  final String targetPhone;
  final String soundUrl;

  AppConfig({
    required this.id,
    required this.authPasscode,
    required this.fonnteToken,
    required this.targetPhone,
    required this.soundUrl,
  });

  factory AppConfig.defaults() {
    return AppConfig(
      id: 1,
      authPasscode: 'password123',
      fonnteToken: '',
      targetPhone: '',
      soundUrl:
          'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3?filename=romantic-piano-112199.mp3',
    );
  }

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      id: json['id'] as int? ?? 1,
      authPasscode: json['auth_passcode'] as String? ?? 'password123',
      fonnteToken: json['fonnte_token'] as String? ?? '',
      targetPhone: json['target_phone'] as String? ?? '',
      soundUrl: json['sound_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'auth_passcode': authPasscode,
      'fonnte_token': fonnteToken,
      'target_phone': targetPhone,
      'sound_url': soundUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  AppConfig copyWith({
    int? id,
    String? authPasscode,
    String? fonnteToken,
    String? targetPhone,
    String? soundUrl,
  }) {
    return AppConfig(
      id: id ?? this.id,
      authPasscode: authPasscode ?? this.authPasscode,
      fonnteToken: fonnteToken ?? this.fonnteToken,
      targetPhone: targetPhone ?? this.targetPhone,
      soundUrl: soundUrl ?? this.soundUrl,
    );
  }
}
