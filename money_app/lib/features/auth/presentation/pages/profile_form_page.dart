import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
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
          l10n.accountInfo,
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
              FormLabeledTextField(
                icon: Icons.badge_outlined,
                label: l10n.fullName,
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
          const SizedBox(height: 16),
          FormCard(
            children: [
              FormTextField(
                icon: Icons.phone_outlined,
                controller: _phoneController,
                hintText: l10n.phoneNumberHint,
                keyboardType: TextInputType.phone,
              ),
              const FormDivider(),
              FormFieldRow(
                icon: Icons.cake_outlined,
                label: l10n.dateOfBirthLabel,
                value: _dateOfBirth == null
                    ? l10n.notSetYet
                    : AppDateFormat.date(_dateOfBirth!),
                valueColor: _dateOfBirth == null
                    ? AppTheme.textSecondary
                    : null,
                onTap: _pickDateOfBirth,
                trailing: _dateOfBirth == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _dateOfBirth = null),
                      ),
              ),
              const FormDivider(),
              FormTextField(
                icon: Icons.location_on_outlined,
                controller: _addressController,
                hintText: l10n.addressHint,
                maxLines: 2,
              ),
            ],
          ),
          const SizedBox(height: 24),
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
                    l10n.saveChanges,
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

    setState(() => _saving = true);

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
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }
}
