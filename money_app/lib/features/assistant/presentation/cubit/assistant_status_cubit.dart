import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/entities/assistant_status.dart';
import '../../domain/repositories/assistant_repository.dart';

/// Dùng chung một bản: nút cộng, tab Tài khoản và Cài Đặt cùng hiện hay cùng ẩn theo nó.
class AssistantStatusCubit extends SafeCubit<AssistantStatus> {
  final AssistantRepository _repository;

  AssistantStatusCubit(this._repository) : super(const AssistantStatus());

  Future<AssistantStatus> load() async {
    try {
      emit(await _repository.getStatus());
    } catch (e) {
      AppLog.info('Chưa hỏi được trạng thái trợ lý AI: $e');
    }
    return state;
  }

  Future<void> setConsent(bool accepted) async => emit(await _repository.setConsent(accepted));

  /// Người sau đăng nhập trên máy này không được thừa hưởng lời đồng ý của người trước.
  void clear() => emit(const AssistantStatus());
}
