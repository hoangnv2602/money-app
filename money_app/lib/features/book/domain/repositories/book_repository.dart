import '../entities/book.dart';

abstract class BookRepository {
  Future<List<Book>> getBooks();
  Future<Book> getBook(String id);
  Future<Book> createBook(Map<String, dynamic> data);
  Future<Book> updateBook(String id, Map<String, dynamic> data);
  Future<void> deleteBook(String id);
}
