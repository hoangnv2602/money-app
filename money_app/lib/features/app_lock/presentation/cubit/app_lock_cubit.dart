import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/utils/app_log.dart';
import '../../data/app_lock_store.dart';
import '../../data/biometric_auth.dart';

part 'app_lock_state.dart';

/// Khoá app bằng mã PIN, kèm vân tay hoặc khuôn mặt nếu người dùng bật.
class AppLockCubit extends SafeCubit<AppLockState> {
  static const int defaultPinLength = 6;

  /// Rời app ngắn hơn mức này thì không hỏi lại: chép mã trong email rồi quay về là
  /// chuyện thường, lần nào cũng hỏi thì người dùng tắt khoá luôn.
  static const Duration gracePeriod = Duration(seconds: 30);

  static const int _freeAttempts = 5;
  static const Duration _firstWait = Duration(seconds: 30);
  static const Duration _longestWait = Duration(minutes: 15);

  final AppLockStore _store;
  final BiometricAuth _biometricAuth;
  final DateTime Function() _now;

  DateTime? _leftAt;

  /// Số chữ số của mã đang đặt: 4 hoặc 6, đủ số là tự kiểm nên màn khoá phải biết trước.
  int get pinLength => _pinLength;
  int _pinLength = defaultPinLength;

  AppLockCubit(this._store, this._biometricAuth, {DateTime Function() now = DateTime.now})
    : _now = now,
      super(const AppLockState());

  /// Gọi trước khung hình đầu tiên, không thì số dư loé lên rồi mới bị che.
  Future<void> load() async {
    try {
      final pinLength = await _store.pinLength();
      if (pinLength == null) return;
      _pinLength = pinLength;

      emit(
        AppLockState(
          enabled: true,
          biometric: await _store.readBiometric(),
          // Phiên đã hết thì mở app là vào màn đăng nhập, không có gì để che.
          locked: await _store.hasSession(),
          retryAt: (await _store.readFailures()).retryAt,
        ),
      );
    } catch (e, stackTrace) {
      // Vé đăng nhập nằm cùng chỗ, nên không đọc được mã PIN thì cũng không vào được tài khoản.
      AppLog.error('Không đọc được cài đặt khoá app', e, stackTrace);
    }
  }

  Future<void> enable(String pin) async {
    await _store.savePin(pin);
    _pinLength = pin.length;
    await _store.clearFailures();
    emit(AppLockState(enabled: true, biometric: state.biometric));
  }

  /// Cũng được gọi khi đăng xuất hoặc người khác đăng nhập: mã PIN là của người trước.
  Future<void> disable() async {
    await _store.clear();
    _leftAt = null;
    emit(const AppLockState());
  }

  Future<bool> biometricAvailable() => _biometricAuth.isAvailable();

  /// Bật thì phải thử được một lần đã, để không bật một thứ không dùng được.
  Future<void> setBiometric(bool enabled, Future<bool> Function(BiometricAuth) confirm) async {
    if (enabled && !await confirm(_biometricAuth)) return;

    await _store.writeBiometric(enabled);
    emit(AppLockState(enabled: state.enabled, biometric: enabled));
  }

  /// Đúng mã thì mở khoá luôn. Đang bị bắt chờ thì trả false mà không kiểm mã.
  Future<bool> tryPin(String pin) async {
    if (state.retryAt?.isAfter(_now()) ?? false) return false;

    if (await _store.matches(pin)) {
      await _store.clearFailures();
      _unlock();
      return true;
    }

    final count = (await _store.readFailures()).count + 1;
    final retryAt = _waitAfter(count);
    await _store.writeFailures(count, retryAt);
    emit(
      AppLockState(
        enabled: state.enabled,
        biometric: state.biometric,
        locked: state.locked,
        retryAt: retryAt,
      ),
    );
    return false;
  }

  DateTime? _waitAfter(int failures) {
    if (failures < _freeAttempts) return null;

    final wait = _firstWait * (1 << (failures - _freeAttempts).clamp(0, 10));
    return _now().add(wait > _longestWait ? _longestWait : wait);
  }

  Future<void> tryBiometric(Future<bool> Function(BiometricAuth) ask) async {
    if (!state.locked || !state.biometric) return;
    if (await ask(_biometricAuth)) {
      await _store.clearFailures();
      _unlock();
    }
  }

  void _unlock() => emit(AppLockState(enabled: state.enabled, biometric: state.biometric));

  /// App vừa khuất khỏi màn hình.
  void onHidden() => _leftAt ??= _now();

  void onResumed() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null || !state.enabled || state.locked) return;

    final away = _now().difference(leftAt);
    // Âm nghĩa là đồng hồ vừa bị chỉnh lùi, không biết đã đi bao lâu thì cứ khoá.
    if (away >= gracePeriod || away.isNegative) {
      emit(
        AppLockState(
          enabled: true,
          biometric: state.biometric,
          locked: true,
          retryAt: state.retryAt,
        ),
      );
    }
  }
}
