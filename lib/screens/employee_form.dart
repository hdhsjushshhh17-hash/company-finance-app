import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';
import 'package:company_finance/models/employee.dart';

class EmployeeFormScreen extends StatefulWidget {
  const EmployeeFormScreen({super.key});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _baseCtrl = TextEditingController();
  final _bonusCtrl = TextEditingController();
  final _deductionCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _baseCtrl.dispose();
    _bonusCtrl.dispose();
    _deductionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final emp = Employee(
      name: _nameCtrl.text,
      role: _roleCtrl.text,
      baseSalary: double.tryParse(_baseCtrl.text) ?? 0,
      bonus: double.tryParse(_bonusCtrl.text) ?? 0,
      deduction: double.tryParse(_deductionCtrl.text) ?? 0,
    );
    await DBHelper().insertEmployee(emp);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إضافة موظف')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'اسم الموظف'),
                  validator: (v) => v == null || v.isEmpty ? 'الاسم مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleCtrl,
                  decoration: const InputDecoration(labelText: 'المسمى الوظيفي'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _baseCtrl,
                  decoration: const InputDecoration(labelText: 'الراتب الأساسي'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'المبلغ مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bonusCtrl,
                  decoration: const InputDecoration(labelText: 'المكافآت'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _deductionCtrl,
                  decoration: const InputDecoration(labelText: 'الخصومات'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('حفظ الموظف'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}