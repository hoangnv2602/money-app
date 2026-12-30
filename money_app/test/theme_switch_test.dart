import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/theme/app_theme.dart';

void main() {
  tearDown(() => AppTheme.apply(Brightness.light));

  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final (hi, lo) = la > lb ? (la, lb) : (lb, la);
    return (hi + 0.05) / (lo + 0.05);
  }

  for (final brightness in Brightness.values) {
    test('${brightness.name}: chữ đọc được trên cả nền trang lẫn nền thẻ', () {
      AppTheme.apply(brightness);

      for (final surface in [AppTheme.backgroundColor, AppTheme.cardColor]) {
        expect(contrast(AppTheme.textPrimary, surface), greaterThan(7));
        expect(contrast(AppTheme.textSecondary, surface), greaterThan(4.5));
      }
      expect(AppTheme.theme.brightness, brightness);
      expect(AppTheme.theme.scaffoldBackgroundColor, AppTheme.backgroundColor);
    });
  }
}
