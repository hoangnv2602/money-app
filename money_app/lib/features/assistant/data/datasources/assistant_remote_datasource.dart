import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';
import '../../domain/entities/assistant_answer.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/entities/assistant_status.dart';
import '../../domain/entities/receipt.dart';

abstract class AssistantRemoteDataSource {
  Future<AssistantStatus> getStatus();
  Future<AssistantStatus> setConsent(bool accepted);
  Future<Receipt> readReceipt(Uint8List image);
  Future<AssistantAnswer> ask(List<AssistantMessage> messages);
}

class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  /// AI đọc sổ nhiều lượt rồi mới trả lời, lâu hơn hẳn 30 giây mặc định của app.
  static const _patience = Duration(minutes: 4);

  final ApiService _api;

  AssistantRemoteDataSourceImpl(this._api);

  @override
  Future<AssistantStatus> getStatus() async {
    final response = await _api.get('/assistant/status');
    return AssistantStatus.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AssistantStatus> setConsent(bool accepted) async {
    final response = await _api.put('/assistant/consent', data: {'accepted': accepted});
    return AssistantStatus.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Receipt> readReceipt(Uint8List image) async {
    final response = await _api.post(
      '/assistant/receipt',
      data: image,
      options: Options(contentType: 'application/octet-stream', receiveTimeout: _patience),
    );
    return Receipt.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AssistantAnswer> ask(List<AssistantMessage> messages) async {
    final response = await _api.post(
      '/assistant/ask',
      data: {'messages': [for (final message in messages) message.toJson()]},
      options: Options(receiveTimeout: _patience),
    );
    return AssistantAnswer.fromJson(response.data as Map<String, dynamic>);
  }
}
