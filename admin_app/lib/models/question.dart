class QuestionOption {
  final String id;
  final String text;
  final String nextAction; // 'question' | 'ending'
  final String? targetQuestionId;
  final String? endingText;

  QuestionOption({
    required this.id,
    required this.text,
    this.nextAction = 'ending',
    this.targetQuestionId,
    this.endingText,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as String? ?? 'opt_${DateTime.now().millisecondsSinceEpoch}',
      text: json['text'] as String? ?? '',
      nextAction: json['next_action'] as String? ?? 'ending',
      targetQuestionId: json['target_question_id'] as String?,
      endingText: json['ending_text'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'next_action': nextAction,
      'target_question_id': targetQuestionId,
      'ending_text': endingText,
    };
  }

  QuestionOption copyWith({
    String? id,
    String? text,
    String? nextAction,
    String? targetQuestionId,
    String? endingText,
  }) {
    return QuestionOption(
      id: id ?? this.id,
      text: text ?? this.text,
      nextAction: nextAction ?? this.nextAction,
      targetQuestionId: targetQuestionId ?? this.targetQuestionId,
      endingText: endingText ?? this.endingText,
    );
  }
}

class Question {
  final String id;
  final String sessionId;
  final int orderIndex;
  final String questionText;
  final String type; // 'choice' | 'text'
  final List<QuestionOption> options;
  final String nextAction; // 'question' | 'ending' (for type == 'text')
  final String? targetQuestionId;
  final String? endingText;
  final bool isFirst;

  Question({
    required this.id,
    this.sessionId = '',
    required this.orderIndex,
    required this.questionText,
    required this.type,
    this.options = const [],
    this.nextAction = 'ending',
    this.targetQuestionId,
    this.endingText,
    this.isFirst = false,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    var rawOptions = json['options'];
    List<QuestionOption> parsedOptions = [];
    if (rawOptions is List) {
      parsedOptions = rawOptions
          .map((item) => QuestionOption.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return Question(
      id: json['id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      orderIndex: json['order_index'] as int? ?? 1,
      questionText: json['question_text'] as String? ?? '',
      type: json['type'] as String? ?? 'choice',
      options: parsedOptions,
      nextAction: json['next_action'] as String? ?? 'ending',
      targetQuestionId: json['target_question_id'] as String?,
      endingText: json['ending_text'] as String?,
      isFirst: json['is_first'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      if (sessionId.isNotEmpty) 'session_id': sessionId,
      'order_index': orderIndex,
      'question_text': questionText,
      'type': type,
      'options': options.map((opt) => opt.toJson()).toList(),
      'next_action': nextAction,
      'target_question_id': targetQuestionId,
      'ending_text': endingText,
      'is_first': isFirst,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  Question copyWith({
    String? id,
    String? sessionId,
    int? orderIndex,
    String? questionText,
    String? type,
    List<QuestionOption>? options,
    String? nextAction,
    String? targetQuestionId,
    String? endingText,
    bool? isFirst,
  }) {
    return Question(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      orderIndex: orderIndex ?? this.orderIndex,
      questionText: questionText ?? this.questionText,
      type: type ?? this.type,
      options: options ?? this.options,
      nextAction: nextAction ?? this.nextAction,
      targetQuestionId: targetQuestionId ?? this.targetQuestionId,
      endingText: endingText ?? this.endingText,
      isFirst: isFirst ?? this.isFirst,
    );
  }
}
