import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/locale/locale_cubit.dart';
import '../../../../core/settings/date_format_cubit.dart';
import '../../../../core/settings/money_format_cubit.dart';
import '../../../../core/settings/overview_display_mode_cubit.dart';
import '../../../../core/settings/theme_mode_cubit.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/domain/entities/assistant_status.dart';
import '../../../assistant/presentation/ai_access.dart';
import '../../../assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import 'money_display_style_page.dart';

/// Số mẫu chỉ dùng để hiện trước mặt người dùng cách mỗi kiểu định dạng trông ra sao
/// trong bảng chọn — không liên quan tới dữ liệu thật.
const _sampleAmount = 1234567.0;
final _sampleDate = DateTime(2026, 12, 31);

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel(l10n.displaySection),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  BlocBuilder<ThemeModeCubit, ThemeMode>(
                    bloc: sl<ThemeModeCubit>(),
                    builder: (context, mode) => _buildMenuItem(
                      icon: Icons.dark_mode_outlined,
                      iconColor: Colors.deepPurple,
                      label: l10n.theme,
                      trailing: _themeLabel(l10n, mode),
                      onTap: () => _pickTheme(context, mode),
                    ),
                  ),
                  _buildDivider(),
                  BlocBuilder<LocaleCubit, Locale>(
                    bloc: sl<LocaleCubit>(),
                    builder: (context, locale) {
                      final l10n = AppLocalizations.of(context)!;

                      return _buildMenuItem(
                        icon: Icons.language,
                        iconColor: Colors.teal,
                        label: l10n.language,
                        trailing: _languageLabel(l10n, locale),
                        onTap: () => _pickLanguage(context, locale),
                      );
                    },
                  ),
                  _buildDivider(),
                  BlocBuilder<WeekStartCubit, WeekStartDay>(
                    bloc: sl<WeekStartCubit>(),
                    builder: (context, day) {
                      return _buildMenuItem(
                        icon: Icons.calendar_view_week_outlined,
                        iconColor: Colors.orange,
                        label: l10n.firstDayOfWeekLabel,
                        trailing: day == WeekStartDay.monday
                            ? l10n.weekdayMonday
                            : l10n.weekdaySunday,
                        onTap: () => _pickWeekStart(context, day),
                      );
                    },
                  ),
                  _buildDivider(),
                  BlocBuilder<MonthStartCubit, int>(
                    bloc: sl<MonthStartCubit>(),
                    builder: (context, day) {
                      return _buildMenuItem(
                        icon: Icons.event_outlined,
                        iconColor: Colors.pink,
                        label: l10n.firstDayOfMonthLabel,
                        trailing: l10n.dayNumber(day),
                        onTap: () => _pickMonthStart(context, day),
                      );
                    },
                  ),
                  _buildDivider(),
                  BlocBuilder<MoneyFormatCubit, MoneyDisplayOptions>(
                    bloc: sl<MoneyFormatCubit>(),
                    builder: (context, options) {
                      return _buildMenuItem(
                        icon: Icons.payments_outlined,
                        iconColor: Colors.green,
                        label: l10n.moneyDisplayStyleLabel,
                        trailing: AppMoneyFormat.decimal(_sampleAmount),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MoneyDisplayStylePage(),
                          ),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  BlocBuilder<DateFormatCubit, AppDatePattern>(
                    bloc: sl<DateFormatCubit>(),
                    builder: (context, pattern) {
                      return _buildMenuItem(
                        icon: Icons.calendar_today_outlined,
                        iconColor: Colors.indigo,
                        label: l10n.dateFormatLabel,
                        trailing: _dateSample(pattern),
                        onTap: () => _pickDateFormat(context, pattern),
                      );
                    },
                  ),
                  _buildDivider(),
                  BlocBuilder<OverviewDisplayModeCubit, OverviewDisplayMode>(
                    bloc: sl<OverviewDisplayModeCubit>(),
                    builder: (context, mode) {
                      return _buildMenuItem(
                        icon: Icons.dashboard_outlined,
                        iconColor: Colors.blueGrey,
                        label: l10n.overviewDisplayModeLabel,
                        trailing: _overviewModeLabel(l10n, mode),
                        onTap: () => _pickOverviewDisplayMode(context, mode),
                      );
                    },
                  ),
                  BlocBuilder<AssistantStatusCubit, AssistantStatus>(
                    bloc: sl<AssistantStatusCubit>(),
                    builder: (context, status) => status.isAvailable
                        ? Column(
                            children: [
                              _buildDivider(),
                              _buildMenuItem(
                                icon: Icons.auto_awesome_outlined,
                                iconColor: Colors.purple,
                                label: l10n.aiConsentSetting,
                                trailing: status.hasConsented
                                    ? l10n.aiConsentOn
                                    : l10n.aiConsentOff,
                                onTap: () => status.hasConsented
                                    ? _revokeAiConsent(context)
                                    : askAiConsent(context),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _revokeAiConsent(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.aiConsentRevoke),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.turnOff),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await sl<AssistantStatusCubit>().setConsent(false);
    } catch (e) {
      if (context.mounted) await showMessage(context, AppException.from(e).message);
    }
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppTheme.onSurface(iconColor), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 64, color: AppTheme.subtleColor);
  }

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
        ThemeMode.light => l10n.themeLight,
        ThemeMode.dark => l10n.themeDark,
        ThemeMode.system => l10n.themeSystem,
      };

  Future<void> _pickTheme(BuildContext context, ThemeMode current) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(l10n.theme),
            for (final mode in const [ThemeMode.light, ThemeMode.dark, ThemeMode.system])
              _optionTile(
                label: _themeLabel(l10n, mode),
                selected: mode == current,
                onTap: () {
                  sl<ThemeModeCubit>().setMode(mode);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, Locale locale) =>
      switch (locale.languageCode) {
        'en' => l10n.languageEnglish,
        _ => l10n.languageVietnamese,
      };

  Future<void> _pickLanguage(BuildContext context, Locale current) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(l10n.chooseLanguage),
            _optionTile(
              label: l10n.languageVietnamese,
              selected: current.languageCode == 'vi',
              onTap: () {
                sl<LocaleCubit>().setLocale(const Locale('vi'));
                Navigator.pop(ctx);
              },
            ),
            _optionTile(
              label: l10n.languageEnglish,
              selected: current.languageCode == 'en',
              onTap: () {
                sl<LocaleCubit>().setLocale(const Locale('en'));
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickWeekStart(BuildContext context, WeekStartDay current) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(l10n.firstDayOfWeekLabel),
            _optionTile(
              label: l10n.weekdayMonday,
              selected: current == WeekStartDay.monday,
              onTap: () {
                sl<WeekStartCubit>().setWeekStart(WeekStartDay.monday);
                Navigator.pop(ctx);
              },
            ),
            _optionTile(
              label: l10n.weekdaySunday,
              selected: current == WeekStartDay.sunday,
              onTap: () {
                sl<WeekStartCubit>().setWeekStart(WeekStartDay.sunday);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMonthStart(BuildContext context, int current) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sheetTitle(l10n.firstDayOfMonthLabel),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.firstDayOfMonthHelp,
                  style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
                ),
              ),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (var day = 1; day <= MonthStart.max; day++)
                    _dayCell(day, selected: day == current, onTap: () {
                      sl<MonthStartCubit>().setDay(day);
                      Navigator.pop(ctx);
                    }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayCell(int day, {required bool selected, required VoidCallback onTap}) => Material(
        color: selected ? AppTheme.primaryColor : AppTheme.subtleColor,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      );

  String _dateSample(AppDatePattern pattern) =>
      DateFormat(pattern.pattern).format(_sampleDate);

  Future<void> _pickDateFormat(
    BuildContext context,
    AppDatePattern current,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(l10n.dateFormatLabel),
            for (final pattern in AppDatePattern.values)
              _optionTile(
                label: _dateSample(pattern),
                selected: pattern == current,
                onTap: () {
                  sl<DateFormatCubit>().setPattern(pattern);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _overviewModeLabel(AppLocalizations l10n, OverviewDisplayMode mode) =>
      switch (mode) {
        OverviewDisplayMode.balance => l10n.overviewModeBalance,
        OverviewDisplayMode.moneyInOut => l10n.overviewModeMoneyInOut,
      };

  Future<void> _pickOverviewDisplayMode(
    BuildContext context,
    OverviewDisplayMode current,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(l10n.chooseOverviewDisplayMode),
            for (final mode in OverviewDisplayMode.values)
              _optionTile(
                label: _overviewModeLabel(l10n, mode),
                selected: mode == current,
                onTap: () {
                  sl<OverviewDisplayModeCubit>().setMode(mode);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _sheetTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );

  Widget _optionTile({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check, color: AppTheme.primaryColor)
          : null,
      onTap: onTap,
    );
  }

}
