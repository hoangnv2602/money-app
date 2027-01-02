import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/features/currency/data/datasources/currency_remote_datasource.dart';
import 'package:money_app/features/currency/data/repositories/currency_repository_impl.dart';
import 'package:money_app/features/currency/domain/entities/currency.dart';
import 'package:money_app/features/event/domain/entities/event.dart';
import 'package:money_app/features/event/domain/repositories/event_repository.dart';
import 'package:money_app/features/event/presentation/cubit/event_cubit.dart';
import 'package:money_app/features/recurring_transaction/domain/entities/recurring_transaction.dart';
import 'package:money_app/features/recurring_transaction/domain/repositories/recurring_transaction_repository.dart';
import 'package:money_app/features/recurring_transaction/presentation/cubit/recurring_transaction_cubit.dart';
import 'package:money_app/features/reminder/domain/entities/reminder.dart';
import 'package:money_app/features/reminder/domain/repositories/reminder_repository.dart';
import 'package:money_app/features/reminder/presentation/cubit/reminder_cubit.dart';

/// Server treo: nhận lời gọi mà không bao giờ trả lời.
Future<T> _never<T>() => Completer<T>().future;

class _Reminders extends Fake implements ReminderRepository {
  final List<Reminder>? saved;
  _Reminders(this.saved);
  @override
  Future<List<Reminder>?> getSavedReminders() async => saved;
  @override
  Future<List<Reminder>> getReminders() => _never();
}

class _Events extends Fake implements EventRepository {
  @override
  Future<List<Event>?> getSavedEvents() async => const [];
  @override
  Future<List<Event>> getEvents() => _never();
}

class _Recurring extends Fake implements RecurringTransactionRepository {
  @override
  Future<List<RecurringTransaction>?> getSavedRecurringTransactions() async => const [];
  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() => _never();
}

class _Currencies implements CurrencyRemoteDataSource {
  Future<List<Currency>> Function() answer;
  _Currencies(this.answer);
  @override
  Future<List<Currency>> getCurrencies() => answer();
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('server treo thì nhắc nhở, sự kiện, định kỳ vẫn hiện bản trong máy', () async {
    final reminders = ReminderCubit(_Reminders(const []))..loadReminders();
    final events = EventCubit(_Events(), FinanceService(FinanceLocalDataSourceImpl(db), db))
      ..loadEvents();
    final recurring = RecurringTransactionCubit(_Recurring())..loadRecurringTransactions();

    await expectLater(reminders.stream, emitsThrough(isA<ReminderLoaded>()));
    if (events.state is! EventLoaded) {
      await expectLater(events.stream, emitsThrough(isA<EventLoaded>()));
    }
    expect(recurring.state, isA<RecurringTransactionLoaded>());

    await reminders.close();
    await events.close();
    await recurring.close();
  });

  test('máy chưa từng tải thì vẫn chờ, không hiện danh sách trống', () async {
    final cubit = ReminderCubit(_Reminders(null))..loadReminders();
    await pumpEventQueue();
    expect(cubit.state, isA<ReminderLoading>());
    await cubit.close();
  });

  test('danh sách loại tiền còn lại sau khi tắt app, đúng thứ tự', () async {
    final cache = RecordCache(db, SyncDao(db));
    const list = [
      Currency(code: 'VND', name: 'Đồng', symbol: 'đ'),
      Currency(code: 'AED', name: 'Dirham', symbol: 'AED'),
    ];
    await CurrencyRepositoryImpl(_Currencies(() async => list), cache).getCurrencies();

    final reopened = CurrencyRepositoryImpl(_Currencies(_never), cache);
    expect((await reopened.getCurrencies()).map((c) => c.code), ['VND', 'AED']);
  });
}
