import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Xin email đặt lại mật khẩu. Mật khẩu mới được đặt ở trang web mà email dẫn tới.
class ForgotPasswordPage extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final _emailController = TextEditingController(text: widget.initialEmail);
  bool _sending = false;
  String? _sentTo;
  String? _error;

  String get _email => _emailController.text.trim();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email;
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await sl<AuthRepository>().forgotPassword(email);
      if (mounted) setState(() => _sentTo = email);
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sentTo = _sentTo;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPasswordTitle)),
      body: sentTo == null ? _buildForm(l10n) : _buildSent(l10n, sentTo),
      bottomNavigationBar: sentTo == null
          ? FormSaveBar(
              label: l10n.sendResetLink,
              saving: _sending,
              onPressed: _email.contains('@') ? _send : null,
            )
          : FormSaveBar(
              label: l10n.backToLogin,
              onPressed: () => Navigator.pop(context),
            ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.forgotPasswordIntro,
          style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 16),
        FormCard(
          children: [
            FormTextField(
              icon: AppIcon.mail,
              label: l10n.email,
              hintText: l10n.pleaseEnterEmail,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() => _error = null),
            ),
          ],
        ),
        if (_error != null) FormErrorBox(_error!),
      ],
    );
  }

  Widget _buildSent(AppLocalizations l10n, String email) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const AppIconTile(AppIcon.mail, size: 72),
            const SizedBox(height: 16),
            Text(
              l10n.resetLinkSentTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              // "Nếu email này đã đăng ký": API cố ý không cho biết email có tồn tại hay
              // không, nên app cũng không được hứa chắc là đã gửi.
              l10n.resetLinkSentMessage(email),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => setState(() => _sentTo = null),
              child: Text(l10n.resendResetLink),
            ),
          ],
        ),
      ),
    );
  }
}
