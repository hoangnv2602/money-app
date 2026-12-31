import 'dart:typed_data';

import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_photo_repository.dart';

/// Màn chi tiết và form sửa luôn hỏi giao dịch có ảnh nào không.
void registerNoPhotos() => sl.registerSingleton<TransactionPhotoRepository>(_NoPhotos());

class _NoPhotos implements TransactionPhotoRepository {
  @override
  Future<List<String>> idsOf(String transactionId) async => const [];
  @override
  Future<void> add(String transactionId, Uint8List bytes) async {}
  @override
  Future<void> remove(String transactionId, String photoId) async {}
  @override
  Future<Uint8List> load(String transactionId, String photoId) => throw UnimplementedError();
}
