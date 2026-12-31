import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../biometric_prompt.dart';
import '../cubit/app_lock_cubit.dart';
import 'pin_page.dart';

/// Cài đặt khoá app: bật/tắt, vân tay hoặc khuôn mặt, đổi mã PIN.
class AppLockPage extends StatefulWidget {
  const AppLockPage({super.key});

  @override
  State<AppLockPage> createState() => _AppLockPageState();
}

class _AppLockPageState extends State<AppLockPage> {
  final _cubit = sl<AppLockCubit>();
  late final Future<bool> _biometricAvailable = _cubit.biometricAvailable();

  Future<void> _toggle(bool enable) async {
    if (enable) {
      await const PinPage.create().open(context);
    } else if (await const PinPage.confirm().open(context)) {
      await _cubit.disable();
    }
  }

  Future<void> _changePin() async {
    if (!await const PinPage.confirm().open(context) || !mounted) return;
    await const PinPage.create().open(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.appLock),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
      ),
      body: BlocBuilder<AppLockCubit, AppLockState>(
        bloc: _cubit,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FormCard(
              children: [
                // Hiệu ứng chạm của ListTile vẽ lên Material gần nhất, thiếu lớp này là bị nền thẻ che mất.
                Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(l10n.appLockWithPin),
                        value: state.enabled,
                        onChanged: _toggle,
                      ),
                      if (state.enabled) ...[
                        FutureBuilder<bool>(
                          future: _biometricAvailable,
                          builder: (context, available) => available.data != true
                              ? const SizedBox.shrink()
                              : SwitchListTile(
                                  title: Text(l10n.unlockWithBiometrics),
                                  value: state.biometric,
                                  onChanged: (on) => _cubit.setBiometric(on, biometricPrompt(l10n)),
                                ),
                        ),
                        ListTile(
                          title: Text(l10n.changePin),
                          trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                          onTap: _changePin,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.appLockExplain,
                style: TextStyle(fontSize: 13, height: 1.5, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
