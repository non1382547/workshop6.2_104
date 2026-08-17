import 'package:flutter/material.dart';
import 'database_helper.dart';

class AddEditScreen extends StatefulWidget {
  final Expense? expense;

  const AddEditScreen({super.key, this.expense});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late double _amount;
  late String _type;
  late String _date;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _title = widget.expense!.title;
      _amount = widget.expense!.amount;
      _type = widget.expense!.type;
      _date = widget.expense!.date;
    } else {
      _title = '';
      _amount = 0.0;
      _type = 'expense';
      _date = DateTime.now().toString().split(' ')[0]; // วันที่ปัจจุบันรูปแบบ YYYY-MM-DD
    }
  }

  Future<void> _saveForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (widget.expense == null) {
        // เพิ่มข้อมูลใหม่
        await DatabaseHelper.instance.insertExpense(
          Expense(title: _title, amount: _amount, type: _type, date: _date),
        );
      } else {
        // แก้ไขข้อมูลเดิม
        await DatabaseHelper.instance.updateExpense(
          Expense(id: widget.expense!.id, title: _title, amount: _amount, type: _type, date: _date),
        );
      }

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'แก้ไขรายการ' : 'เพิ่มรายการใหม่', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // เลือกประเภท (รายรับ / รายจ่าย)
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'ประเภท',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text('รายจ่าย', style: TextStyle(color: Colors.red))),
                  DropdownMenuItem(value: 'income', child: Text('รายรับ', style: TextStyle(color: Colors.green))),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              // ชื่อรายการ
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'ชื่อรายการ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณากรอกชื่อรายการ';
                  }
                  return null;
                },
                onSaved: (value) {
                  _title = value!;
                },
              ),
              const SizedBox(height: 16),
              // จำนวนเงิน
              TextFormField(
                initialValue: widget.expense != null ? _amount.toString() : '',
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'จำนวนเงิน (บาท)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณากรอกจำนวนเงิน';
                  }
                  if (double.tryParse(value) == null) {
                    return 'กรุณากรอกตัวเลขที่ถูกต้อง';
                  }
                  return null;
                },
                onSaved: (value) {
                  _amount = double.parse(value!);
                },
              ),
              const SizedBox(height: 16),
              // วันที่
              TextFormField(
                initialValue: _date,
                decoration: const InputDecoration(
                  labelText: 'วันที่ (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณากรอกวันที่';
                  }
                  return null;
                },
                onSaved: (value) {
                  _date = value!;
                },
              ),
              const SizedBox(height: 24),
              // ปุ่มบันทึก
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _saveForm,
                child: Text(
                  isEditing ? 'บันทึกการแก้ไข' : 'บันทึกข้อมูล',
                  style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}