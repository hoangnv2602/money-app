import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Đưa một file text ra khỏi app qua hộp thoại chia sẻ của hệ điều hành.
///
/// Dùng chung một API cho mọi nền tảng: trên di động/desktop mở hộp thoại chia sẻ
/// thật, trên web `share_plus` tự phát hiện Web Share API không dùng được và tự
/// chuyển sang tải file xuống — không cần tự viết code riêng cho từng nền tảng.
Future<void> shareTextFile({
  required String fileName,
  required String content,
  required String mimeType,
}) async {
  final bytes = utf8.encode(content);

  await Share.shareXFiles(
    [XFile.fromData(bytes, name: fileName, mimeType: mimeType)],
    fileNameOverrides: [fileName],
  );
}
