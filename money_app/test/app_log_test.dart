import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/app_log.dart';

/// Thông báo kết quả thao tác nay đi ra debug console thay vì snackbar.
void main() {
  late List<String> printed;
  late DebugPrintCallback original;

  setUp(() {
    printed = [];
    original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message ?? '');
  });

  tearDown(() => debugPrint = original);

  test('thông báo thành công có nhãn INFO', () {
    AppLog.info('Đã lưu giao dịch');

    expect(printed, ['[INFO] Đã lưu giao dịch']);
  });

  test('thông báo lỗi có nhãn LỖI', () {
    AppLog.error('Không lưu được');

    expect(printed, ['[LỖI] Không lưu được']);
  });

  /// Snackbar cắt cụt thông điệp dài; ra console thì phải giữ nguyên toàn văn ngoại lệ.
  test('in kèm nguyên văn ngoại lệ', () {
    AppLog.error('Không xoá được', Exception('mạng hỏng'));

    expect(printed.single, contains('mạng hỏng'));
  });

  test('không có stack thì không in dòng thừa', () {
    AppLog.error('Lỗi', Exception('x'));

    expect(printed, hasLength(1));
  });

  test('có stack thì in thêm', () {
    AppLog.error('Lỗi', Exception('x'), StackTrace.current);

    expect(printed, hasLength(2));
  });
}
