import 'package:flutter_bloc/flutter_bloc.dart';

/// [Cubit] tự bỏ qua `emit` sau khi đã đóng thay vì ném `StateError`.
///
/// Một cubit hay bị đóng giữa chừng một thao tác bất đồng bộ đang chạy dở — điều hướng
/// sang màn khác, hoặc phiên đăng nhập hết hạn kéo người dùng về màn đăng nhập trong
/// lúc một request vẫn còn đang chờ đổi token. Request đó vẫn tiếp tục trong nền và gọi
/// `emit` khi xong, ném "Cannot emit new states after calling close" mà không ai bắt
/// được vì đã ra khỏi try/catch của caller từ lâu.
///
/// Tự kiểm `isClosed` trước từng `emit` là việc phải nhớ làm ở mọi hàm có `await` rồi
/// `emit` — rất dễ quên và rải khắp nơi. Mọi cubit trong app nên kế thừa lớp này thay vì
/// [Cubit] thẳng để được chặn một lần cho chắc.
abstract class SafeCubit<State> extends Cubit<State> {
  SafeCubit(super.initialState);

  @override
  void emit(State state) {
    if (isClosed) return;
    super.emit(state);
  }
}
