import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_log.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../domain/entities/bank_item.dart';
import '../../domain/repositories/bank_inbox_repository.dart';
import '../../domain/services/bank_inbox.dart';

part 'bank_inbox_state.dart';

/// Dùng chung một bản cho thẻ nhắc ở Tổng quan, mục trong tab Tài khoản và màn danh sách.
class BankInboxCubit extends SafeCubit<BankInboxState> {
  final BankInboxRepository _repository;
  final TransactionRepository _transactions;

  /// Khoản từ máy chủ lần tải được gần nhất, để mất mạng không làm danh sách co lại.
  List<BankItem> _linked = const [];

  String? _linkedError;

  late final StreamSubscription<void> _changes;

  /// Nhiều thông báo tới sát nhau thì nhiều lượt đọc chạy chồng; chỉ lượt cuối được hiện.
  int _turn = 0;

  /// Câu trả lời cũ về trễ thì bỏ, không thì khoản vừa xử lý hiện lại, hay người vừa đăng nhập
  /// thấy khoản của người trước.
  int _fetch = 0;

  BankInboxCubit(this._repository, this._transactions)
      : super(BankInboxState(canRead: _repository.canReadNotifications)) {
    _changes = _repository.notificationChanges.listen((_) => _show());
  }

  @override
  Future<void> close() {
    _changes.cancel();
    return super.close();
  }

  Future<void> load() async {
    final fetch = ++_fetch;
    try {
      final linked = await _repository.getLinkedItems();
      if (fetch != _fetch) return;
      _linked = linked;
      _linkedError = null;
    } catch (e) {
      if (fetch != _fetch) return;
      _linkedError = AppException.from(e).message;
    }
    await _show();
  }

  /// Ghép với thông báo đang giữ trên máy, không gọi máy chủ.
  Future<void> _show() async {
    final turn = ++_turn;
    var notified = const <BankItem>[];
    var isReading = false;
    try {
      isReading = await _repository.isReadingNotifications();
      notified = await _repository.getNotifiedItems();
    } catch (e) {
      AppLog.error('Không đọc được thông báo ngân hàng', e);
    }

    final items = BankInbox.merge(_linked, notified);
    final recordedIds = await _recordedAmong(items);
    if (turn != _turn) return;

    emit(BankInboxState(
      items: items,
      recordedIds: recordedIds,
      canRead: _repository.canReadNotifications,
      isReading: isReading,
      isLoading: false,
      error: _linkedError,
    ));
  }

  Future<Set<String>> _recordedAmong(List<BankItem> items) async {
    if (items.isEmpty) return const {};
    try {
      final oldest = items.last.occurredAt;
      final ledger = await _transactions.getTransactions(
        startDate: DateTime(oldest.year, oldest.month, oldest.day),
        pageSize: 1000,
      );
      return {
        for (final item in items)
          if (BankInbox.looksRecorded(item, ledger)) item.id,
      };
    } catch (e) {
      AppLog.info('Chưa so được với sổ giao dịch: $e');
      return const {};
    }
  }

  /// Ném [AppException] khi máy chủ không nhận; khoản đó ở lại danh sách.
  Future<void> markHandled(BankItem item) async {
    try {
      await _repository.markHandled(item);
    } catch (e) {
      throw AppException.from(e);
    }
    _linked = _linked.where((i) => i.id != item.id).toList();
    await load();
  }

  Future<void> startReading() => _repository.startReadingNotifications();

  Future<void> stopReading() async {
    await _repository.stopReadingNotifications();
    await load();
  }

  void clear() {
    _turn++;
    _fetch++;
    _linked = const [];
    _linkedError = null;
    emit(BankInboxState(canRead: _repository.canReadNotifications));
  }
}
