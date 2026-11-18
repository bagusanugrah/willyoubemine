class AppConfig {
  final int id;
  final String authPasscode;
  final String fonnteToken;
  final String targetPhone;
  final String senderName;
  final String recipientName;
  final String soundUrl;

  AppConfig({
    required this.id,
    required this.authPasscode,
    required this.fonnteToken,
    required this.targetPhone,
    this.senderName = '',
    this.recipientName = '',
    required this.soundUrl,
  });

  factory AppConfig.defaults() {
    return AppConfig(
      id: 1,
      authPasscode: 'password123',
      fonnteToken: '',
      targetPhone: '',
      senderName: '',
      recipientName: '',
      soundUrl: '/music.mp3',
    );
  }

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final rawSender = (json['sender_name'] as String?)?.trim();
    final rawRecipient = (json['recipient_name'] as String?)?.trim();
    return AppConfig(
      id: json['id'] as int? ?? 1,
      authPasscode: json['auth_passcode'] as String? ?? 'password123',
      fonnteToken: json['fonnte_token'] as String? ?? '',
      targetPhone: json['target_phone'] as String? ?? '',
      senderName: (rawSender != null && rawSender.isNotEmpty) ? rawSender : 'Bagus',
      recipientName: (rawRecipient != null && rawRecipient.isNotEmpty) ? rawRecipient : 'Sondang',
      soundUrl: json['sound_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'auth_passcode': authPasscode,
      'fonnte_token': fonnteToken,
      'target_phone': targetPhone,
      'sender_name': senderName.trim().isNotEmpty ? senderName.trim() : 'Bagus',
      'recipient_name': recipientName.trim().isNotEmpty ? recipientName.trim() : 'Sondang',
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  AppConfig copyWith({
    int? id,
    String? authPasscode,
    String? fonnteToken,
    String? targetPhone,
    String? senderName,
    String? recipientName,
    String? soundUrl,
  }) {
    return AppConfig(
      id: id ?? this.id,
      authPasscode: authPasscode ?? this.authPasscode,
      fonnteToken: fonnteToken ?? this.fonnteToken,
      targetPhone: targetPhone ?? this.targetPhone,
      senderName: senderName ?? this.senderName,
      recipientName: recipientName ?? this.recipientName,
      soundUrl: soundUrl ?? this.soundUrl,
    );
  }
}
