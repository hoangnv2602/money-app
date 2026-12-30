import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/device_list.dart';
import '../../domain/repositories/device_repository.dart';

part 'device_state.dart';

class DeviceCubit extends SafeCubit<DeviceState> {
  final DeviceRepository _repository;

  DeviceCubit(this._repository) : super(DeviceInitial());

  Future<void> loadDevices() async {
    emit(DeviceLoading());
    try {
      emit(DeviceLoaded(await _repository.getDevices()));
    } catch (e) {
      emit(DeviceError(AppException.from(e).message));
    }
  }

  /// Đăng xuất một thiết bị rồi nạp lại danh sách.
  ///
  /// Ném lại lỗi cho màn hình xử lý: hộp thoại xác nhận cần biết để không đóng đi khi
  /// thao tác thất bại.
  Future<void> revokeDevice(String id) async {
    await _repository.revokeDevice(id);
    await loadDevices();
  }
}
