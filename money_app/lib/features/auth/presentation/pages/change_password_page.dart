import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../../../../core/utils/category_icon_set.dart';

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

    return FormPage(
      title: l10n.changePassword,
      saveLabel: l10n.change,
      saving: _saving,
      error: _errorMessage,
      onSave: _canSave ? _onSave : null,
      children: [
        FormCard(
          children: [
            FormTextField(
              icon: AppIcon.lock,
              label: l10n.currentPassword,
              controller: _currentController,
              isPassword: true,
              onChanged: (_) => setState(() => _errorMessage = null),
            ),
            const FormDivider(),
            FormTextField(
              icon: AppIcon.password,
              label: l10n.newPasswordMinLength,
              controller: _newController,
              isPassword: true,
              onChanged: (_) => setState(() => _errorMessage = null),
            ),
            const FormDivider(),
            FormTextField(
              icon: AppIcon.lock,
              label: l10n.confirmPassword,
              controller: _confirmController,
              isPassword: true,
              onChanged: (_) => setState(() => _errorMessage = null),
            ),
          ],
        ),
        FormNote(text: l10n.changePasswordLogsOutOtherDevices),
      ],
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
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
