import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';
import '../cubit/transaction_cubit.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> with SingleTickerProviderStateMixin {
  late TabController _periodTabController;
  int _currentMonth = DateTime.now().month;
  int _currentYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _periodTabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _periodTabController.dispose();
    super.dispose();
  }

  void _loadTransactions() {
    context.read<TransactionCubit>().loadTransactions(
      month: _currentMonth,
      year: _currentYear,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '', decimalDigits: 0);

    return BlocProvider(
      create: (_) => sl<TransactionCubit>()..loadTransactions(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _showWalletSelector(context),
                      child: const Icon(Icons.help_outline, color: AppTheme.textSecondary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _showWalletSelector(context),
                      child: const Row(
                        children: [
                          Text('Tổng cộng', style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary, size: 20),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(onTap: () {}, child: const Icon(Icons.search, color: AppTheme.textSecondary, size: 22)),
                    const SizedBox(width: 12),
                    GestureDetector(onTap: () {}, child: const Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 22)),
                  ],
                ),
              ),

              // Balance & Period tabs
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    _buildBalanceSection(currencyFormat),
                    TabBar(
                      controller: _periodTabController,
                      labelColor: AppTheme.primaryColor,
                      unselectedLabelColor: AppTheme.textSecondary,
                      indicatorColor: AppTheme.primaryColor,
                      onTap: (index) {
                        final now = DateTime.now();
                        if (index == 0) {
                          setState(() {
                            _currentMonth = now.month > 1 ? now.month - 1 : 12;
                            _currentYear = now.month > 1 ? now.year : now.year - 1;
                          });
                        } else if (index == 1) {
                          setState(() {
                            _currentMonth = now.month;
                            _currentYear = now.year;
                          });
                        } else {
                          setState(() {
                            _currentMonth = now.month < 12 ? now.month + 1 : 1;
                            _currentYear = now.month < 12 ? now.year : now.year + 1;
                          });
                        }
                        _loadTransactions();
                      },
                      tabs: const [
                        Tab(text: 'Tháng trước'),
                        Tab(text: 'Tháng này'),
                        Tab(text: 'Tương lai'),
                      ],
                    ),
                  ],
                ),
              ),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _periodTabController,
                  children: [
                    _buildTabContent(currencyFormat),
                    _buildTabContent(currencyFormat),
                    _buildTabContent(currencyFormat),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceSection(NumberFormat currencyFormat) {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        double totalIncome = 0;
        double totalExpense = 0;

        if (state is TransactionLoaded) {
          for (final tx in state.transactions) {
            if (tx.type == TransactionType.income) {
              totalIncome += tx.amount;
            } else if (tx.type == TransactionType.expense) {
              totalExpense += tx.amount;
            }
          }
        }

        const balance = 63225534; // TODO: get from wallet API

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              const Text('Số dư', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              Text('${currencyFormat.format(balance)} đ', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabContent(NumberFormat currencyFormat) {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TransactionError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 12),
                Text('Không thể tải giao dịch', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadTransactions,
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        if (state is TransactionLoaded) {
          if (state.transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textSecondary),
                  const SizedBox(height: 16),
                  Text('Chưa có giao dịch', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          // Calculate totals
          double totalIncome = 0;
          double totalExpense = 0;
          for (final tx in state.transactions) {
            if (tx.type == TransactionType.income) {
              totalIncome += tx.amount;
            } else if (tx.type == TransactionType.expense) {
              totalExpense += tx.amount;
            }
          }

          return Column(
            children: [
              // Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tiền vào', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        Text('+${currencyFormat.format(totalIncome)} đ', style: const TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tiền ra', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        Text('-${currencyFormat.format(totalExpense)} đ', style: const TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Divider(),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${totalIncome >= totalExpense ? '+' : ''}${currencyFormat.format(totalIncome - totalExpense)} đ',
                          style: TextStyle(
                            color: totalIncome >= totalExpense ? Colors.green : Colors.red,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Transaction list
              Expanded(
                child: _buildTransactionList(currencyFormat, state.transactions),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildTransactionList(NumberFormat currencyFormat, List<Transaction> transactions) {
    // Group by date
    final grouped = <DateTime, List<Transaction>>{};
    for (final tx in transactions) {
      final date = DateTime(tx.transactionDate.year, tx.transactionDate.month, tx.transactionDate.day);
      grouped.putIfAbsent(date, () => []).add(tx);
    }
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final dayTransactions = grouped[date]!;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      date.day.toString(),
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getVietnameseWeekday(date),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _getMonthYear(date),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_getDayTotal(dayTransactions) >= 0 ? '+' : ''}${currencyFormat.format(_getDayTotal(dayTransactions))} đ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _getDayTotal(dayTransactions) >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              ...dayTransactions.asMap().entries.map((entry) {
                final tx = entry.value;
                final isLast = entry.key == dayTransactions.length - 1;
                final isExpense = tx.type == TransactionType.expense;
                final color = tx.categoryColor != null ? _parseColor(tx.categoryColor!) : _getTypeColor(tx.type);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : const Border(
                            bottom: BorderSide(color: Color(0xFFF1F5F9)),
                          ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getCategoryIcon(tx.categoryIcon),
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.description,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (tx.categoryName != null)
                              Text(
                                tx.categoryName!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '${isExpense ? '-' : '+'}${currencyFormat.format(tx.amount)} đ',
                        style: TextStyle(
                          color: isExpense ? Colors.red : Colors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  String _getVietnameseWeekday(DateTime date) {
    const weekdays = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return 'Thứ ${weekdays[date.weekday % 7]}';
  }

  String _getMonthYear(DateTime date) {
    const months = ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'];
    return '${months[date.month - 1]} ${date.year}';
  }

  double _getDayTotal(List<Transaction> transactions) {
    return transactions.fold<double>(0, (sum, tx) {
      if (tx.type == TransactionType.expense) {
        return sum - tx.amount;
      } else if (tx.type == TransactionType.income) {
        return sum + tx.amount;
      }
      return sum;
    });
  }

  Color _getTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return Colors.green;
      case TransactionType.expense:
        return Colors.red;
      case TransactionType.debt:
        return Colors.orange;
    }
  }

  IconData _getCategoryIcon(String? icon) {
    switch (icon) {
      case 'school':
        return Icons.school_outlined;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      case 'receipt_long':
        return Icons.receipt_long_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'work':
        return Icons.work_outlined;
      case 'coffee':
        return Icons.coffee_outlined;
      case 'entertainment':
        return Icons.sports_esports_outlined;
      case 'medical':
        return Icons.medical_services_outlined;
      case 'home':
        return Icons.home_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  void _showWalletSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chọn ví', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.account_balance_wallet, color: AppTheme.primaryColor, size: 20)),
              title: const Text('Tổng cộng', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Tất cả các ví'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            _buildWalletItem('Tiết kiệm', '0 đ', Icons.savings_outlined, Colors.blue),
            _buildWalletItem('Trả góp', '-100 đ', Icons.payments_outlined, Colors.orange),
            _buildWalletItem('Chi tiêu', '5,000,000 đ', Icons.account_balance_wallet, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletItem(String name, String balance, IconData icon, Color color) {
    return ListTile(
      leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Text(balance, style: TextStyle(color: balance.startsWith('-') ? Colors.red : AppTheme.textPrimary, fontWeight: FontWeight.w600)),
      onTap: () => Navigator.pop(context),
    );
  }
}