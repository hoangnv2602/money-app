import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/app_lock_cubit.dart';

/// Các chấm mã PIN và bàn phím số. Dùng bàn phím riêng thay vì bàn phím của máy: bàn phím
/// máy có thể ghi nhớ hoặc gợi ý lại những gì vừa gõ.
class PinEntry extends StatefulWidget {
  final String title;
  final String? hint;

  /// Trả câu báo lỗi khi mã không dùng được; null là xong.
  final Future<String?> Function(String pin) onCompleted;

  /// Chưa tới lúc này thì không cho gõ.
  final DateTime? retryAt;

  final VoidCallback? onBiometric;

  const PinEntry({
    super.key,
    required this.title,
    this.hint,
    required this.onCompleted,
    this.retryAt,
    this.onBiometric,
  });

  @override
  State<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<PinEntry> {
  String _pin = '';
  String? _error;
  bool _checking = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _watchWait();
  }

  @override
  void didUpdateWidget(PinEntry old) {
    super.didUpdateWidget(old);
    if (old.retryAt != widget.retryAt) _watchWait();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int get _secondsLeft {
    final left = widget.retryAt?.difference(DateTime.now()).inMilliseconds ?? 0;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  void _watchWait() {
    _ticker?.cancel();
    if (_secondsLeft == 0) return;

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
        _error = null;
      }
      setState(() {});
    });
  }

  Future<void> _press(String digit) async {
    if (_checking || _secondsLeft > 0 || _pin.length >= AppLockCubit.pinLength) return;

    HapticFeedback.selectionClick();
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length < AppLockCubit.pinLength) return;

    _checking = true;
    final error = await widget.onCompleted(_pin);
    if (!mounted) return;

    if (error != null) HapticFeedback.heavyImpact();
    setState(() {
      _checking = false;
      _pin = '';
      _error = error;
    });
  }

  void _erase() {
    if (_checking || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = _secondsLeft;
    final message = waiting > 0 ? l10n.pinTryAgainIn(waiting) : _error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        if (widget.hint case final hint?) ...[
          const SizedBox(height: 8),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
        const SizedBox(height: 24),
        Semantics(
          label: l10n.pinDigitsEntered(_pin.length, AppLockCubit.pinLength),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < AppLockCubit.pinLength; i++)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? AppTheme.primaryColor : null,
                    border: Border.all(
                      color: i < _pin.length ? AppTheme.primaryColor : AppTheme.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Giữ chỗ sẵn hai dòng để bàn phím không nhảy đúng lúc đang gõ.
        SizedBox(
          height: 40,
          child: message == null
              ? null
              : Semantics(
                  liveRegion: waiting == 0,
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(fontSize: 14, color: AppTheme.onSurface(AppTheme.errorColor)),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          _row([for (final digit in row) _digit(digit)]),
        _row([
          widget.onBiometric == null
              ? const SizedBox.shrink()
              : _key(
                  onTap: widget.onBiometric!,
                  label: l10n.unlockWithBiometrics,
                  child: Icon(Icons.fingerprint, size: 30, color: AppTheme.primaryColor),
                ),
          _digit('0'),
          _key(
            onTap: _erase,
            label: l10n.pinErase,
            child: Icon(Icons.backspace_outlined, size: 24, color: AppTheme.textPrimary),
          ),
        ]),
      ],
    );
  }

  Widget _row(List<Widget> keys) => Row(
    textDirection: TextDirection.ltr,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final key in keys)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: SizedBox(width: 68, height: 68, child: key),
        ),
    ],
  );

  Widget _digit(String digit) => _key(
    onTap: () => _press(digit),
    label: digit,
    filled: true,
    child: Text(
      digit,
      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
    ),
  );

  Widget _key({
    required VoidCallback onTap,
    required String label,
    required Widget child,
    bool filled = false,
  }) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: filled ? AppTheme.cardColor : Colors.transparent,
      shape: CircleBorder(side: filled ? BorderSide(color: AppTheme.borderColor) : BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(child: child),
      ),
    ),
  );
}
