import 'dart:ui';

import '../../l10n/app_localizations.dart';
import '../di/injection.dart';
import 'locale_cubit.dart';

/// Bản dịch theo ngôn ngữ đang chọn, cho chỗ không có `BuildContext` (entity, repository, lỗi mạng). Widget thì
/// vẫn dùng `AppLocalizations.of(context)`.
AppLocalizations get appText => lookupAppLocalizations(
    sl.isRegistered<LocaleCubit>() ? sl<LocaleCubit>().state : const Locale('vi'));
