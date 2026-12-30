import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/cubit/safe_cubit.dart';

class _CounterCubit extends SafeCubit<int> {
  _CounterCubit() : super(0);

  Future<void> incrementAfter(Duration delay) async {
    await Future<void>.delayed(delay);
    emit(state + 1);
  }
}

void main() {
  /// Đây chính là lỗi thật: một cubit bị đóng (điều hướng sang màn khác, phiên đăng
  /// nhập hết hạn) trong lúc một thao tác bất đồng bộ vẫn đang chờ — request đó vẫn
  /// chạy tiếp và gọi `emit` sau khi đóng, ném "Cannot emit new states after calling
  /// close" mà không ai bắt được.
  test('emit sau khi đóng bị bỏ qua thay vì ném lỗi', () async {
    final cubit = _CounterCubit();

    final pending = cubit.incrementAfter(const Duration(milliseconds: 50));
    await cubit.close();

    // Không được ném StateError — trước đây `emit` của Cubit gốc sẽ ném ở đây.
    await pending;
  });

  test('emit bình thường khi cubit còn mở vẫn hoạt động như cũ', () async {
    final cubit = _CounterCubit();
    addTearDown(cubit.close);

    await cubit.incrementAfter(Duration.zero);

    expect(cubit.state, 1);
  });
}
