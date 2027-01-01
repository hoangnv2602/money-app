import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../settings/week_start_cubit.dart';
import '../theme/app_theme.dart';
import '../locale/app_text.dart';

/// Lịch chọn ngày dùng chung cho cả app.
///
/// Thay cho `showDatePicker` của Material vì hai lý do: nó luôn bắt đầu tuần từ Chủ
/// Nhật, không theo cài đặt "Chọn ngày đầu tuần" của người dùng (mặc định Thứ 2, đúng
/// cách người Việt xem lịch), và giao diện của nó không đi cùng phần còn lại của app.
/// Gom về một chỗ để mọi màn hình chọn ngày trông và cư xử giống nhau.
///
/// [title] chỉ cần khi màn hình gọi tới mở lịch nhiều lần liên tiếp (chọn khoảng: từ
/// ngày, rồi đến ngày) — không có nó thì hai lượt trông y hệt nhau.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String? title,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => AppDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      title: title,
    ),
  );
}

class AppDatePickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? title;

  const AppDatePickerDialog({
    super.key,
    required this.initialDate,
    this.firstDate,
    this.lastDate,
    this.title,
  });

  @override
  State<AppDatePickerDialog> createState() => _AppDatePickerDialogState();
}

class _AppDatePickerDialogState extends State<AppDatePickerDialog> {
  /// Ngày đầu tuần người dùng chọn ở Cài Đặt — mặc định Thứ 2.
  int get _firstWeekday => sl<WeekStartCubit>().state.isoWeekday;

  List<String> get _weekdayLabels {
    final language = Localizations.localeOf(context).languageCode;
    // 1/1/2024 là thứ Hai.
    return [
      for (var i = 0; i < 7; i++)
        switch (DateTime(2024, 1, _firstWeekday + i)) {
          final day when language == 'vi' =>
            day.weekday == DateTime.sunday ? 'CN' : 'Thứ ${day.weekday + 1}',
          final day => DateFormat('E', language).format(day),
        },
    ];
  }

  late DateTime _visibleMonth;
  late DateTime _selected;

  /// Đang chọn tháng/năm thay vì chọn ngày.
  bool _pickingMonth = false;

  @override
  void initState() {
    super.initState();
    _selected = _dateOnly(widget.initialDate);
    _visibleMonth = DateTime(_selected.year, _selected.month);
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  bool _isDisabled(DateTime day) {
    final first = widget.firstDate;
    final last = widget.lastDate;

    if (first != null && day.isBefore(_dateOnly(first))) return true;
    if (last != null && day.isAfter(_dateOnly(last))) return true;

    return false;
  }

  /// 42 ô của lưới: luôn 6 hàng để lịch không nhảy chiều cao khi đổi tháng.
  List<DateTime> _daysInGrid() {
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);

    // weekday: Thứ 2 = 1 ... CN = 7. Lùi về đầu tuần chứa ngày 1, theo đúng ngày đầu
    // tuần người dùng đã chọn.
    final leading = (firstOfMonth.weekday - _firstWeekday + 7) % 7;
    final start = firstOfMonth.subtract(Duration(days: leading));

    return [for (var i = 0; i < 42; i++) start.add(Duration(days: i))];
  }

  void _shiftMonth(int months) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + months);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  widget.title!,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            _buildHeader(),
            const SizedBox(height: 12),
            if (_pickingMonth) _buildMonthGrid() else _buildDayGrid(),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
                child: Material(
                  color: AppTheme.subtleColor,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                      child: Text(
                        appText.cancel,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final label = _pickingMonth
        ? '${_visibleMonth.year}'
        : DateFormat('MMM y', Localizations.localeOf(context).languageCode)
            .format(_visibleMonth);

    return Row(
      children: [
        _buildArrow(Icons.chevron_left, () {
          _pickingMonth ? _shiftMonth(-12) : _shiftMonth(-1);
        }),
        Expanded(
          child: GestureDetector(
            // Chạm vào nhãn để nhảy thẳng tới tháng khác, đỡ phải bấm mũi tên nhiều lần.
            onTap: () => setState(() => _pickingMonth = !_pickingMonth),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _pickingMonth ? Icons.expand_less : Icons.chevron_right,
                  size: 20,
                  color: AppTheme.primaryColor,
                ),
              ],
            ),
          ),
        ),
        _buildArrow(Icons.chevron_right, () {
          _pickingMonth ? _shiftMonth(12) : _shiftMonth(1);
        }),
      ],
    );
  }

  Widget _buildArrow(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.subtleColor,
        ),
        child: Icon(icon, size: 22, color: AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildDayGrid() {
    final days = _daysInGrid();

    return Column(
      children: [
        Row(
          children: [
            for (final label in _weekdayLabels)
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < 6; week++)
          Row(
            children: [
              for (var day = 0; day < 7; day++)
                Expanded(child: _buildDay(days[week * 7 + day])),
            ],
          ),
      ],
    );
  }

  Widget _buildDay(DateTime day) {
    final inMonth = day.month == _visibleMonth.month;
    final isSelected = day == _selected;
    final disabled = _isDisabled(day);

    return GestureDetector(
      onTap: disabled ? null : () => Navigator.pop(context, day),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: isSelected
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                )
              : null,
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: switch ((isSelected, disabled, inMonth)) {
                (true, _, _) => Colors.white,
                // Ngày ngoài phạm vi cho phép và ngày của tháng khác đều làm mờ, nhưng
                // ngày ngoài phạm vi mờ hơn để phân biệt "bấm được" và "không".
                (_, true, _) => AppTheme.textSecondary.withValues(alpha: 0.35),
                (_, _, false) => AppTheme.textSecondary.withValues(alpha: 0.6),
                _ => AppTheme.textPrimary,
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthGrid() {
    return Column(
      children: [
        for (var row = 0; row < 4; row++)
          Row(
            children: [
              for (var col = 0; col < 3; col++) _buildMonth(row * 3 + col + 1),
            ],
          ),
      ],
    );
  }

  Widget _buildMonth(int month) {
    final isCurrent = month == _visibleMonth.month;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _visibleMonth = DateTime(_visibleMonth.year, month);
          _pickingMonth = false;
        }),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 56,
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isCurrent
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withValues(alpha: 0.06),
          ),
          child: Text(
            'thg $month',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isCurrent ? Colors.white : AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
