import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/features/assistant/domain/entities/assistant_answer.dart';
import 'package:money_app/features/assistant/domain/entities/assistant_message.dart';
import 'package:money_app/features/assistant/domain/entities/assistant_status.dart';
import 'package:money_app/features/assistant/domain/entities/receipt.dart';
import 'package:money_app/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:money_app/features/assistant/presentation/cubit/assistant_cubit.dart';
import 'package:money_app/features/assistant/presentation/cubit/assistant_status_cubit.dart';
import 'package:money_app/features/assistant/presentation/pages/assistant_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/l10n/app_localizations.dart';

class _Repository implements AssistantRepository {
  bool consented = false;
  bool premium = true;
  bool fails = false;
  final asked = <List<AssistantMessage>>[];

  AssistantStatus get _status =>
      AssistantStatus(isAvailable: true, isPremium: premium, hasConsented: consented);

  @override
  Future<AssistantStatus> getStatus() async => _status;
  @override
  Future<AssistantStatus> setConsent(bool accepted) async {
    consented = accepted;
    return _status;
  }

  @override
  Future<AssistantAnswer> ask(List<AssistantMessage> messages) async {
    asked.add(messages);
    if (fails) throw const AppException('Dịch vụ AI đang gián đoạn');
    return const AssistantAnswer(text: 'Nhà cửa nhiều nhất.', questionsLeft: 29);
  }

  @override
  Future<Receipt> readReceipt(Uint8List image) => throw UnimplementedError();
}

Wallet _wallet(String id, String currency, {bool isDefault = false}) => Wallet.fromJson({
      'id': id,
      'customerId': 'me',
      'name': id,
      'currency': currency,
      'walletType': 1,
      'initialBalance': 0,
      'balance': 0,
      'isDefault': isDefault,
      'createdAt': '2026-01-01T00:00:00Z',
    });

void main() {
  final now = DateTime(2027, 1, 1, 9);

  group('hoá đơn thành khoản chi', () {
    final receipt = Receipt.fromJson(const {
      'amount': 12.5,
      'currency': 'USD',
      'date': '2026-12-30',
      'merchant': 'Amazon',
      'categoryId': 'c',
    });

    test('vào đúng ví cùng loại tiền, giữ đúng ngày', () {
      final draft =
          receipt.toDraft([_wallet('vnd', 'VND', isDefault: true), _wallet('usd', 'USD')], now);
      expect((draft.walletId, draft.amount, draft.note, draft.categoryId),
          ('usd', 12.5, 'Amazon', 'c'));
      expect((draft.transactionDate.month, draft.transactionDate.day), (12, 30));
    });

    test('không có ví cùng loại tiền thì để trống số tiền, ghi số gốc vào ghi chú', () {
      final draft = receipt.toDraft([_wallet('vnd', 'VND')], now);
      expect(draft.amount, 0);
      expect(draft.note, 'Amazon · 12.5 USD');
    });
  });

  test('hỏi hỏng thì gỡ câu hỏi ra, câu sau vẫn gửi kèm cả cuộc trò chuyện', () async {
    final repository = _Repository()..fails = true;
    final cubit = AssistantCubit(repository);

    expect(await cubit.ask('Một'), isFalse);
    expect(cubit.state.messages, isEmpty);
    expect(cubit.state.error, isNotNull);

    repository.fails = false;
    await cubit.ask('Một');
    await cubit.ask('Hai');
    expect(repository.asked.last.map((m) => m.text), ['Một', 'Nhà cửa nhiều nhất.', 'Hai']);
    expect(cubit.state.questionsLeft, 29);
  });

  testWidgets('chưa đồng ý thì không gửi gì; đồng ý rồi mới hỏi', (tester) async {
    final repository = _Repository();
    sl.registerSingleton<AssistantStatusCubit>(AssistantStatusCubit(repository));
    sl.registerFactory<AssistantCubit>(() => AssistantCubit(repository));
    addTearDown(sl.reset);

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AssistantPage(),
    ));

    await tester.tap(find.text('Ngân sách nào sắp hết?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(repository.asked, isEmpty);

    await tester.tap(find.text('Ngân sách nào sắp hết?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(repository.asked, hasLength(1));
    expect(find.text('Nhà cửa nhiều nhất.'), findsOneWidget);
    expect(find.bySemanticsLabel('Nhà cửa nhiều nhất.'), findsOneWidget);

    repository.premium = false;
    await tester.enterText(find.byType(TextField), 'Câu nữa');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Quét hoá đơn và trợ lý AI cần gói Premium.'), findsOneWidget);
    expect(repository.asked, hasLength(1));
  });
}
