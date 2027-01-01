import 'dart:typed_data';

import '../../domain/entities/assistant_answer.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/entities/assistant_status.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../datasources/assistant_remote_datasource.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  final AssistantRemoteDataSource _remote;

  AssistantRepositoryImpl(this._remote);

  @override
  Future<AssistantStatus> getStatus() => _remote.getStatus();

  @override
  Future<AssistantStatus> setConsent(bool accepted) => _remote.setConsent(accepted);

  @override
  Future<Receipt> readReceipt(Uint8List image) => _remote.readReceipt(image);

  @override
  Future<AssistantAnswer> ask(List<AssistantMessage> messages) => _remote.ask(messages);
}
