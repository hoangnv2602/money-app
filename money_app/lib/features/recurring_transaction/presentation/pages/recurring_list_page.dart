import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/recurring_cubit.dart';

class RecurringListPage extends StatefulWidget {
  const RecurringListPage({super.key});

  @override
  State<RecurringListPage> createState() => _RecurringListPageState();
}

class _RecurringListPageState extends State<RecurringListPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RecurringCubit>()..loadRecurringTransactions(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recurring Transactions'),
        ),
        body: BlocBuilder<RecurringCubit, RecurringState>(
          builder: (context, state) {
            final currencyFormat = NumberFormat.currency(symbol: '₫', decimalDigits: 0);
            final dateFormat = DateFormat('dd/MM/yyyy');

            if (state is RecurringLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RecurringError) {
              return Center(child: Text(state.message));
            }

            if (state is RecurringLoaded) {
              if (state.recurringTransactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.repeat,
                          size: 80, color: AppTheme.textSecondary),
                      const SizedBox(height: 16),
                      Text('No recurring transactions yet',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.push('/home/recurring-form'),
                        child: const Text('Create Recurring'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.recurringTransactions.length,
                itemBuilder: (context, index) {
                  final item = state.recurringTransactions[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.secondaryColor.withValues(alpha: 0.1),
                        child: Icon(Icons.repeat, color: AppTheme.secondaryColor),
                      ),
                      title: Text(item.description),
                      subtitle: Text(
                        '${item.frequencyLabel} • Next: ${dateFormat.format(item.nextOccurrence)}',
                      ),
                      trailing: Text(
                        currencyFormat.format(item.amount),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onTap: () => context.push('/home/recurring-form', extra: item),
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/home/recurring-form'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}