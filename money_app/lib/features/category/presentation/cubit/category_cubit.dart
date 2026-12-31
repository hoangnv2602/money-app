import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/requests/update_category_request.dart';

part 'category_state.dart';

class CategoryCubit extends SafeCubit<CategoryState> {
  final CategoryRepository _repository;

  CategoryCubit(this._repository) : super(CategoryInitial());

  Future<void> loadCategories({bool forceRefresh = false}) async {
    if (state is! CategoryLoaded) emit(CategoryLoading());
    try {
      emit(CategoryLoaded((await _repository.getCategories(forceRefresh: forceRefresh)).mine));
    } catch (e) {
      // Tải mới hỏng mà trên màn đang có danh sách thì giữ lại, đừng thay bằng màn lỗi.
      if (state is! CategoryLoaded) emit(CategoryError(AppException.from(e).message));
    }
  }

  /// Các thao tác dưới không tự bắt lỗi: người gọi cần biết vì sao hỏng để hỏi tiếp
  /// ("đang được dùng, ẩn đi nhé?"), chuyển thành state lỗi là mất cả danh sách.
  Future<void> setActive(String id, bool isActive) async {
    await _repository.updateCategory(id, UpdateCategoryRequest(isActive: isActive));
    await loadCategories();
  }

  Future<void> mergeCategory(String id, String targetId) async {
    await _repository.mergeCategory(id, targetId);
    await loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    await loadCategories();
  }
}
