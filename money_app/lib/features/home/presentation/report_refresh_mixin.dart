import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/di/injection.dart';
import '../../../core/finance/finance_service.dart';

/// Nạp lại số liệu của các màn báo cáo khi giao dịch hoặc ví đổi.
///
/// Các màn này nhớ số liệu theo kỳ, và từ đây mở được tới tận chi tiết giao dịch để sửa,
/// xoá. Không nghe thay đổi thì quay lại vẫn thấy số cũ.
mixin ReportRefreshMixin<T extends StatefulWidget> on State<T> {
  StreamSubscription<void>? _changesSub;
  Timer? _changesDebounce;

  /// Một lượt đồng bộ ghi nhiều dòng bắn nhiều tín hiệu liền nhau, gom lại một lần.
  static const _window = Duration(milliseconds: 400);

  void onDataChanged();

  @override
  void initState() {
    super.initState();
    _changesSub = sl<FinanceService>().watchChanges().listen((_) {
      _changesDebounce?.cancel();
      _changesDebounce = Timer(_window, () {
        if (mounted) onDataChanged();
      });
    });
  }

  @override
  void dispose() {
    _changesDebounce?.cancel();
    _changesSub?.cancel();
    super.dispose();
  }
}
