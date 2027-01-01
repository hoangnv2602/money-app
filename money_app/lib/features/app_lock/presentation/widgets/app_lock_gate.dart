import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_logo.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/app_lock_cubit.dart';
import '../pages/lock_screen.dart';

/// Che toàn bộ app khi đang khoá, kể cả hộp thoại và bảng trượt đang mở.
///
/// Đặt phía trên Navigator thay vì mở màn khoá như một route: route thì thông báo đẩy hay
/// nút quay lại chen được lên trên, còn thứ người dùng đang nhập dở bên dưới vẫn giữ nguyên.
class AppLockGate extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onForgotPin;

  const AppLockGate({super.key, required this.child, required this.onForgotPin});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _cubit = sl<AppLockCubit>();

  /// App không còn ở trước mặt: che đi để ảnh thu nhỏ ở màn chuyển ứng dụng không lộ số dư.
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      _cubit.onResumed();
    } else if (lifecycle != AppLifecycleState.inactive) {
      _cubit.onHidden();
    }

    // Trên web và máy tính, bấm sang cửa sổ khác cũng là inactive — che thì chỉ gây khó chịu.
    final onPhone =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    setState(() => _covered = onPhone && lifecycle != AppLifecycleState.resumed);
  }

  /// Nút quay lại của Android: không chặn thì nó đóng màn đang nằm dưới lớp che.
  @override
  Future<bool> didPopRoute() async {
    if (!_cubit.state.locked) return false;
    await SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppLockCubit, AppLockState>(
      bloc: _cubit,
      listenWhen: (before, after) => !before.locked && after.locked,
      listener: (_, _) => FocusManager.instance.primaryFocus?.unfocus(),
      builder: (context, state) => Stack(
        children: [
          ExcludeFocus(
            excluding: state.locked,
            child: ExcludeSemantics(excluding: state.locked, child: widget.child),
          ),
          if (state.locked)
            Positioned.fill(child: LockScreen(onForgotPin: widget.onForgotPin))
          else if (_covered && state.enabled)
            Positioned.fill(
              child: ColoredBox(
                color: AppTheme.backgroundColor,
                child: const Center(child: AppLogo()),
              ),
            ),
        ],
      ),
    );
  }
}
