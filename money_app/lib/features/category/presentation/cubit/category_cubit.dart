import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

part 'category_state.dart';

class CategoryCubit extends SafeCubit<CategoryState> {
  final CategoryRepository _repository;

  CategoryCubit(this._repository) : super(CategoryInitial());

  Future<void> loadCategories() async {
    emit(CategoryLoading());
    try {
      final categories = await _repository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(AppException.from(e).message));
    }
  }

  Future<void> createCategory(Category category) async {
    try {
      await _repository.createCategory(category);
      await loadCategories();
    } catch (e) {
      emit(CategoryError(AppException.from(e).message));
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _repository.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      emit(CategoryError(AppException.from(e).message));
    }
  }
}
