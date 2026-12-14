import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';
import 'package:company_finance/models/transaction.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double totalIncome = 0;
  double totalExpense = 0;
  double totalSalaries = 0;
  double netProfit = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final db = DBHelper();
    final income = await db.getTotalIncome();
    final expense = await db.getTotalExpense();
    final salaries = await db.getTotalSalaries();
    setState(() {
      totalIncome = income;
      totalExpense = expense;
      totalSalaries = salaries;
      netProfit = income - expense - salaries;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'لوحة التحكم',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _statCard('إجمالي الإيرادات', totalIncome, Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _statCard('المصروفات التشغيلية', totalExpense, Colors.red)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statCard('إجمالي الرواتب', totalSalaries, Colors.orange)),
                const SizedBox(width: 12),
                Expanded(child: _statCard('صافي الربح', netProfit, Colors.blue)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'آخر المعاملات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Transaction>>(
                future: DBHelper().getTransactions(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final txs = snapshot.data!;
                  if (txs.isEmpty) return const Center(child: Text('لا توجد معاملات'));
                  return ListView.builder(
                    itemCount: txs.length > 5 ? 5 : txs.length,
                    itemBuilder: (context, i) {
                      final tx = txs[i];
                      return ListTile(
                        leading: Icon(
                          tx.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                          color: tx.type == 'income' ? Colors.green : Colors.red,
                        ),
                        title: Text(tx.description),
                        subtitle: Text(
                          '${tx.category} - ${DateFormat('yyyy-MM-dd', 'ar').format(tx.date)}',
                        ),
                        trailing: Text(
                          '${tx.type == 'income' ? '+' : '-'}${tx.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tx.type == 'income' ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: color.withOpacity(0.7))),
          const SizedBox(height: 8),
          Text(
            '${value.toStringAsFixed(2)} ج.م',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}