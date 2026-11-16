class SubmissionAnswer {
  final String questionId;
  final String questionText;
  final String answer;
  final String answeredAt;

  SubmissionAnswer({
    required this.questionId,
    required this.questionText,
    required this.answer,
    required this.answeredAt,
  });

  factory SubmissionAnswer.fromJson(Map<String, dynamic> json) {
    return SubmissionAnswer(
      questionId: json['question_id'] as String? ?? '',
      questionText: json['question_text'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      answeredAt: json['answered_at'] as String? ?? '',
    );
  }
}

class Submission {
  final String id;
  final String sessionId;
  final String clientSessionId;
  final List<SubmissionAnswer> answers;
  final String finalEndingText;
  final String deviceInfo;
  final DateTime createdAt;

  Submission({
    required this.id,
    required this.sessionId,
    required this.clientSessionId,
    required this.answers,
    required this.finalEndingText,
    required this.deviceInfo,
    required this.createdAt,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    var rawAnswers = json['answers'];
    List<SubmissionAnswer> parsed = [];
    if (rawAnswers is List) {
      parsed = rawAnswers
          .map((item) => SubmissionAnswer.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return Submission(
      id: json['id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      clientSessionId: json['client_session_id'] as String? ?? '',
      answers: parsed,
      finalEndingText: json['final_ending_text'] as String? ?? '',
      deviceInfo: json['device_info'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
