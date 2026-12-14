import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  double totalIncome = 0;
  double totalExpense = 0;
  double totalSalaries = 0;
  double netProfit = 0;
  int employeeCount = 0;

  @override
  void initState() {
    super.initState();
    _loadAdminStats();
  }

  Future<void> _loadAdminStats() async {
    final db = DBHelper();
    final inc = await db.getTotalIncome();
    final exp = await db.getTotalExpense();
    final sal = await db.getTotalSalaries();
    final emps = await db.getEmployees();
    setState(() {
      totalIncome = inc;
      totalExpense = exp;
      totalSalaries = sal;
      netProfit = inc - exp - sal;
      employeeCount = emps.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('لوحة المؤسس (الإدارة)')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              const Text(
                'إحصائيات مؤسسية',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _adminCard('إجمالي الإيرادات', totalIncome.toStringAsFixed(2), Colors.green),
              const SizedBox(height: 12),
              _adminCard('إجمالي المصروفات', totalExpense.toStringAsFixed(2), Colors.red),
              const SizedBox(height: 12),
              _adminCard('إجمالي الرواتب', totalSalaries.toStringAsFixed(2), Colors.orange),
              const SizedBox(height: 12),
              _adminCard(
                'صافي الربح المؤسسي',
                netProfit.toStringAsFixed(2),
                Colors.blue,
              ),
              const SizedBox(height: 12),
              _adminCard('عدد الموظفين', employeeCount.toString(), Colors.indigo),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'إجراءات المؤسس',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('تحديث البيانات'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: _loadAdminStats,
              ),
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('موقع قاعدة البيانات'),
                subtitle: const Text('تُحفظ محلياً عبر sqflite في مجلد مستندات التطبيق'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'البيانات تُخزّن محلياً ولا تُفقد عند إغلاق التطبيق',
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('الخروج من وضع المؤسس'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _adminCard(String title, String value, Color color) {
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
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}