import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/repositories/assistant_repository.dart';

part 'assistant_state.dart';

class AssistantCubit extends SafeCubit<AssistantState> {
  final AssistantRepository _repository;

  AssistantCubit(this._repository) : super(const AssistantState());

  /// Trả về false khi hỏi hỏng: câu hỏi bị gỡ khỏi cuộc trò chuyện để người dùng gửi lại.
  Future<bool> ask(String question) async {
    final text = question.trim();
    if (text.isEmpty || state.isThinking) return true;

    final before = state.messages;
    final asked = [...before, AssistantMessage(fromUser: true, text: text)];
    emit(AssistantState(messages: asked, isThinking: true, questionsLeft: state.questionsLeft));

    try {
      final answer = await _repository.ask(asked);
      emit(AssistantState(
        messages: [...asked, AssistantMessage(fromUser: false, text: answer.text)],
        questionsLeft: answer.questionsLeft,
      ));
      return true;
    } catch (e) {
      emit(AssistantState(
        messages: before,
        questionsLeft: state.questionsLeft,
        error: AppException.from(e).message,
      ));
      return false;
    }
  }
}
