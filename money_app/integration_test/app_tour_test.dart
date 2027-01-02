// Đi một vòng app trên máy thật hay máy giả lập. Ghi một giao dịch thật nên chỉ trỏ vào máy chủ thử:
// flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_tour_test.dart \
//   -d <máy> --dart-define=API_BASE_URL=... --dart-define=TEST_EMAIL=... --dart-define=TEST_PASSWORD=...
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:money_app/main.dart' as app;

const _email = String.fromEnvironment('TEST_EMAIL');
const _password = String.fromEnvironment('TEST_PASSWORD');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // semanticsEnabled tắt: trên máy thật hệ điều hành tự giữ một SemanticsHandle, khung test tưởng test quên trả.
  testWidgets('đi một vòng app', semanticsEnabled: false, (tester) async {
    final problems = <String>[];
    final original = FlutterError.onError;
    var screen = 'mở app';
    FlutterError.onError = (details) =>
        problems.add('$screen: ${details.exceptionAsString().split('\n').first}');

    // Không dùng pumpAndSettle: vòng quay chờ và con trỏ nhấp nháy làm nó không bao giờ dừng.
    Future<void> wait([int ms = 1200]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Android chỉ chụp được sau khi đổi cách vẽ, và chỉ được đổi một lần.
    var canShoot = defaultTargetPlatform != TargetPlatform.android;
    Future<void> takeScreenshot(String name) async {
      if (!canShoot) {
        await binding.convertFlutterSurfaceToImage();
        canShoot = true;
      }
      await tester.pump();
      await binding.takeScreenshot(name);
    }

    Future<void> until(Finder finder, String what, {int seconds = 25}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) {
          await takeScreenshot('99-ket');
          fail('Chờ mãi không thấy $what. Lỗi đã gặp: $problems');
        }
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // `tester.enterText` không gõ được ở bản profile trên máy thật.
    void type(Finder field, String text) => tester
        .state<EditableTextState>(find.descendant(of: field, matching: find.byType(EditableText)))
        .userUpdateTextEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
          SelectionChangedCause.keyboard,
        );

    var count = 0;
    Future<void> shot(String name) async {
      await takeScreenshot('${(count++).toString().padLeft(2, '0')}-$name');
    }

    final times = <String, int>{};
    binding.reportData = {'problems': problems, 'times': times};
    final clock = Stopwatch()..start();
    try {
      await app.main();
      AppLocalizations text() => AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
      bool signedIn() =>
          find.byType(Scaffold).evaluate().isNotEmpty && find.text(text().navOverview).evaluate().isNotEmpty;

      // Máy đang đăng nhập sẵn thì đi thẳng vào trong.
      final end = DateTime.now().add(const Duration(seconds: 25));
      while (find.byType(TextFormField).evaluate().isEmpty && !signedIn()) {
        if (DateTime.now().isAfter(end)) {
          fail('Không tới được màn đăng nhập hay Tổng quan');
        }
        await tester.pump(const Duration(milliseconds: 100));
      }
      times['mở app'] = clock.elapsedMilliseconds;
      await wait();

      final l10n = text();
      if (!signedIn()) {
        await shot('dang-nhap');
        type(find.byType(TextFormField).at(0), _email);
        type(find.byType(TextFormField).at(1), _password);
        FocusManager.instance.primaryFocus?.unfocus();
        await wait(600);
        final login = find.widgetWithText(ElevatedButton, l10n.login);
        await tester.ensureVisible(login);
        clock.reset();
        await tester.tap(login);
        await until(find.text(l10n.navOverview), 'màn Tổng quan');
        times['đăng nhập'] = clock.elapsedMilliseconds;
      }
      await wait(5000);

      for (final (name, label) in [
        ('tong-quan', l10n.navOverview),
        ('so-giao-dich', l10n.navTransactions),
        ('ngan-sach', l10n.navBudget),
        ('tai-khoan', l10n.account),
      ]) {
        screen = name;
        await tester.tap(find.text(label).last);
        await wait(1800);
        await shot(name);
      }

      screen = 'ghi-nhanh';
      await tester.tap(find.byIcon(Icons.add).last);
      await wait();
      await shot('bang-them');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await wait(700);
      await tester.tap(find.text(l10n.navOverview).last);
      await wait(700);
      await tester.ensureVisible(find.text(l10n.quickEntry).first);
      await tester.tap(find.text(l10n.quickEntry).first);
      await wait();
      type(find.byType(TextField).last, 'cà phê 35k maythu');
      await wait();
      await shot('ghi-nhanh');
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.save).last);
      await wait(2500);
      await tester.tap(find.text(l10n.navTransactions).last);
      await wait(1500);
      await shot('so-sau-khi-ghi');
      if (find.textContaining('maythu').evaluate().isEmpty) problems.add('khoản vừa ghi không hiện trong sổ');

      await tester.tap(find.text(l10n.account).last);
      await wait(800);
      for (final (name, label) in [
        ('vi', l10n.myWallets),
        ('muc-tieu', l10n.savingsGoals),
        ('so-no', l10n.debtBook),
        ('su-kien', l10n.events),
        ('danh-muc', l10n.category),
        ('dinh-ky', l10n.recurringTransactionTitle),
        ('hoa-don', l10n.bills),
        ('nhac-nho', l10n.reminders),
        ('xuat-file', l10n.exportFile),
        ('nhap-file', l10n.importFile),
        ('khoa-app', l10n.appLock),
        ('thiet-bi', l10n.loggedInDevices),
        ('cai-dat', l10n.settingsTitle),
        ('ho-tro', l10n.support),
        ('gioi-thieu', l10n.aboutUs),
      ]) {
        screen = name;
        final item = find.text(label);
        if (item.evaluate().isEmpty) {
          problems.add('$name: không thấy trong menu');
          continue;
        }
        await tester.ensureVisible(item.last);
        await wait(300);
        await tester.tap(item.last);
        await wait(1500);
        await shot(name);
        final navigators = find.byType(Navigator).evaluate();
        final navigator = tester.state<NavigatorState>(find.byElementPredicate((e) => e == navigators.first));
        if (navigator.canPop()) navigator.pop();
        await wait(700);
      }
    } catch (e) {
      problems.add('$screen: dừng giữa chừng, ${e.toString().split('\n').take(4).join(' ')}');
      await takeScreenshot('99-dung');
    } finally {
      // Khung test báo thất bại qua đúng chỗ này: quên trả lại thì test hỏng vẫn báo đạt.
      FlutterError.onError = (details) {
        problems.add(
          'lúc kết thúc: ${details.exception} ${details.stack.toString().split('\n').take(6).join(' < ')}',
        );
        original?.call(details);
      };
    }
    expect(problems, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
