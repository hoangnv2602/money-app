import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book.dart';
import '../cubit/book_cubit.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final bookColor = book.color != null
        ? Color(int.tryParse(book.color!.replaceFirst('#', '0xFF')) ?? 0xFF6366F1)
        : AppTheme.primaryColor;

    return BlocProvider(
      create: (_) => sl<BookCubit>(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(book.name),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/home/book-form', extra: book),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Book'),
                        content: Text('Are you sure you want to delete "${book.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<BookCubit>().deleteBook(book.id);
                              context.read<BookCubit>().loadBooks();
                              Navigator.pop(ctx);
                              context.pop();
                            },
                            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: bookColor.withValues(alpha: 0.1),
                          child: Icon(Icons.book, size: 40, color: bookColor),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          book.name,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        if (book.description != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            book.description!,
                            style: TextStyle(color: AppTheme.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Chip(label: Text(book.currency)),
                        if (book.isDefault) ...[
                          const SizedBox(height: 8),
                          const Chip(
                            label: Text('Default Book'),
                            backgroundColor: Color(0xFFDCFCE7),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}