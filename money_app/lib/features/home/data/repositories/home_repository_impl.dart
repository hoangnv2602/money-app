import '../../../../core/errors/app_exception.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';
import '../datasources/home_remote_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remoteDataSource;
  final HomeLocalDataSource _localDataSource;

  /// Máy đã tải đủ dữ liệu của tài khoản chưa.
  final Future<bool> Function() _hasSynced;

  HomeRepositoryImpl(this._remoteDataSource, this._localDataSource, this._hasSynced);

  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async {
    // Tính tại máy như mọi màn khác: hỏi server trước thì lúc mất mạng phải chờ hết thời gian kết nối mới
    // có số. Chưa tải đủ thì số tại máy còn thiếu. Server cũng chỉ biết tháng theo lịch, nên tháng bắt
    // đầu từ ngày khác luôn tính tại máy.
    if (MonthStart.day != 1 || await _hasSynced()) {
      final local = await _localDataSource.getOverview(month: month, year: year);
      if (local != null) return local;
    }

    try {
      return await _remoteDataSource.getOverview(month: month, year: year);
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;

      final local = await _localDataSource.getOverview(month: month, year: year);
      if (local == null) rethrow;
      return local;
    }
  }
}
