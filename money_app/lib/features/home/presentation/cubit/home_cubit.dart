import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/home_overview.dart';
import '../../domain/repositories/home_repository.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final HomeOverview overview;

  const HomeLoaded(this.overview);

  @override
  List<Object?> get props => [overview];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Nguồn dữ liệu duy nhất của màn hình tổng quan. Các widget con đọc chung một state
/// thay vì mỗi widget tự gọi API — trước đây BalanceCard và RecentTransactions mỗi cái
/// tự tạo cubit riêng nên mở màn hình là bắn trùng request.
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _repository;

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  HomeCubit(this._repository) : super(HomeInitial());

  int get month => _month;
  int get year => _year;

  Future<void> load({int? month, int? year}) async {
    emit(HomeLoading());
    _month = month ?? _month;
    _year = year ?? _year;

    try {
      emit(HomeLoaded(await _repository.getOverview(month: _month, year: _year)));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  /// Kéo để làm mới, hoặc gọi sau khi thêm/sửa/xoá giao dịch.
  Future<void> refresh() => load();
}
