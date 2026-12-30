import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'amount_keypad.dart';

/// Ô hiện số tiền, dùng chung cho mọi màn hình có nhập tiền — thêm/sửa giao dịch,
/// chuyển tiền, ví, ngân sách, mục tiêu, giao dịch định kỳ.
///
/// Trước đây mỗi màn tự có một [TextField] số với bàn phím hệ thống, dấu phẩy nghìn
/// và cách trình bày hơi khác nhau. Nay tất cả dùng chung một cách nhập: chạm vào ô là
/// mở [AmountKeypad] — bàn phím tính tiền riêng có phép cộng trừ nhân chia, thay cho
/// bàn phím hệ thống vốn không hợp để nhập những con số tiền Việt toàn số lớn.
///
/// Widget này chỉ vẽ phần nội dung (mã tiền tệ + nhãn + số), không tự vẽ khung/viền:
/// chỗ gọi đặt nó vào đúng kiểu khung đang dùng cho các trường khác của màn đó — trong
/// một "card" có dải phân cách, hoặc trong một khung viền riêng.
class AmountField extends StatelessWidget {
  /// Nhãn nhỏ phía trên số tiền, ví dụ "Số tiền", "Số tiền cần đạt".
  final String label;

  /// Biểu thức đang gõ — xem [AmountKeypad.expression].
  final String expression;

  final String currency;

  /// Bàn phím tính tiền của đúng ô này đang mở hay không, dùng để tô viền/màu khi
  /// đang gõ — giống một [TextField] đang có focus.
  final bool isOpen;

  final VoidCallback onTap;

  /// Null thì không có nút xoá nhanh.
  final VoidCallback? onClear;

  /// Null thì không có nút quy đổi tỉ giá — chỉ những màn thật sự cần trợ giúp nhập
  /// liệu (VD: thêm giao dịch) mới truyền vào, các chỗ dùng [AmountField] khác không
  /// bị ảnh hưởng.
  final VoidCallback? onConvertTap;

  final EdgeInsetsGeometry padding;

  /// Số tiền to ở giữa, không khung mã tiền — dành cho màn mà số tiền là nội dung chính.
  final bool prominent;

  const AmountField({
    super.key,
    required this.label,
    required this.expression,
    required this.currency,
    required this.isOpen,
    required this.onTap,
    this.onClear,
    this.onConvertTap,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12),
    this.prominent = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasAmount = expression.isNotEmpty;

    // Bàn phím số mở lên (rồi cao thêm một hàng gợi ý khi bắt đầu gõ) là vùng cuộn thấp đi;
    // máy màn hình nhỏ thì chính ô đang gõ bị đẩy khuất. Chỉ cuộn khi mép dưới bị che.
    if (isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }

    if (prominent) return _buildProminent(context, hasAmount);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Mã tiền tệ đóng khung để tách hẳn khỏi con số — nhìn là biết đang nhập
            // bằng loại tiền nào.
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isOpen ? AppTheme.primaryColor : AppTheme.borderColor,
                ),
              ),
              child: Text(
                currency,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isOpen ? AppTheme.primaryColor : AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          AmountKeypad.format(expression),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: hasAmount ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      // Ô chỉ hiện số, không có con trỏ thì nhìn không khác gì chữ
                      // tĩnh — thêm con trỏ nhấp nháy khi đang mở để rõ đây là ô đang
                      // nhận gõ, giống một TextField có focus.
                      if (isOpen) const _BlinkingCursor(height: 28),
                    ],
                  ),
                ],
              ),
            ),
            // Trợ giúp quy đổi tỉ giá: nhập bằng loại tiền khác rồi điền số đã quy đổi
            // vào đây — chỉ hiện khi chỗ gọi thật sự cần (xem [onConvertTap]).
            if (onConvertTap != null) _buildConvertButton(context),
            // Nút xoá nhanh: gõ nhầm một số dài thì bấm lùi từng ký tự rất mệt.
            if (hasAmount && onClear != null) _buildClearButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildConvertButton(BuildContext context) => GestureDetector(
        onTap: onConvertTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Tooltip(
            message: AppLocalizations.of(context)!.convertCurrencyTooltip,
            child: Icon(Icons.currency_exchange,
                size: 20, color: AppTheme.textSecondary),
          ),
        ),
      );

  Widget _buildClearButton() => GestureDetector(
        onTap: onClear,
        child: Padding(
          padding: EdgeInsets.only(left: 8),
          child: Icon(Icons.cancel, size: 22, color: AppTheme.textSecondary),
        ),
      );

  Widget _buildProminent(BuildContext context, bool hasAmount) {
    // Hai bên rộng bằng nhau để con số nằm đúng giữa dù nút xoá có hiện hay không.
    const sideWidth = 64.0;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: padding,
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 2),
            Row(
              children: [
                const SizedBox(width: sideWidth),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AmountKeypad.format(expression),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: hasAmount ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                        if (isOpen) const _BlinkingCursor(height: 34),
                        const SizedBox(width: 6),
                        Text(
                          currency == 'VND' ? 'đ' : currency,
                          style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: sideWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onConvertTap != null) _buildConvertButton(context),
                      if (hasAmount && onClear != null) _buildClearButton(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Vạch đứng cạnh số tiền khi [AmountField] đang mở — bàn phím tính tiền không có con
/// trỏ thật của hệ điều hành như [TextField], nên tự vẽ một cái tương tự để người dùng
/// biết ô nào đang nhận gõ.
///
/// Cố ý không cho nhấp nháy: một [AnimationController] lặp vô hạn liên tục xin vẽ khung
/// hình mới, khiến `tester.pumpAndSettle()` không bao giờ coi là "đã ổn định" và làm
/// hỏng hàng loạt test có mở ô nhập tiền — đã xảy ra thật khi thử thêm animation vào đây.
class _BlinkingCursor extends StatelessWidget {
  final double height;

  const _BlinkingCursor({required this.height});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 3),
      child: Container(
        width: 2,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
