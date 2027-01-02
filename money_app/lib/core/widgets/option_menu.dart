import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Một lựa chọn trong danh sách con của [MenuOption].
class MenuChoice {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const MenuChoice({required this.label, required this.selected, required this.onTap});
}

/// Một dòng của menu ba chấm: hoặc chạy [onTap], hoặc mở [choices] ngay trong khung menu.
class MenuOption {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final List<MenuChoice> choices;

  /// Việc xoá: dòng hiện màu đỏ.
  final bool danger;

  const MenuOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  }) : choices = const [];

  const MenuOption.choices({
    required this.icon,
    required this.label,
    required this.choices,
  })  : onTap = null,
        danger = false;

  String? get _current => choices.where((c) => c.selected).firstOrNull?.label;
}

/// Nút ba chấm, bấm vào thì menu nổi bung ra tại chính chỗ của nút.
///
/// Chỉ có một dòng mà dòng đó là danh sách lựa chọn thì mở thẳng danh sách, khỏi bấm
/// hai lần.
class OptionMenuButton extends StatelessWidget {
  /// Dựng lúc bấm chứ không phải lúc vẽ nút: dấu tích phải theo đúng lựa chọn hiện tại.
  final List<MenuOption> Function() options;

  /// Nền tròn sau icon, cho thanh đầu không phải AppBar.
  final bool filled;

  const OptionMenuButton({super.key, required this.options, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.more_vert, size: filled ? 20 : 24, color: filled ? AppTheme.textSecondary : AppTheme.textPrimary),
      tooltip: AppLocalizations.of(context)!.optionsTooltip,
      style: filled ? IconButton.styleFrom(backgroundColor: AppTheme.cardColor) : null,
      constraints: filled ? const BoxConstraints.tightFor(width: 40, height: 40) : null,
      onPressed: () => _open(context),
    );
  }

  Future<void> _open(BuildContext context) {
    final button = context.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(context, rootNavigator: true).overlay!.context.findRenderObject()!;
    final anchor = button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    final items = options();

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.15),
      transitionDuration: const Duration(milliseconds: 180),
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (_, animation, _) =>
          _MenuOverlay(anchor: anchor, options: items, animation: animation),
    );
  }
}

/// Menu của một dòng trong danh sách, mở khi nhấn giữ: [preview] cho biết đang đụng vào dòng nào,
/// các việc làm được nằm ngay bên dưới.
Future<void> showPreviewMenu(
  BuildContext context, {
  required Widget preview,
  required List<MenuOption> options,
}) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 180),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      ),
      pageBuilder: (_, _, _) => SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  preview,
                  if (options.isNotEmpty) Flexible(child: _MenuPanel(options: options)),
                ],
              ),
            ),
          ),
        ),
      ),
    );

class _MenuOverlay extends StatelessWidget {
  final Rect anchor;
  final List<MenuOption> options;
  final Animation<double> animation;

  const _MenuOverlay({required this.anchor, required this.options, required this.animation});

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);

    // Đo theo khung thật chứ không theo MediaQuery: [anchor] cũng tính trong khung này.
    return LayoutBuilder(
      builder: (context, box) {
        final top = math.max(anchor.top, safe.top + 4);
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final end = math.max(isRtl ? anchor.left : box.maxWidth - anchor.right, 8.0);

        return Stack(
          children: [
            PositionedDirectional(
              top: top,
              end: end,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.min(290, box.maxWidth - end - 8),
                  // Màn hình thấp thì cuộn trong menu thay vì tràn ra ngoài.
                  maxHeight: math.max(120, box.maxHeight - top - safe.bottom - 8),
                ),
                child: ScaleTransition(
                  alignment: isRtl ? Alignment.topLeft : Alignment.topRight,
                  scale: Tween(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                  ),
                  child: _MenuPanel(options: options),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MenuPanel extends StatefulWidget {
  final List<MenuOption> options;

  const _MenuPanel({required this.options});

  @override
  State<_MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<_MenuPanel> {
  static const _radius = BorderRadius.all(Radius.circular(24));

  /// Dòng đang mở danh sách con; null là đang ở menu chính.
  late MenuOption? _expanded = _onlyChoices ? widget.options.single : null;

  bool get _onlyChoices =>
      widget.options.length == 1 && widget.options.single.choices.isNotEmpty;

  void _run(VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final expanded = _expanded;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Material(
            color: AppTheme.cardColor.withValues(alpha: 0.88),
            shape: RoundedRectangleBorder(
              borderRadius: _radius,
              side: BorderSide(color: AppTheme.borderColor.withValues(alpha: 0.6)),
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.topEnd,
              child: SingleChildScrollView(
                key: ValueKey(expanded?.label),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: expanded == null
                      ? [for (final option in widget.options) _buildOption(option)]
                      : [
                          _buildHeader(expanded),
                          for (final choice in expanded.choices) _buildChoice(choice),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOption(MenuOption option) {
    final current = option._current;

    return _buildRow(
      leading: Icon(
        option.icon,
        size: 22,
        color: option.danger ? AppTheme.errorColor : AppTheme.textPrimary,
      ),
      label: option.label,
      color: option.danger ? AppTheme.errorColor : null,
      note: current,
      trailing: option.choices.isEmpty
          ? null
          : Icon(Icons.chevron_right, size: 20, color: AppTheme.textSecondary),
      onTap: option.choices.isEmpty
          ? () => _run(option.onTap!)
          : () => setState(() => _expanded = option),
    );
  }

  Widget _buildHeader(MenuOption option) {
    final title = Text(
      option.label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.textSecondary,
      ),
    );

    if (_onlyChoices) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
        child: Align(alignment: AlignmentDirectional.centerStart, child: title),
      );
    }

    return Semantics(
      button: true,
      hint: MaterialLocalizations.of(context).backButtonTooltip,
      child: InkWell(
        onTap: () => setState(() => _expanded = null),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 20, 10),
          child: Row(
            children: [
              Icon(Icons.chevron_left, size: 22, color: AppTheme.textSecondary),
              const SizedBox(width: 8),
              Expanded(child: title),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoice(MenuChoice choice) => _buildRow(
        leading: choice.selected
            ? Icon(Icons.check, size: 20, color: AppTheme.primaryColor)
            : null,
        label: choice.label,
        color: choice.selected ? AppTheme.primaryColor : null,
        selected: choice.selected,
        onTap: () => _run(choice.onTap),
      );

  Widget _buildRow({
    required Widget? leading,
    required String label,
    required VoidCallback onTap,
    String? note,
    Widget? trailing,
    Color? color,
    bool selected = false,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              SizedBox(width: 24, child: leading),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 16, color: color ?? AppTheme.textPrimary),
                    ),
                    if (note != null)
                      Text(
                        note,
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
