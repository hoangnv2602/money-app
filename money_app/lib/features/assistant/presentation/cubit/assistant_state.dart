part of 'assistant_cubit.dart';

class AssistantState extends Equatable {
  final List<AssistantMessage> messages;
  final bool isThinking;

  /// Null = chưa hỏi câu nào nên chưa biết.
  final int? questionsLeft;
  final String? error;

  const AssistantState({
    this.messages = const [],
    this.isThinking = false,
    this.questionsLeft,
    this.error,
  });

  @override
  List<Object?> get props => [messages, isThinking, questionsLeft, error];
}
