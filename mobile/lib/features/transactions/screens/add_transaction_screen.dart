import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../dashboard/cubit/dashboard_cubit.dart';
import '../../transactions/cubit/transactions_cubit.dart';
import '../../transactions/models/transaction_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  String _type = 'expense';
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedAccountId;
  String? _selectedCategoryId;
  bool _isRecurring = false;

  @override
  void dispose() { _amountController.dispose(); _descriptionController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final dashState = context.watch<DashboardCubit>().state;
    final accounts = dashState.accounts;
    final categories = dashState.categories.where((c) => c.categoryType == _type).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: AppColors.textPrimary), onPressed: () => context.pop()),
        title: const Text('Add Transaction', style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type toggle
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Expanded(child: GestureDetector(
                    onTap: () => setState(() { _type = 'expense'; _selectedCategoryId = null; }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _type == 'expense' ? AppColors.expense : Colors.transparent,
                        borderRadius: BorderRadius.circular(14)),
                      child: Center(child: Text('Expense', style: TextStyle(color: _type == 'expense' ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.w600))),
                    ),
                  )),
                  Expanded(child: GestureDetector(
                    onTap: () => setState(() { _type = 'income'; _selectedCategoryId = null; }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _type == 'income' ? AppColors.income : Colors.transparent,
                        borderRadius: BorderRadius.circular(14)),
                      child: Center(child: Text('Income', style: TextStyle(color: _type == 'income' ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.w600))),
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Amount
            TextField(
              controller: _amountController, keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 36, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0', hintStyle: TextStyle(color: AppColors.textMuted.withOpacity(0.5), fontSize: 36),
                prefixText: '₹ ', prefixStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 36, fontWeight: FontWeight.w700),
                filled: true, fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            // Account dropdown
            _buildDropdown('Account', _selectedAccountId, accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.accountName))).toList(),
              (val) => setState(() => _selectedAccountId = val)),
            const SizedBox(height: 16),
            // Category dropdown
            _buildDropdown('Category', _selectedCategoryId, categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.categoryName))).toList(),
              (val) => setState(() => _selectedCategoryId = val)),
            const SizedBox(height: 16),
            // Date
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
                if (date != null) setState(() => _selectedDate = date);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  const Icon(Icons.calendar_today, color: AppColors.textMuted, size: 20),
                  const SizedBox(width: 12),
                  Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            // Description
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Description (optional)', labelStyle: const TextStyle(color: AppColors.textMuted),
                filled: true, fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            // Recurring toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recurring Transaction', style: TextStyle(color: AppColors.textPrimary)),
                value: _isRecurring, onChanged: (val) => setState(() => _isRecurring = val),
                activeColor: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            // Submit
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _type == 'income' ? AppColors.income : AppColors.expense,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _selectedAccountId == null || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields'), backgroundColor: AppColors.error));
      return;
    }
    context.read<TransactionsCubit>().createTransaction(CreateTransactionData(
      accountId: _selectedAccountId!,
      categoryId: _selectedCategoryId!,
      amount: amount,
      transactionType: _type,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      transactionDate: _selectedDate,
      isRecurring: _isRecurring,
    ));
    context.pop();
  }

  Widget _buildDropdown(String label, String? value, List<DropdownMenuItem<String>> items, void Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value, items: items, onChanged: onChanged, dropdownColor: AppColors.surface,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label, labelStyle: const TextStyle(color: AppColors.textMuted),
        filled: true, fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}
