import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/group_detail_provider.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final String groupId;

  const AddExpenseScreen({super.key, required this.groupId});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedPayerId;
  DateTime _selectedDate = DateTime.now();
  final List<String> _selectedParticipants = [];

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  void _loadGroupData() {
    final provider = Provider.of<GroupDetailProvider>(context, listen: false);
    if (provider.members.isNotEmpty) {
      _selectedPayerId = provider.members.first.id;
      _selectedParticipants.addAll(provider.members.map((m) => m.id));
    }
  }

  Future<void> _saveExpense() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      return;
    }

    if (_selectedPayerId == null || _selectedParticipants.length < 2) {
      return;
    }

    try {
      final provider = Provider.of<GroupDetailProvider>(context, listen: false);
      const uuid = Uuid();

      final expense = Expense(
        id: uuid.v4(),
        groupId: widget.groupId,
        title: _titleController.text,
        amount: double.parse(_amountController.text),
        payerId: _selectedPayerId!,
        participants: List.from(_selectedParticipants),
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      await provider.addExpense(expense);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      // Handle error silently
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  double _calculateShare() {
    if (_selectedParticipants.isEmpty) return 0;
    final amount = double.tryParse(_amountController.text) ?? 0;
    return amount / _selectedParticipants.length;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupDetailProvider>(
      builder: (context, provider, child) {
        final members = provider.members;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Add Expense'),
            actions: [
              IconButton(
                icon: const Icon(Icons.save),
                onPressed: _saveExpense,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'PKR  ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedPayerId,
                  decoration: const InputDecoration(
                    labelText: 'Paid by',
                    border: OutlineInputBorder(),
                  ),
                  items: members.map((member) {
                    return DropdownMenuItem(
                      value: member.id,
                      child: Text(member.name),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedPayerId = value),
                ),
                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: _selectDate,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Participants',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...members.map((member) {
                  return CheckboxListTile(
                    title: Text(member.name),
                    value: _selectedParticipants.contains(member.id),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedParticipants.add(member.id);
                        } else {
                          _selectedParticipants.remove(member.id);
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 16),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                if (_amountController.text.isNotEmpty && 
                    _selectedParticipants.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Split Preview',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Each person pays: PKR ${_calculateShare().toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}