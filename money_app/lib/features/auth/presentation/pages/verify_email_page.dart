import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/repositories/auth_repository.dart';

/// Nhập mã 6 số gửi tới email. Trả về true khi đã xác minh xong.
class VerifyEmailPage extends StatefulWidget {
  /// Ngay sau khi đăng ký thì cho bỏ qua: chỉ chia sẻ ví mới cần email đã xác minh.
  final bool canSkip;

  const VerifyEmailPage({super.key, this.canSkip = false});

  static Future<bool> open(BuildContext context, {bool canSkip = false}) async =>
      await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => VerifyEmailPage(canSkip: canSkip))) ??
      false;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _codeController = TextEditingController();
  Timer? _timer;

  /// Null = chưa gửi được mã nào.
  String? _sentTo;
  DateTime _resendAt = DateTime.now();
  bool _sending = false;
  bool _confirming = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _send();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  /// Tính từ giờ hẹn chứ không đếm lùi: điện thoại ngủ giữa chừng thì đồng hồ đếm bị đứng.
  int get _secondsLeft {
    final left = _resendAt.difference(DateTime.now()).inMilliseconds;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final result = await sl<AuthRepository>().sendEmailVerification();
      if (!mounted) return;
      if (result.alreadyVerified) {
        Navigator.pop(context, true);
        return;
      }

      _sentTo = result.email;
      _resendAt = DateTime.now().add(Duration(seconds: result.resendAfterSeconds));
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsLeft == 0) timer.cancel();
        setState(() {});
      });
    } catch (e) {
      if (mounted) _error = AppException.from(e).message;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _confirming = true;
      _error = null;
    });

    try {
      await sl<AuthRepository>().confirmEmail(_codeController.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _confirming = false;
        _error = AppException.from(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sentTo = _sentTo;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.verifyEmail),
        actions: [
          if (widget.canSkip)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.verifyLater),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            sentTo == null ? l10n.verifyEmailReason : l10n.verificationCodeSent(sentTo),
            style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          if (sentTo != null)
            FormCard(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _codeController,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: TextStyle(
                    fontSize: 28,
                    letterSpacing: 8,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '000000',
                    hintStyle: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.3)),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
              ),
            ]),
          if (_error case final message?) FormErrorBox(message),
          const SizedBox(height: 8),
          if (_sending)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Center(
              child: TextButton(
                onPressed: _secondsLeft == 0 && !_confirming ? _send : null,
                child: Text(_secondsLeft == 0
                    ? l10n.resendCode
                    : l10n.resendCodeIn(_secondsLeft)),
              ),
            ),
        ],
      ),
      bottomNavigationBar: FormSaveBar(
        label: l10n.confirmCode,
        saving: _confirming,
        onPressed: sentTo != null && _codeController.text.length == 6 ? _confirm : null,
      ),
    );
  }
}
