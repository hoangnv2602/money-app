import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../utils/app_date_format.dart';
import 'note_editor_page.dart';

/// Khung thẻ trắng bo góc dùng chung cho các form (ví, ngân sách, mục tiêu, định kỳ,
/// chuyển tiền) — cùng kiểu với mọi thẻ khác trong app.
///
/// Trước đây mỗi form tự vẽ [Container] riêng: có nơi bo góc 12 không viền, có nơi bo
/// góc 12 kèm viền — trông rời rạc và mỗi form một vẻ. Đặt các trường trong cùng một
/// [FormCard] rồi ngăn bằng [Divider] thay vì tách thành nhiều ô viền riêng.
class FormCard extends StatelessWidget {
  final List<Widget> children;

  const FormCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    // Material chứ không phải Container: nền vẽ bằng Container che mất hiệu ứng chạm của các dòng.
    return Material(
      color: AppTheme.cardColor,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// Dải phân cách giữa các dòng trong [FormCard], bắt đầu thẳng hàng với chữ, sau icon.
class FormDivider extends StatelessWidget {
  final double indent;

  const FormDivider({super.key, this.indent = 68});

  @override
  Widget build(BuildContext context) => Divider(height: 1, indent: indent, color: AppTheme.subtleColor);
}

/// Icon đặt trong khung vuông bo góc, nền là màu chính pha loãng — kiểu icon dùng cho
/// mọi hàng chọn (ví, danh mục, ngày...) ở màn Thêm giao dịch. Icon trần không có khung
/// trông phẳng và lạc lõng giữa các hàng có khung, nên mọi icon dẫn đầu một hàng chọn
/// trong form đều nên bọc bằng widget này thay vì đặt [Icon] thẳng.
class LeadingIconChip extends StatelessWidget {
  final IconData icon;
  /// Null = màu chủ đạo.
  final Color? color;
  final double size;

  /// Nền tròn, khi đứng chung danh sách với hình danh mục.
  final bool isRound;

  const LeadingIconChip({
    super.key,
    required this.icon,
    this.color,
    this.size = 40,
    this.isRound = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppTheme.primaryColor;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * (isRound ? 0.5 : 0.25)),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

TextStyle get _labelStyle => TextStyle(fontSize: 12, color: AppTheme.textSecondary);

TextStyle get _valueStyle =>
    TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary);

/// Một hàng chọn giá trị trong [FormCard]: icon dẫn đầu, nhãn nhỏ phía trên giá trị,
/// chạm để mở picker.
class FormFieldRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;

  /// Thay cho [icon], ví dụ hình của danh mục đang chọn.
  final Widget? leading;
  final String label;
  final String value;
  final Color? valueColor;

  /// Chưa chọn gì: [value] là lời nhắc nên hiện màu nhạt.
  final bool isEmpty;

  /// Null = hiện trọn, dùng khi chỉ xem.
  final int? maxLines;
  final VoidCallback? onTap;

  /// Có thì hiện nút xoá giá trị, trừ khi [isEmpty].
  final VoidCallback? onClear;

  /// Thay cho mũi tên mặc định ở cuối hàng, ví dụ số dư của ví.
  final Widget? trailing;

  const FormFieldRow({
    super.key,
    this.icon,
    this.iconColor,
    this.leading,
    required this.label,
    required this.value,
    this.valueColor,
    this.isEmpty = false,
    this.maxLines = 1,
    this.onTap,
    this.onClear,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final leading = this.leading ?? (icon == null ? null : LeadingIconChip(icon: icon!, color: iconColor));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _labelStyle),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: maxLines,
                    overflow: maxLines == null ? null : TextOverflow.ellipsis,
                    style: _valueStyle.copyWith(
                      color: valueColor ?? (isEmpty ? AppTheme.textSecondary : null),
                      fontWeight: isEmpty ? FontWeight.normal : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (onClear != null && !isEmpty)
              IconButton(
                icon: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: onClear,
              ),
            trailing ??
                (onTap != null
                    ? Icon(Icons.chevron_right, color: AppTheme.textSecondary)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

/// Dòng ghi chú: chạm để mở màn nhập riêng, vì gõ tại chỗ thì bàn phím hệ thống tranh chỗ với bàn
/// phím số.
class FormNoteRow extends StatelessWidget {
  final TextEditingController controller;

  /// Gọi sau khi [controller] đã đổi, để form vẽ lại.
  final VoidCallback onChanged;

  const FormNoteRow({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = controller.text.trim();

    return FormFieldRow(
      icon: Icons.edit_note_outlined,
      label: l10n.note,
      value: note.isEmpty ? l10n.noNoteYet : note,
      isEmpty: note.isEmpty,
      onClear: () {
        controller.clear();
        onChanged();
      },
      onTap: () async {
        final saved = await showNoteEditor(context, initialText: controller.text);
        if (saved == null || !context.mounted) return;
        controller.text = saved;
        onChanged();
      },
    );
  }
}

/// Dòng bật/tắt trong [FormCard].
class FormSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? help;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const FormSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    this.help,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        horizontalTitleGap: 12,
        secondary: LeadingIconChip(icon: icon),
        title: Text(title, style: _valueStyle),
        subtitle: help == null ? null : Text(help!, style: _labelStyle),
      );
}

/// Dòng mở sang màn khác, cho thẻ không phải form nhưng đứng cạnh các dòng cùng kiểu.
class FormLinkRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? help;
  final VoidCallback onTap;

  const FormLinkRow({
    super.key,
    required this.icon,
    required this.title,
    this.help,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        horizontalTitleGap: 12,
        leading: LeadingIconChip(icon: icon),
        title: Text(title, style: _valueStyle),
        subtitle: help == null ? null : Text(help!, style: _labelStyle),
        trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      );
}

/// Dòng chọn ngày có hai nút lùi/tiến một ngày: lệch một ngày là trường hợp thường gặp nhất, mở
/// lịch chỉ để chọn ngày ở xa.
class FormDateRow extends StatelessWidget {
  final String? label;
  final DateTime date;
  final VoidCallback onTap;
  final ValueChanged<DateTime> onChanged;

  const FormDateRow({
    super.key,
    this.label,
    required this.date,
    required this.onTap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = DateUtils.isSameDay(date, DateTime.now())
        ? '${l10n.todayShort}, ${AppDateFormat.dayMonth(date)}'
        : AppDateFormat.weekdayDate(date, Localizations.localeOf(context).languageCode);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const LeadingIconChip(icon: Icons.calendar_today_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  Text(label!, style: _labelStyle),
                  const SizedBox(height: 4),
                ],
                Row(
                  children: [
                    _buildStep(Icons.chevron_left, -1),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Material(
                        color: AppTheme.primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onTap,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                            child: Text(
                              text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStep(Icons.chevron_right, 1),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(IconData icon, int days) => Material(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Cộng vào ngày chứ không cộng 24 giờ: nước có đổi giờ thì hai cách ra hai ngày khác nhau.
          onTap: () => onChanged(
            DateTime(date.year, date.month, date.day + days, date.hour, date.minute, date.second),
          ),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 20, color: AppTheme.primaryColor),
          ),
        ),
      );
}

/// Một dòng gõ chữ trong [FormCard], nhãn nhỏ phía trên như [FormFieldRow].
class FormTextField extends StatefulWidget {
  final IconData? icon;
  final Color? iconColor;

  /// Thay cho [icon].
  final Widget? leading;
  /// Null = chỉ có gợi ý trong ô, cho dòng tên đứng cạnh hình lớn.
  final String? label;
  final TextEditingController controller;
  final String? hintText;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;

  /// Che chữ và có nút con mắt để xem.
  final bool isPassword;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  const FormTextField({
    super.key,
    this.icon,
    this.iconColor,
    this.leading,
    this.label,
    required this.controller,
    this.hintText,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.isPassword = false,
    this.onChanged,
    this.onSubmitted,
    this.validator,
  });

  @override
  State<FormTextField> createState() => _FormTextFieldState();
}

class _FormTextFieldState extends State<FormTextField> {
  final _focus = FocusNode();
  late bool _obscured = widget.isPassword;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leading = widget.leading ??
        (widget.icon == null ? null : LeadingIconChip(icon: widget.icon!, color: widget.iconColor));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.label case final label?) ...[
                    Text(label, style: _labelStyle),
                    const SizedBox(height: 2),
                  ],
                  TextFormField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    minLines: 1,
                    maxLines: widget.maxLines,
                    maxLength: widget.maxLength,
                    obscureText: _obscured,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    onChanged: widget.onChanged,
                    onFieldSubmitted: widget.onSubmitted,
                    validator: widget.validator,
                    style: widget.label == null ? _valueStyle.copyWith(fontSize: 20) : _valueStyle,
                    decoration: InputDecoration(
                      hintText: widget.hintText ?? (widget.isPassword ? '••••••••' : null),
                      hintStyle: _valueStyle.copyWith(
                        fontSize: widget.label == null ? 20 : null,
                        fontWeight: FontWeight.normal,
                        color: AppTheme.textSecondary,
                      ),
                      counterText: '',
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      // Theme đặt viền riêng cho từng trạng thái nên phải tắt từng cái.
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isPassword)
              IconButton(
                icon: Icon(
                  _obscured ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _obscured = !_obscured),
              ),
          ],
        ),
      ),
    );
  }
}

/// Câu giải thích nằm trong [FormCard], ngay dưới dòng mà nó nói tới.
class FormHelpText extends StatelessWidget {
  final String text;

  const FormHelpText(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(68, 0, 16, 12),
        child: Text(text, style: _labelStyle.copyWith(height: 1.3)),
      );
}

/// Ô nền nhạt đứng riêng giữa các thẻ: câu tóm tắt, xem trước kết quả, cách tính.
class FormNote extends StatelessWidget {
  final String? title;
  final String? text;
  final Widget? child;

  const FormNote({super.key, this.title, this.text, this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (title != null)
              Text(
                title!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            if (text != null)
              Text(
                text!,
                style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
              ),
            ?child,
          ],
        ),
      );
}

/// Thanh chọn một trong vài loại ở đầu form.
class FormSegments<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Null = màu thẻ. Đặt khi nó nằm sẵn trong một thẻ.
  final Color? background;

  const FormSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.background,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: background ?? AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [for (final (value, label) in options) Expanded(child: _buildSegment(value, label))],
          ),
        ),
      );

  Widget _buildSegment(T value, String label) {
    final isSelected = value == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppTheme.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(value),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
