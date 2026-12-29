class Question {
  final String id;
  final String topic;
  final String question;
  final String answer;

  const Question({
    required this.id,
    required this.topic,
    required this.question,
    required this.answer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      topic: json['topic'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
    );
  }
}
