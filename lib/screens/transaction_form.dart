import 'package:flutter/material.dart';
import 'package:company_finance/database/db_helper.dart';
import 'package:company_finance/models/transaction.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _catCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _type = 'income';
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _descCtrl.dispose();
    _catCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tx = Transaction(
      type: _type,
      category: _catCtrl.text,
      description: _descCtrl.text,
      amount: double.tryParse(_amountCtrl.text) ?? 0,
      date: _selectedDate,
    );
    await DBHelper().insertTransaction(tx);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إضافة معاملة')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(labelText: 'نوع المعاملة'),
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text('إيراد')),
                    DropdownMenuItem(value: 'expense', child: Text('مصروف')),
                  ],
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'البيان'),
                  validator: (v) => v == null || v.isEmpty ? 'البيان مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catCtrl,
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                  validator: (v) => v == null || v.isEmpty ? 'التصنيف مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountCtrl,
                  decoration: const InputDecoration(labelText: 'المبلغ'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'المبلغ مطلوب' : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('التاريخ'),
                  subtitle: Text(
                    '${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      locale: const Locale('ar'),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('حفظ المعاملة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}