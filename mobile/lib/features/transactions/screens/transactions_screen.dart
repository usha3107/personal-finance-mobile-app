import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubit/transactions_cubit.dart';
import '../widgets/transaction_list_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/debounce_utils.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../widgets/common/error_state_widget.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 400));
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    context.read<TransactionsCubit>().loadTransactions();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<TransactionsCubit>().loadNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(kAddTransactionRoute),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Transactions', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              // Search bar
              TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.textPrimary),
                onChanged: (value) {
                  _debouncer.run(() {
                    // Filter is description-based in local list for now
                    setState(() {});
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search transactions...', hintStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  filled: true, fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              // Filter chips
              Row(
                children: [
                  _buildFilterChip('All', _selectedType == null),
                  const SizedBox(width: 8),
                  _buildFilterChip('Income', _selectedType == 'income'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Expense', _selectedType == 'expense'),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<TransactionsCubit, TransactionsState>(
                  builder: (context, state) {
                    if (state.errorMessage != null && state.transactions.isEmpty) {
                      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => context.read<TransactionsCubit>().loadTransactions());
                    }

                    var filtered = state.transactions;
                    if (_selectedType != null) {
                      filtered = filtered.where((t) => t.transactionType == _selectedType).toList();
                    }
                    final query = _searchController.text.toLowerCase();
                    if (query.isNotEmpty) {
                      filtered = filtered.where((t) => (t.description ?? '').toLowerCase().contains(query) ||
                        (t.categoryName ?? '').toLowerCase().contains(query)).toList();
                    }

                    if (filtered.isEmpty && !state.isLoading) {
                      return EmptyStateWidget(
                        title: 'No transactions',
                        subtitle: 'Start tracking by adding your first transaction',
                        actionLabel: 'Add Transaction',
                        onAction: () => context.push(kAddTransactionRoute),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: filtered.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= filtered.length) {
                          return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: AppColors.primary)));
                        }
                        final txn = filtered[index];
                        return TransactionListItem(
                          transaction: txn,
                          onTap: () {},
                          onDelete: () => context.read<TransactionsCubit>().deleteTransaction(txn.id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (label == 'All') { _selectedType = null; }
          else { _selectedType = label.toLowerCase(); }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.surfaceLight),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500)),
      ),
    );
  }
}
