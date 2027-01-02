import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'amount_keypad.dart';
import '../../../../core/widgets/money_text.dart';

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
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          children: [
            // Mã tiền đứng ở chỗ icon của các dòng khác: nhìn là biết đang nhập loại tiền nào.
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: isOpen ? 0.2 : 0.1),
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  currency,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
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
                        child: MoneyText(
                          AmountKeypad.format(expression),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: hasAmount ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      // Ô chỉ hiện số, không có con trỏ thì nhìn không khác gì chữ
                      // tĩnh — thêm con trỏ nhấp nháy khi đang mở để rõ đây là ô đang
                      // nhận gõ, giống một TextField có focus.
                      if (isOpen) _BlinkingCursor(height: 20, expression: expression),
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
          padding: const EdgeInsetsDirectional.only(start: 8),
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
          padding: EdgeInsetsDirectional.only(start: 8),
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
                            fontSize: 32,
                            height: 1.15,
                            fontWeight: FontWeight.bold,
                            color: hasAmount ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                        if (isOpen) _BlinkingCursor(height: 30, expression: expression),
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

/// Vạch nhấp nháy cạnh số tiền khi [AmountField] đang mở: bàn phím tính tiền không có con trỏ
/// thật của hệ điều hành như [TextField].
///
/// Nhấp nháy bằng [Timer] chứ không bằng AnimationController lặp vô hạn: cái đó xin vẽ khung
/// hình liên tục, vừa tốn pin vừa làm `tester.pumpAndSettle()` chờ mãi không xong.
class _BlinkingCursor extends StatefulWidget {
  final double height;

  /// Số đang gõ. Vừa bấm phím thì con trỏ hiện rõ lại rồi mới nháy tiếp.
  final String expression;

  const _BlinkingCursor({required this.height, required this.expression});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> {
  Timer? _timer;
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(_BlinkingCursor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expression != widget.expression) _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _visible = true;
    // Người dùng tắt hiệu ứng chuyển động trong máy thì để con trỏ đứng yên.
    if (MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => setState(() => _visible = !_visible),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 3),
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          key: const ValueKey('amount-cursor'),
          width: 2,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}
