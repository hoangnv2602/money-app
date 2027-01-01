import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/app_lock_cubit.dart';
import '../widgets/pin_entry.dart';

/// Đặt mã PIN mới, hoặc hỏi lại mã đang dùng trước khi đổi và tắt.
class PinPage extends StatefulWidget {
  final bool _creating;

  const PinPage.create({super.key}) : _creating = true;
  const PinPage.confirm({super.key}) : _creating = false;

  /// True khi đã đặt xong hoặc nhập đúng mã.
  Future<bool> open(BuildContext context) async =>
      await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => this)) ?? false;

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  final _cubit = sl<AppLockCubit>();

  /// Mã vừa nhập lần đầu, chờ nhập lại cho khớp.
  String? _firstPin;

  int _length = AppLockCubit.defaultPinLength;

  Future<String?> _confirmCurrent(String pin) async {
    if (!await _cubit.tryPin(pin)) return mounted ? AppLocalizations.of(context)!.wrongPin : null;
    if (mounted) Navigator.pop(context, true);
    return null;
  }

  Future<String?> _create(String pin) async {
    final l10n = AppLocalizations.of(context)!;

    if (_firstPin == null) {
      if (_isTooEasy(pin)) return l10n.pinTooEasy;
      setState(() => _firstPin = pin);
      return null;
    }

    if (pin != _firstPin) {
      setState(() => _firstPin = null);
      return l10n.pinMismatch;
    }

    await _cubit.enable(pin);
    if (mounted) Navigator.pop(context, true);
    return null;
  }

  /// 000000 hay 123456 là những mã người ta thử đầu tiên.
  static bool _isTooEasy(String pin) {
    final steps = {for (var i = 1; i < pin.length; i++) pin.codeUnitAt(i) - pin.codeUnitAt(i - 1)};
    return steps.length == 1 && steps.first.abs() <= 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(backgroundColor: AppTheme.backgroundColor, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: BlocBuilder<AppLockCubit, AppLockState>(
              bloc: _cubit,
              builder: (context, state) => widget._creating
                  ? Column(
                      children: [
                        PinEntry(
                          // Đổi độ dài thì bỏ những số đang gõ dở.
                          key: ValueKey(_length),
                          title: _firstPin == null ? l10n.createPin : l10n.repeatPin,
                          hint: _firstPin == null ? l10n.createPinHint : l10n.repeatPinHint,
                          length: _length,
                          onCompleted: _create,
                        ),
                        if (_firstPin == null)
                          TextButton(
                            onPressed: () => setState(() => _length = _length == 6 ? 4 : 6),
                            child: Text(_length == 6 ? l10n.useFourDigitPin : l10n.useSixDigitPin),
                          ),
                      ],
                    )
                  : PinEntry(
                      title: l10n.enterCurrentPin,
                      length: _cubit.pinLength,
                      retryAt: state.retryAt,
                      onCompleted: _confirmCurrent,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
