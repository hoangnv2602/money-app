class AssistantAnswer {
  final String text;
  final int questionsLeft;

  const AssistantAnswer({required this.text, required this.questionsLeft});

  factory AssistantAnswer.fromJson(Map<String, dynamic> json) => AssistantAnswer(
        text: json['text'] as String? ?? '',
        questionsLeft: json['questionsLeft'] as int? ?? 0,
      );
}
