import '../../domain/entities/bank_item.dart';
import '../../domain/entities/bank_link.dart';
import '../../domain/repositories/bank_inbox_repository.dart';
import '../../domain/services/bank_notification_parser.dart';
import '../datasources/bank_link_remote_datasource.dart';
import '../datasources/bank_notification_datasource.dart';

class BankInboxRepositoryImpl implements BankInboxRepository {
  final BankLinkRemoteDataSource _remote;
  final BankNotificationDataSource _notifications;

  BankInboxRepositoryImpl(this._remote, this._notifications);

  @override
  bool get canReadNotifications => _notifications.isSupported;

  @override
  Stream<void> get notificationChanges => _notifications.changes;

  @override
  Future<List<BankItem>> getLinkedItems() => _remote.getTransactions();

  @override
  Future<List<BankItem>> getNotifiedItems() async => [
        for (final notification in await _notifications.getAll())
          ?BankNotificationParser.parse(notification),
      ];

  @override
  Future<void> markHandled(BankItem item) async {
    if (item.source == BankItemSource.link) await _remote.markHandled(item.id);
    await _notifications.remove(item.notificationIds);
  }

  @override
  Future<bool> isReadingNotifications() => _notifications.isOn();

  @override
  Future<void> startReadingNotifications() => _notifications.turnOn();

  @override
  Future<void> stopReadingNotifications() => _notifications.turnOff();

  @override
  Future<List<BankLink>> getLinks() => _remote.getLinks();

  @override
  Future<BankLink> connect(String walletId) => _remote.connect(walletId);

  @override
  Future<void> disconnect(String walletId) => _remote.disconnect(walletId);
}
