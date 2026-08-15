import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/book_cubit.dart';

class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookCubit>()..loadBooks(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Money Books'),
        ),
        body: BlocBuilder<BookCubit, BookState>(
          builder: (context, state) {
            if (state is BookLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is BookError) {
              return Center(child: Text(state.message));
            }

            if (state is BookLoaded) {
              if (state.books.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined,
                          size: 80, color: AppTheme.textSecondary),
                      const SizedBox(height: 16),
                      Text('No books yet',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.push('/home/book-form'),
                        child: const Text('Create Book'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.books.length,
                itemBuilder: (context, index) {
                  final book = state.books[index];
                  final bookColor = book.color != null
                      ? Color(int.tryParse(book.color!.replaceFirst('#', '0xFF')) ?? 0xFF6366F1)
                      : AppTheme.primaryColor;

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: bookColor.withValues(alpha: 0.1),
                        child: Icon(Icons.book, color: bookColor),
                      ),
                      title: Text(book.name),
                      subtitle: Text(book.description ?? book.currency),
                      trailing: book.isDefault
                          ? const Chip(label: Text('Default', style: TextStyle(fontSize: 12)))
                          : null,
                      onTap: () => context.push('/home/book-detail', extra: book),
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/home/book-form'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}