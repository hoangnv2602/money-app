import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/book.dart';
import '../cubit/book_cubit.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _currencyController = TextEditingController(text: 'VND');
  String _selectedColor = '#6366F1';
  bool _isDefault = false;

  final List<Map<String, dynamic>> _colorOptions = [
    {'name': 'Indigo', 'value': '#6366F1'},
    {'name': 'Purple', 'value': '#8B5CF6'},
    {'name': 'Green', 'value': '#22C55E'},
    {'name': 'Red', 'value': '#EF4444'},
    {'name': 'Orange', 'value': '#F59E0B'},
    {'name': 'Blue', 'value': '#3B82F6'},
  ];

  bool get isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _nameController.text = widget.book!.name;
      _descriptionController.text = widget.book!.description ?? '';
      _currencyController.text = widget.book!.currency;
      _selectedColor = widget.book!.color ?? '#6366F1';
      _isDefault = widget.book!.isDefault;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _saveBook(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final data = {
        'name': _nameController.text,
        'description': _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
        'currency': _currencyController.text,
        'color': _selectedColor,
        'isDefault': _isDefault,
      };

      final cubit = context.read<BookCubit>();

      if (isEditing) {
        cubit.updateBook(widget.book!.id, data);
      } else {
        cubit.createBook(data);
      }

      cubit.loadBooks();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookCubit>(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(isEditing ? 'Edit Book' : 'Create Book'),
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Book Name'),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Please enter a name' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description (optional)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _currencyController,
                    decoration: const InputDecoration(labelText: 'Currency'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Color', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _colorOptions.map((color) {
                      final colorValue = Color(int.tryParse(color['value'].toString().replaceFirst('#', '0xFF')) ?? 0xFF6366F1);
                      final isSelected = _selectedColor == color['value'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = color['value']),
                        child: CircleAvatar(
                          backgroundColor: colorValue,
                          child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Set as Default'),
                    value: _isDefault,
                    onChanged: (value) => setState(() => _isDefault = value),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _saveBook(context),
                    child: Text(isEditing ? 'Update' : 'Create'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}