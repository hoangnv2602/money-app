import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/user.dart';
import '../../domain/requests/update_customer_request.dart';
import '../cubit/auth_cubit.dart';
import 'delete_account_page.dart';

/// Sửa hồ sơ của chính người đang đăng nhập: họ tên, số điện thoại, ngày sinh, địa chỉ.
///
/// Email không sửa được ở đây — đó là định danh đăng nhập, đổi email là việc khác hẳn
/// (cần xác thực lại), không phải một trường hồ sơ thông thường.
class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  DateTime? _dateOfBirth;
  String _email = '';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final state = context.read<AuthCubit>().state;
    final user = state is AuthAuthenticated ? state.user : null;
    _fillFrom(user);
  }

  void _fillFrom(User? user) {
    _nameController.text = user?.name ?? '';
    _phoneController.text = user?.phoneNumber ?? '';
    _addressController.text = user?.address ?? '';
    _dateOfBirth = user?.dateOfBirth;
    _email = user?.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  bool get _canSave => !_saving && _nameController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FormPage(
      title: l10n.accountInfo,
      saving: _saving,
      error: _error,
      onSave: _canSave ? _onSave : null,
      children: [
        FormCard(
          children: [
            FormTextField(
              icon: Icons.badge_outlined,
              label: l10n.fullName,
              hintText: l10n.pleaseEnterFullName,
              controller: _nameController,
              onChanged: (_) => setState(() {}),
            ),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.email_outlined,
              iconColor: AppTheme.textSecondary,
              label: l10n.email,
              value: _email,
              valueColor: AppTheme.textSecondary,
            ),
          ],
        ),
        FormCard(
          children: [
            FormTextField(
              icon: Icons.phone_outlined,
              label: l10n.phoneNumberLabel,
              controller: _phoneController,
              hintText: l10n.phoneNumberHint,
              keyboardType: TextInputType.phone,
            ),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.cake_outlined,
              label: l10n.dateOfBirthLabel,
              value: _dateOfBirth == null ? l10n.notSetYet : AppDateFormat.date(_dateOfBirth!),
              isEmpty: _dateOfBirth == null,
              onTap: _pickDateOfBirth,
              onClear: () => setState(() => _dateOfBirth = null),
            ),
            const FormDivider(),
            FormTextField(
              icon: Icons.location_on_outlined,
              label: l10n.addressLabel,
              controller: _addressController,
              hintText: l10n.addressHint,
              maxLines: 2,
            ),
          ],
        ),
        Center(
          child: TextButton(
            onPressed: _openDeleteAccount,
            child: Text(
              l10n.deleteAccount,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openDeleteAccount() async {
    // Trang mới nằm ngoài cây của sheet này nên phải mang theo đúng AuthCubit đang có:
    // màn Tài khoản nghe chính nó để đưa app về màn đăng nhập.
    final authCubit = context.read<AuthCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: const DeleteAccountPage(),
        ),
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();

    final picked = await showAppDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );

    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _onSave() async {
    final authCubit = context.read<AuthCubit>();

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await authCubit.updateProfile(
        UpdateCustomerRequest(
          fullName: _nameController.text.trim(),
          // Gửi cả khi rỗng để cho phép xoá — null nghĩa là "không đổi" theo quy ước
          // chung, còn ở đây người dùng có thể vừa xoá sạch số điện thoại/địa chỉ.
          phoneNumber: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          dateOfBirth: _dateOfBirth,
        ),
      );

      if (!mounted) return;
      AppLog.info('Đã cập nhật hồ sơ');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final message = AppException.from(e).message;
      setState(() {
        _saving = false;
        _error = message;
      });
      AppLog.error('Không lưu được: $message');
    }
  }
}
