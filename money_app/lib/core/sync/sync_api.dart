import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../network/api_service.dart';

/// Một bản ghi trong gói thay đổi server gửi xuống.
class SyncItem {
  final String id;
  final bool isDeleted;
  final DateTime updatedAt;

  /// Null khi bản ghi đã bị xoá — đây là bia mộ, chỉ cần biết id.
  final Map<String, dynamic>? data;

  const SyncItem({
    required this.id,
    required this.isDeleted,
    required this.updatedAt,
    this.data,
  });

  factory SyncItem.fromJson(Map<String, dynamic> json) => SyncItem(
        id: json['id'] as String,
        isDeleted: json['isDeleted'] as bool? ?? false,
        updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
        data: json['data'] as Map<String, dynamic>?,
      );
}

/// Một ví người khác đang chia sẻ cho mình.
class SharedWallet {
  final String walletId;
  final String ownerId;
  final String ownerName;

  /// 1 = chỉ xem, 2 = được ghi giao dịch.
  final int permission;

  const SharedWallet({
    required this.walletId,
    required this.ownerId,
    required this.ownerName,
    required this.permission,
  });

  factory SharedWallet.fromJson(Map<String, dynamic> json) => SharedWallet(
        walletId: json['walletId'] as String,
        ownerId: json['ownerId'] as String,
        ownerName: json['ownerName'] as String? ?? '',
        permission: json['permission'] as int? ?? 1,
      );
}

class SyncChanges {
  /// Mốc để hỏi lần sau. **Phải dùng mốc của server**, không dùng giờ máy: hai đồng hồ
  /// lệch nhau vài giây là đủ để bỏ sót hoặc lặp lại bản ghi.
  final DateTime serverTime;

  /// Server còn thay đổi chưa gửi hết — phải gọi lại với [serverTime] vừa nhận.
  final bool hasMore;

  /// **Toàn bộ** ví đang được chia sẻ, không phải phần thay đổi. Null = server cũ chưa biết
  /// chia sẻ ví — khác hẳn danh sách rỗng, vốn nghĩa là không còn ví nào.
  final List<SharedWallet>? sharedWallets;

  final List<SyncItem> wallets;
  final List<SyncItem> transactions;
  final List<SyncItem> categories;
  final List<SyncItem> budgets;

  const SyncChanges({
    required this.serverTime,
    this.hasMore = false,
    this.sharedWallets,
    this.wallets = const [],
    this.transactions = const [],
    this.categories = const [],
    this.budgets = const [],
  });

  bool get isEmpty =>
      wallets.isEmpty && transactions.isEmpty && categories.isEmpty && budgets.isEmpty;

  factory SyncChanges.fromJson(Map<String, dynamic> json) {
    List<SyncItem> list(String key) => ((json[key] as List?) ?? const [])
        .map((e) => SyncItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return SyncChanges(
      serverTime: DateTime.parse(json['serverTime'] as String).toUtc(),
      hasMore: json['hasMore'] as bool? ?? false,
      sharedWallets: (json['sharedWallets'] as List?)
          ?.map((e) => SharedWallet.fromJson(e as Map<String, dynamic>))
          .toList(),
      wallets: list('wallets'),
      transactions: list('transactions'),
      categories: list('categories'),
      budgets: list('budgets'),
    );
  }
}

/// Lời gọi mạng phục vụ đồng bộ.
abstract class SyncApi {
  /// Thay đổi kể từ [since]; null = lấy toàn bộ (thiết bị mới cài).
  Future<SyncChanges> getChanges(DateTime? since);

  /// Gửi một thao tác trong hàng đợi lên server.
  ///
  /// [path] và [payload] lấy nguyên từ hàng đợi, nên khi thêm loại bản ghi mới chỉ phải
  /// sửa chỗ xếp hàng chứ không phải sửa ở đây.
  Future<void> push(String method, String path, Map<String, dynamic>? payload);

  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes);
  Future<Uint8List> downloadPhoto(String transactionId, String photoId);
}

class SyncApiImpl implements SyncApi {
  final ApiService _apiService;

  SyncApiImpl(this._apiService);

  @override
  Future<SyncChanges> getChanges(DateTime? since) async {
    final response = await _apiService.get(
      '/sync/changes',
      queryParameters: since == null
          ? null
          : {'since': since.toUtc().toIso8601String()},
    );

    return SyncChanges.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      _apiService.put(
        '/transactions/$transactionId/photos/$photoId',
        data: bytes,
        options: Options(contentType: 'application/octet-stream'),
      );

  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) async {
    final response = await _apiService.get(
      '/transactions/$transactionId/photos/$photoId',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data as List<int>);
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    switch (method) {
      case 'POST':
        await _apiService.post(path, data: payload);
      case 'PUT':
        await _apiService.put(path, data: payload);
      case 'DELETE':
        // Payload bỏ qua: xoá chỉ cần id nằm trong đường dẫn.
        await _apiService.delete(path);
      default:
        throw ArgumentError('Phương thức không hỗ trợ: $method');
    }
  }
}
