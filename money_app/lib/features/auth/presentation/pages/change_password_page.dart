import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';

/// Đổi mật khẩu của chính người đang đăng nhập — trước đây là một hộp thoại, nay tách
/// thành trang riêng để có chỗ hiện lỗi rõ ràng và nút lưu cùng kiểu với các form khác
/// (xem [ProfileFormPage]).
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _saving = false;

  // AppLog chỉ in ra debug console (xem core/utils/app_log.dart) — trang này lại là
  // nơi người dùng cần biết ngay tại chỗ nếu gõ sai mật khẩu hiện tại, nên giữ thêm một
  // dòng lỗi hiện ngay trong form thay vì chỉ trông vào console.
  String? _errorMessage;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_saving &&
      _currentController.text.isNotEmpty &&
      _newController.text.length >= 6 &&
      _confirmController.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Text(
            l10n.cancel,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.changePassword,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(child: _buildForm(l10n)),
          _buildSaveBar(l10n),
        ],
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormCard(
            children: [
              FormTextField(
                icon: Icons.lock_outline,
                controller: _currentController,
                hintText: l10n.currentPassword,
                obscureText: _obscureCurrent,
                onChanged: (_) => setState(() => _errorMessage = null),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureCurrent ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                ),
              ),
              const FormDivider(),
              FormTextField(
                icon: Icons.lock_reset_outlined,
                controller: _newController,
                hintText: l10n.newPasswordMinLength,
                obscureText: _obscureNew,
                onChanged: (_) => setState(() => _errorMessage = null),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureNew ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
              const FormDivider(),
              FormTextField(
                icon: Icons.lock_outline,
                controller: _confirmController,
                hintText: l10n.confirmPassword,
                obscureText: _obscureConfirm,
                onChanged: (_) => setState(() => _errorMessage = null),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 13, color: Colors.red),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.changePasswordLogsOutOtherDevices,
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? _onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.textSecondary.withValues(
                alpha: 0.1,
              ),
              disabledForegroundColor: AppTheme.textSecondary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    l10n.change,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    final l10n = AppLocalizations.of(context)!;

    if (_newController.text != _confirmController.text) {
      setState(() => _errorMessage = l10n.passwordsDoNotMatch);
      return;
    }

    // Hỏi trước khi gọi API, không phải sau: server cần biết ngay trong cùng một lần
    // gọi có thu hồi phiên các thiết bị khác hay không (xem ChangePasswordRequest bên
    // api/). Người dùng đóng hộp thoại (`null`) thì huỷ, không đổi gì cả.
    final logoutAllDevices = await _askLogoutScope(l10n);
    if (logoutAllDevices == null || !mounted) return;

    final authCubit = context.read<AuthCubit>();
    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      await authCubit.changePassword(
        _currentController.text,
        _newController.text,
        logoutAllDevices: logoutAllDevices,
      );

      if (!mounted) return;
      AppLog.info(
        logoutAllDevices
            ? 'Đã đổi mật khẩu, hãy đăng nhập lại.'
            : 'Đã đổi mật khẩu.',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final message = AppException.from(e).message;
      setState(() {
        _saving = false;
        _errorMessage = message;
      });
      AppLog.error('Không đổi được mật khẩu: $message');
    }
  }

  Future<bool?> _askLogoutScope(AppLocalizations l10n) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logoutAllDevicesTitle),
        content: Text(l10n.logoutAllDevicesQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepAllDevicesLoggedIn),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.logoutAllDevicesConfirm,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
