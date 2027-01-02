import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../biometric_prompt.dart';
import '../cubit/app_lock_cubit.dart';
import '../widgets/pin_entry.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Màn che app khi đang khoá.
///
/// Nằm ngoài Navigator (xem `AppLockGate`) nên không mở được hộp thoại hay màn khác; bước
/// xác nhận quên mã phải vẽ ngay tại đây.
class LockScreen extends StatefulWidget {
  /// Đăng xuất khi quên mã PIN.
  final Future<void> Function() onForgotPin;

  const LockScreen({super.key, required this.onForgotPin});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _cubit = sl<AppLockCubit>();

  late final AppLifecycleListener _lifecycle;
  bool _askingBiometric = false;
  bool _wasHidden = false;
  bool _confirmingLogout = false;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _wasHidden = true,
      onResume: () {
        // Hộp hỏi khuôn mặt cũng làm app mất rồi lấy lại tiêu điểm; chỉ hỏi lại khi người
        // dùng thật sự vừa rời app, không thì huỷ xong lại hiện mãi.
        if (_wasHidden) _askBiometric();
        _wasHidden = false;
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _askBiometric());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _askBiometric() async {
    if (_askingBiometric || !mounted) return;

    _askingBiometric = true;
    await _cubit.tryBiometric(biometricPrompt(AppLocalizations.of(context)!));
    _askingBiometric = false;
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await widget.onForgotPin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _confirmingLogout ? _buildForgot(context) : _buildPin(context),
          ),
        ),
      ),
    );
  }

  Widget _buildPin(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AppLockCubit, AppLockState>(
      bloc: _cubit,
      builder: (context, state) => Column(
        children: [
          const AppIconTile(AppIcon.lock, size: 64),
          const SizedBox(height: 16),
          PinEntry(
            title: l10n.enterPin,
            length: _cubit.pinLength,
            retryAt: state.retryAt,
            onBiometric: state.biometric ? _askBiometric : null,
            onCompleted: (pin) async => await _cubit.tryPin(pin) ? null : l10n.wrongPin,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _confirmingLogout = true),
            child: Text(l10n.forgotPin),
          ),
        ],
      ),
    );
  }

  Widget _buildForgot(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Icon(Icons.logout, size: 40, color: AppTheme.primaryColor),
        const SizedBox(height: 16),
        Text(
          l10n.forgotPin,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.forgotPinExplain,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, height: 1.5, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _loggingOut ? null : _logout, child: Text(l10n.logout)),
        ),
        TextButton(
          onPressed: _loggingOut ? null : () => setState(() => _confirmingLogout = false),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
