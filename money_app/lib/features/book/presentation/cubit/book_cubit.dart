import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

// State
abstract class BookState extends Equatable {
  const BookState();

  @override
  List<Object?> get props => [];
}

class BookInitial extends BookState {}

class BookLoading extends BookState {}

class BookLoaded extends BookState {
  final List<Book> books;

  const BookLoaded({required this.books});

  @override
  List<Object?> get props => [books];
}

class BookError extends BookState {
  final String message;

  const BookError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class BookCubit extends Cubit<BookState> {
  final BookRepository _repository;

  BookCubit(this._repository) : super(BookInitial());

  Future<void> loadBooks() async {
    emit(BookLoading());
    try {
      final books = await _repository.getBooks();
      emit(BookLoaded(books: books));
    } catch (e) {
      emit(BookError(e.toString()));
    }
  }

  Future<void> createBook(Map<String, dynamic> data) async {
    try {
      await _repository.createBook(data);
      await loadBooks();
    } catch (e) {
      emit(BookError(e.toString()));
    }
  }

  Future<void> updateBook(String id, Map<String, dynamic> data) async {
    try {
      await _repository.updateBook(id, data);
      await loadBooks();
    } catch (e) {
      emit(BookError(e.toString()));
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      await _repository.deleteBook(id);
      await loadBooks();
    } catch (e) {
      emit(BookError(e.toString()));
    }
  }
}