import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/note_editor_page.dart';
import '../../../transaction/presentation/pages/transfer_page.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../cubit/wallet_cubit.dart';
import 'wallet_form_page.dart';

/// Chi tiết một ví, mở khi bấm vào ví trong danh sách. Đọc lại ví từ [WalletCubit]
/// theo id thay vì giữ nguyên bản đã truyền vào — bản mới thêm sau khi sửa (đi qua
/// [WalletFormPage.edit]) tự về đây nhờ mọi [WalletCubit] cùng nghe chung tín hiệu đổi
/// dữ liệu (xem `localChanges` ở injection.dart).
class WalletDetailPage extends StatelessWidget {
  final String walletId;

  const WalletDetailPage({super.key, required this.walletId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>()..loadWallets(),
      child: _WalletDetailContent(walletId: walletId),
    );
  }
}

class _WalletDetailContent extends StatelessWidget {
  final String walletId;

  const _WalletDetailContent({required this.walletId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading || state is WalletInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            final wallets = state is WalletLoaded ? state.wallets : const <Wallet>[];
            final index = wallets.indexWhere((w) => w.id == walletId);

            // Ví vừa bị xoá (từ chính màn này hoặc nơi khác) thì đóng lại thay vì hiện
            // trang trống — id không còn khớp bản ghi nào.
            if (index == -1) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (Navigator.canPop(context)) Navigator.pop(context);
              });
              return const SizedBox.shrink();
            }

            final wallet = wallets[index];

            return Column(
              children: [
                _buildHeader(context, wallet),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _buildInfoCard(context, wallet),
                      const SizedBox(height: 16),
                      _buildToggleCard(context, wallet),
                      const SizedBox(height: 16),
                      _buildTransferAction(context, wallet),
                      const SizedBox(height: 24),
                      _buildDeleteButton(context, wallet),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Wallet wallet) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPill(
            label: 'Đóng',
            onTap: () => Navigator.pop(context),
          ),
          _buildPill(
            label: 'Sửa',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => WalletFormPage.edit(wallet)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Wallet wallet) {
    final hasNote = wallet.note?.isNotEmpty ?? false;

    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: _walletColor(wallet), shape: BoxShape.circle),
              child: Icon(_walletIcon(wallet.walletType), color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                wallet.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      const FormDivider(),
      FormFieldRow(
        icon: Icons.attach_money,
        label: 'Đơn vị tiền tệ',
        value: _currencyDisplayName(wallet.currency),
      ),
      if (wallet.walletType == WalletType.bank.apiValue) ...[
        const FormDivider(),
        FormFieldRow(
          icon: Icons.account_balance_outlined,
          label: 'Ngân hàng liên kết',
          value: (wallet.bankName?.isNotEmpty ?? false) ? wallet.bankName! : 'Chưa liên kết',
        ),
      ],
      const FormDivider(),
      FormFieldRow(
        icon: Icons.notes_outlined,
        label: 'Ghi chú',
        value: hasNote ? wallet.note! : 'Chưa có ghi chú',
        valueColor: hasNote ? null : AppTheme.textSecondary,
        onTap: () => _editNote(context, wallet),
        trailing: hasNote
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _clearNote(context, wallet),
                    child: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                ],
              )
            : null,
      ),
    ]);
  }

  Future<void> _editNote(BuildContext context, Wallet wallet) async {
    final cubit = context.read<WalletCubit>();
    final result = await showNoteEditor(context, initialText: wallet.note ?? '');
    if (result != null) await cubit.updateWallet(wallet.id, UpdateWalletRequest(note: result));
  }

  Future<void> _clearNote(BuildContext context, Wallet wallet) {
    return context.read<WalletCubit>().updateWallet(wallet.id, const UpdateWalletRequest(note: ''));
  }

  Widget _buildToggleCard(BuildContext context, Wallet wallet) {
    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Không tính vào tổng', style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                  SizedBox(height: 2),
                  Text(
                    'Loại trừ ví này khỏi tổng số dư ở trang chủ',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Switch(
              value: wallet.excludeFromTotal,
              activeThumbColor: AppTheme.primaryColor,
              onChanged: (value) => context
                  .read<WalletCubit>()
                  .updateWallet(wallet.id, UpdateWalletRequest(excludeFromTotal: value)),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTransferAction(BuildContext context, Wallet wallet) {
    return FormCard(children: [
      FormFieldRow(
        icon: Icons.swap_horiz,
        iconColor: AppTheme.successColor,
        label: 'Thao tác',
        value: 'Chuyển tiền đến ví khác',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TransferPage(fromWalletId: wallet.id)),
        ),
      ),
    ]);
  }

  Widget _buildDeleteButton(BuildContext context, Wallet wallet) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => _confirmDelete(context, wallet),
        child: const Text('Xoá ví', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Wallet wallet) async {
    final cubit = context.read<WalletCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xoá "${wallet.name}"?'),
        content: const Text(
          'Giao dịch đã ghi trong ví này vẫn được giữ lại, chỉ riêng ví bị xoá khỏi danh sách.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await cubit.deleteWallet(wallet.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Color _walletColor(Wallet wallet) {
    try {
      return Color(int.parse(wallet.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  IconData _walletIcon(int walletType) => switch (walletType) {
        2 => Icons.account_balance,
        3 => Icons.account_balance_wallet,
        4 => Icons.savings_outlined,
        _ => Icons.payments_outlined,
      };

  String _currencyDisplayName(String currency) => switch (currency) {
        'VND' => 'Việt Nam Đồng',
        'USD' => 'US Dollar',
        'EUR' => 'Euro',
        _ => currency,
      };
}
