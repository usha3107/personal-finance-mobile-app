import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/transactions/models/transaction_model.dart';

Future<String> exportTransactionsToCSV(
  List<TransactionModel> transactions,
  String currencyCode,
) async {
  final buffer = StringBuffer();

  // Header row
  buffer.writeln('date,description,category,type,amount,account,currency');

  // Data rows
  final dateFormat = DateFormat('yyyy-MM-dd');
  for (final txn in transactions) {
    final date = dateFormat.format(txn.transactionDate);
    final description = _escapeCsv(txn.description ?? '');
    final category = _escapeCsv(txn.categoryName ?? '');
    final type = txn.transactionType;
    final amount = txn.amount.toStringAsFixed(2);
    final account = _escapeCsv(txn.accountName ?? '');
    final currency = currencyCode;

    buffer.writeln('$date,$description,$category,$type,$amount,$account,$currency');
  }

  // Save to file
  final directory = await getApplicationDocumentsDirectory();
  final now = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final filename = 'fintrack_export_$now.csv';
  final file = File('${directory.path}/$filename');

  await file.writeAsString(buffer.toString());

  return file.path;
}

String _escapeCsv(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
