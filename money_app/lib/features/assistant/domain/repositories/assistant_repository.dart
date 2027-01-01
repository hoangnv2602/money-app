import 'dart:typed_data';

import '../entities/assistant_answer.dart';
import '../entities/assistant_message.dart';
import '../entities/assistant_status.dart';
import '../entities/receipt.dart';

abstract class AssistantRepository {
  /// Khớp `AssistantService.MaxImageBytes` bên API.
  static const int maxReceiptBytes = 3 * 1024 * 1024;

  /// Khớp `AssistantService.MaxQuestionLength` bên API.
  static const int maxQuestionLength = 1000;

  Future<AssistantStatus> getStatus();
  Future<AssistantStatus> setConsent(bool accepted);
  Future<Receipt> readReceipt(Uint8List image);

  /// [messages] gồm cả các câu trước: máy chủ không giữ cuộc trò chuyện.
  Future<AssistantAnswer> ask(List<AssistantMessage> messages);
}
