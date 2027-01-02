import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/core/utils/category_icon_set.dart';
import 'package:money_app/core/utils/category_icons.dart';
import 'package:money_app/core/widgets/app_icon_tile.dart';
import 'package:money_app/core/widgets/category_glyph.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_form_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

import 'support/fake_plan_limits.dart';

const _wallet = Wallet(id: 'a', customerId: 'c', name: 'Zxq', balance: 0, color: '#22C55E');

class _Wallets implements WalletRepository {
  UpdateWalletRequest? sent;

  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => [_wallet];

  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async {
    sent = request;
    return request.applyTo(_wallet);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  (String, String) look(String name, {int type = 1, String? icon}) =>
      walletLook(name: name, walletType: type, icon: icon, color: '#22C55E');

  test('hình đã chọn, rồi tới tên, rồi tới loại ví', () {
    expect(look('Mua xe', icon: 'safe'), ('safe', categoryIconColor('safe')));
    expect(look('Mua xe', type: 4), ('directions_car', categoryIconColor('directions_car')));
    expect(look('Zxq'), ('payments', '#22C55E'));
    // Tên ngân hàng hay tên thẻ không được che mất loại ví.
    expect(look('Thẻ mua sắm', type: 5), ('credit_card', '#22C55E'));
  });

  test('mọi hình ở nhóm Ví đều vẽ được', () {
    for (final icon in walletIconNames) {
      expect(categoryIconName(icon), icon);
    }
  });

  testWidgets('bấm vào hình trong form để đổi, lưu đúng hình vừa chọn', (tester) async {
    final wallets = _Wallets();
    sl.registerSingleton<PlanLimitsStore>(FakePlanLimits.premium());
    sl.registerSingleton<WalletRepository>(wallets);
    sl.registerFactory<WalletCubit>(() => WalletCubit(wallets));
    addTearDown(sl.reset);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: WalletFormPage.edit(_wallet),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Chọn biểu tượng'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('icon-gold')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CategoryIconTile>(find.descendant(
        of: find.byTooltip('Chọn biểu tượng'),
        matching: find.byType(CategoryIconTile),
      )).icon,
      'gold',
    );

    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(wallets.sent?.toJson()['icon'], 'gold');
  });
}
