import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_list_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';

/// Mỗi kỳ trả về một con số chi khác nhau, để nhìn vào màn hình là biết đang hiển thị
/// dữ liệu của kỳ nào.
class _FakeTransactionRepository implements TransactionRepository {
  /// Số tiền chi theo tháng của mốc bắt đầu; tháng nào không khai thì coi như rỗng.
  static const _expenseByMonth = {8: 111000.0, 7: 222000.0, 6: 333000.0};

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    final amount = _expenseByMonth[startDate?.month] ?? 999000.0;

    return [
      Transaction(
        id: 'tx-${startDate?.month}',
        walletId: 'w1',
        description: 'Chi tháng ${startDate?.month}',
        amount: amount,
        type: TransactionType.expense,
        transactionDate: startDate ?? DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return TransactionTotals(
      expense: _expenseByMonth[startDate?.month] ?? 999000.0,
      count: 1,
    );
  }

  @override
  Future<Transaction> getTransaction(String id) => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction(Map<String, dynamic> data) =>
      throw UnimplementedError();
  @override
  Future<void> createTransfer(Map<String, dynamic> data) => throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data) =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) => throw UnimplementedError();
}

class _FakeWalletRepository implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => const [
        Wallet(id: 'w1', customerId: 'c1', name: 'Ví chính', balance: 1000000),
      ];

  @override
  Future<Wallet> createWallet(Map<String, dynamic> data) => throw UnimplementedError();
  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) =>
      throw UnimplementedError();
  @override
  Future<void> deleteWallet(String id) => throw UnimplementedError();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
  });

  setUp(() {
    sl.registerFactory<TransactionCubit>(
        () => TransactionCubit(_FakeTransactionRepository()));
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
  });

  tearDown(() => sl.reset());

  testWidgets('trang kề hiện số liệu của chính nó ngay giữa cú vuốt', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: TransactionListPage()));
    await tester.pumpAndSettle();

    // Mở màn là ở "Tháng này" (tháng 8 trong dữ liệu giả).
    expect(find.text('Chi tháng 8'), findsOneWidget,
        reason: 'kỳ đang xem phải hiện giao dịch của chính nó');

    // Nạp trước hai kỳ kề đã chạy sau khi kỳ hiện tại xong.
    await tester.pumpAndSettle();

    // Kéo sang phải = lùi về tháng trước, nhưng chưa thả tay: cả hai trang cùng ở trên
    // màn hình, đúng khoảnh khắc trước đây cả ba trang hiện chung một bộ số liệu.
    final gesture = await tester.startGesture(const Offset(210, 600));
    await gesture.moveBy(const Offset(300, 0));
    await tester.pump();

    // Ngay lúc này cả hai trang cùng nằm trên màn hình, mỗi trang phải là số của nó.
    expect(find.text('Chi tháng 7'), findsOneWidget,
        reason: 'trang kề phải hiện giao dịch của tháng trước ngay giữa cú vuốt');
    expect(find.text('Chi tháng 8'), findsOneWidget,
        reason: 'trang đang xem vẫn giữ giao dịch của nó');

    await gesture.up();
    await tester.pumpAndSettle();

    // Thả tay xong thì đã đứng hẳn ở tháng trước.
    expect(find.text('Chi tháng 7'), findsOneWidget);
    expect(find.text('Chi tháng 8'), findsNothing);
  });

  testWidgets('thanh kỳ sáng sang tab mới ngay giữa cú vuốt, chưa cần thả tay',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: TransactionListPage()));
    await tester.pumpAndSettle();

    // Đang ở "Tháng này": thanh kỳ là [Tháng trước | Tháng này | Tương lai].
    expect(find.text('Tương lai'), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(210, 600));
    await gesture.moveBy(const Offset(300, 0));
    await tester.pump();

    // Đã qua nửa đường: kỳ hiện tại thành "Tháng trước" nên cửa sổ ba ô trượt theo và
    // "Tương lai" rời khỏi thanh — trước đây phải thả tay xong mới thấy.
    expect(find.text('Tương lai'), findsNothing,
        reason: 'thanh kỳ phải đổi ngay khi vuốt qua nửa đường');

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
