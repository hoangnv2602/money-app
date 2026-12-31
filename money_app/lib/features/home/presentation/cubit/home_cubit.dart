import 'dart:async';

import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/repositories/home_repository.dart';

part 'home_state.dart';

/// Nguồn dữ liệu duy nhất của màn hình tổng quan. Các widget con đọc chung một state
/// thay vì mỗi widget tự gọi API — trước đây BalanceCard và RecentTransactions mỗi cái
/// tự tạo cubit riêng nên mở màn hình là bắn trùng request.
class HomeCubit extends SafeCubit<HomeState> {
  final HomeRepository _repository;

  int _month = MonthStart.of(DateTime.now()).month;
  int _year = MonthStart.of(DateTime.now()).year;

  StreamSubscription<void>? _localChangesSub;
  Timer? _localChangesDebounce;

  /// Cùng cửa sổ gom tín hiệu với TransactionCubit — một lượt đồng bộ ghi nhiều dòng
  /// bắn nhiều tín hiệu liên tiếp, dồn lại tránh gọi `getOverview` (một request mạng)
  /// nhiều lần liền cho cùng một đợt thay đổi.
  static const Duration _localChangesWindow = Duration(milliseconds: 400);

  /// [localChanges] bắn mỗi khi ví hoặc giao dịch trong máy đổi. Thiếu chỗ nghe này thì
  /// bật/tắt "Không tính vào tổng" của một ví ở màn khác xong quay lại đây, tổng số dư
  /// vẫn đứng yên cho tới lần `load()` kế tiếp — bản thân đổi ví không tự báo cho
  /// HomeCubit biết.
  HomeCubit(this._repository, {Stream<void>? localChanges}) : super(HomeInitial()) {
    _localChangesSub = localChanges?.listen((_) {
      _localChangesDebounce?.cancel();
      _localChangesDebounce = Timer(_localChangesWindow, () {
        if (state is HomeLoaded) refresh();
      });
    });
  }

  @override
  Future<void> close() {
    _localChangesDebounce?.cancel();
    _localChangesSub?.cancel();
    return super.close();
  }

  int get month => _month;
  int get year => _year;

  Future<void> load({int? month, int? year}) async {
    final previous = state;
    final changedPeriod =
        (month != null && month != _month) || (year != null && year != _year);

    _month = month ?? _month;
    _year = year ?? _year;

    // Chỉ hiện vòng quay khi thật sự chưa có gì để hiện, hoặc khi đổi sang tháng khác
    // (giữ số của tháng cũ trong lúc chờ là hiển thị sai tháng).
    //
    // Nếu không, mỗi lần nạp lại sau khi đóng sheet thêm giao dịch sẽ quét sạch màn
    // hình rồi vẽ lại từ đầu — chớp một nhịp rất khó chịu dù dữ liệu gần như y hệt.
    if (previous is! HomeLoaded || changedPeriod) emit(HomeLoading());

    try {
      emit(HomeLoaded(await _repository.getOverview(month: _month, year: _year)));
    } catch (e) {
      // Đang có dữ liệu cũ thì giữ nguyên: đây thường là lượt làm mới ngầm, không có
      // gì để người dùng phải xử lý.
      if (previous is HomeLoaded && !changedPeriod) {
        emit(previous);
        return;
      }

      emit(HomeError(AppException.from(e).message));
    }
  }

  /// Kéo để làm mới, hoặc gọi sau khi thêm/sửa/xoá giao dịch.
  Future<void> refresh() => load();
}
