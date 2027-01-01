import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Ảnh ghi vào thư mục SHOTS, mặc định `build/shots`.
Future<void> main() => integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final folder = Platform.environment['SHOTS'] ?? 'build/shots';
        await File('$folder/$name.png').create(recursive: true).then((f) => f.writeAsBytes(bytes));
        return true;
      },
      // Ảnh đã ghi riêng ở trên, chỉ in phần còn lại.
      writeResponseOnFailure: true,
      responseDataCallback: (data) async => stdout.writeln('KẾT QUẢ ${jsonEncode({...?data}..remove('screenshots'))}'),
    );
