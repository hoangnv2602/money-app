import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_remote_datasource.dart';

/// Book repository implementation
class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource _remoteDataSource;

  BookRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Book>> getBooks() async {
    return _remoteDataSource.getBooks();
  }

  @override
  Future<Book> getBook(String id) async {
    return _remoteDataSource.getBook(id);
  }

  @override
  Future<Book> createBook(Map<String, dynamic> data) async {
    return _remoteDataSource.createBook(data);
  }

  @override
  Future<Book> updateBook(String id, Map<String, dynamic> data) async {
    return _remoteDataSource.updateBook(id, data);
  }

  @override
  Future<void> deleteBook(String id) async {
    await _remoteDataSource.deleteBook(id);
  }
}