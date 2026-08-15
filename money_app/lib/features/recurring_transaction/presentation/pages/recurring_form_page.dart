import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../cubit/recurring_cubit.dart';

class RecurringFormPage extends StatefulWidget {
  final RecurringTransaction? recurringTransaction;

  const RecurringFormPage({super.key, this.recurringTransaction});

  @override
  State<RecurringFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  DateTime _nextOccurrence = DateTime.now();

  bool get isEditing => widget.recurringTransaction != null;

  @override
  void initState() {
    super.initState();
    if (widget.recurringTransaction != null) {
      _descriptionController.text = widget.recurringTransaction!.description;
      _amountController.text = widget.recurringTransaction!.amount.toString();
      _frequency = widget.recurringTransaction!.frequency;
      _nextOccurrence = widget.recurringTransaction!.nextOccurrence;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextOccurrence,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _nextOccurrence = picked;
      });
    }
  }

  void _saveRecurringTransaction(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final data = {
        'description': _descriptionController.text,
        'amount': double.parse(_amountController.text),
        'frequency': _frequency.name,
        'nextOccurrence': _nextOccurrence.toUtc().toIso8601String(),
      };

      final cubit = context.read<RecurringCubit>();

      if (isEditing) {
        cubit.updateRecurringTransaction(widget.recurringTransaction!.id, data);
      } else {
        cubit.createRecurringTransaction(data);
      }

      cubit.loadRecurringTransactions();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return BlocProvider(
      create: (_) => sl<RecurringCubit>(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(isEditing ? 'Edit Recurring' : 'Create Recurring'),
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Please enter a description' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount', prefixText: '₫ '),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Please enter an amount' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<RecurringFrequency>(
                    value: _frequency,
                    decoration: const InputDecoration(labelText: 'Frequency'),
                    items: RecurringFrequency.values.map((f) {
                      return DropdownMenuItem(
                        value: f,
                        child: Text(f.name[0].toUpperCase() + f.name.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _frequency = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Next Occurrence'),
                    subtitle: Text(dateFormat.format(_nextOccurrence)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _saveRecurringTransaction(context),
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