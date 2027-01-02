import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../biometric_prompt.dart';
import '../cubit/app_lock_cubit.dart';
import 'pin_page.dart';
import '../../../../core/utils/category_icon_set.dart';

/// Cài đặt khoá app: bật/tắt, vân tay hoặc khuôn mặt, đổi mã PIN.
class AppLockPage extends StatefulWidget {
  const AppLockPage({super.key});

  @override
  State<AppLockPage> createState() => _AppLockPageState();
}

class _AppLockPageState extends State<AppLockPage> {
  final _cubit = sl<AppLockCubit>();
  bool _hasBiometric = false;

  @override
  void initState() {
    super.initState();
    _cubit.biometricAvailable().then((available) {
      if (mounted) setState(() => _hasBiometric = available);
    });
  }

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
      ),
      body: BlocBuilder<AppLockCubit, AppLockState>(
        bloc: _cubit,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FormCard(
              children: [
                FormSwitchRow(
                  icon: AppIcon.password,
                  title: l10n.appLockWithPin,
                  value: state.enabled,
                  onChanged: _toggle,
                ),
                if (state.enabled) ...[
                  if (_hasBiometric)
                    FormSwitchRow(
                      icon: AppIcon.fingerprint,
                      title: l10n.unlockWithBiometrics,
                      value: state.biometric,
                      onChanged: (on) => _cubit.setBiometric(on, biometricPrompt(l10n)),
                    ),
                  FormLinkRow(icon: AppIcon.password, title: l10n.changePin, onTap: _changePin),
                ],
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
