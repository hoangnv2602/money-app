import '../../../../core/network/api_service.dart';
import '../../domain/entities/book.dart';

/// Abstract interface for book remote data source
abstract class BookRemoteDataSource {
  Future<List<Book>> getBooks();
  Future<Book> getBook(String id);
  Future<Book> createBook(Map<String, dynamic> data);
  Future<Book> updateBook(String id, Map<String, dynamic> data);
  Future<void> deleteBook(String id);
}

/// Implementation using ApiService
class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  final ApiService _apiService;

  BookRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Book>> getBooks() async {
    final response = await _apiService.get('/books');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Book.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Book> getBook(String id) async {
    final response = await _apiService.get('/books/$id');
    return Book.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Book> createBook(Map<String, dynamic> data) async {
    final response = await _apiService.post('/books', data: data);
    return Book.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Book> updateBook(String id, Map<String, dynamic> data) async {
    final response = await _apiService.put('/books/$id', data: data);
    return Book.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBook(String id) async {
    await _apiService.delete('/books/$id');
  }
}