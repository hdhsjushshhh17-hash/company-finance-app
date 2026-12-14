import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';
import 'package:company_finance/models/transaction.dart';
import 'package:intl/intl.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  List<Transaction> transactions = [];
  int? selectedMonth;
  int? selectedYear;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DBHelper().getTransactions(
      month: selectedMonth,
      year: selectedYear,
    );
    setState(() => transactions = list);
  }

  Future<void> _filterByMonth() async {
    final month = await showDialog<int>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('اختر الشهر'),
        children: List.generate(12, (i) {
          final m = i + 1;
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, m),
            child: Text(DateFormat('MMMM', 'ar').format(DateTime(2024, m))),
          );
        }),
      ),
    );
    if (month != null) {
      setState(() => selectedMonth = month);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سجل المعاملات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _filterByMonth,
            ),
          ],
        ),
        body: transactions.isEmpty
            ? const Center(child: Text('لا توجد معاملات'))
            : ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, i) {
                  final tx = transactions[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          tx.type == 'income' ? Colors.green : Colors.red,
                      child: Icon(
                        tx.type == 'income' ? Icons.add : Icons.remove,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(tx.description),
                    subtitle: Text(
                      '${tx.category} - ${DateFormat('yyyy-MM-dd', 'ar').format(tx.date)}',
                    ),
                    trailing: Text(
                      '${tx.amount.toStringAsFixed(2)} ج.م',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: tx.type == 'income' ? Colors.green : Colors.red,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}