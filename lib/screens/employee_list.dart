import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';
import 'package:company_finance/models/employee.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  List<Employee> employees = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DBHelper().getEmployees();
    setState(() => employees = list);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إدارة الموظفين')),
        body: employees.isEmpty
            ? const Center(child: Text('لا يوجد موظفون'))
            : ListView.builder(
                itemCount: employees.length,
                itemBuilder: (context, i) {
                  final emp = employees[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(emp.name.isNotEmpty ? emp.name[0] : '?'),
                      ),
                      title: Text(emp.name),
                      subtitle: Text(
                        '${emp.role} - صافي: ${emp.netSalary.toStringAsFixed(2)} ج.م',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Switch(
                            value: emp.isPaid,
                            onChanged: (val) async {
                              await DBHelper().togglePaid(emp.id!, val);
                              _load();
                            },
                          ),
                          const SizedBox(height: 4),
                          Text(
                            emp.isPaid ? 'تم الصرف' : 'بانتظار الصرف',
                            style: TextStyle(
                              color: emp.isPaid ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}