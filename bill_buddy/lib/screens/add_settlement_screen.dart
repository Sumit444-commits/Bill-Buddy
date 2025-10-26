import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/group_detail_provider.dart';
import '../models/settlement.dart';
import '../models/member.dart';

class AddSettlementScreen extends StatefulWidget {
  final String groupId;

  const AddSettlementScreen({super.key, required this.groupId});

  @override
  State<AddSettlementScreen> createState() => _AddSettlementScreenState();
}

class _AddSettlementScreenState extends State<AddSettlementScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedFromId;
  String? _selectedToId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  void _loadGroupData() {
    final provider = Provider.of<GroupDetailProvider>(context, listen: false);
    final balances = provider.balances;
    
    final debtors = balances.entries.where((e) => e.value < 0).toList();
    final creditors = balances.entries.where((e) => e.value > 0).toList();
    
    if (debtors.isNotEmpty) _selectedFromId = debtors.first.key;
    if (creditors.isNotEmpty) _selectedToId = creditors.first.key;
  }

  Future<void> _saveSettlement() async {
    if (_amountController.text.isEmpty || 
        _selectedFromId == null || 
        _selectedToId == null) {
      return;
    }

    try {
      final provider = Provider.of<GroupDetailProvider>(context, listen: false);
      const uuid = Uuid();

      final settlement = Settlement(
        id: uuid.v4(),
        groupId: widget.groupId,
        fromMemberId: _selectedFromId!,
        toMemberId: _selectedToId!,
        amount: double.parse(_amountController.text),
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      await provider.addSettlement(settlement);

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

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupDetailProvider>(
      builder: (context, provider, child) {
        final members = provider.members;
        final balances = provider.balances;
        
        final debtors = members.where((m) => (balances[m.id] ?? 0) < 0).toList();
        final creditors = members.where((m) => (balances[m.id] ?? 0) > 0).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Record Settlement'),
            actions: [
              IconButton(
                icon: const Icon(Icons.save),
                onPressed: _saveSettlement,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedFromId,
                  decoration: const InputDecoration(
                    labelText: 'From (Payer)',
                    border: OutlineInputBorder(),
                  ),
                  items: debtors.map((member) {
                    final balance = balances[member.id] ?? 0;
                    return DropdownMenuItem(
                      value: member.id,
                      child: Text(
                        '${member.name} (owes PKR ${(-balance).toStringAsFixed(2)})',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedFromId = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedToId,
                  decoration: const InputDecoration(
                    labelText: 'To (Receiver)',
                    border: OutlineInputBorder(),
                  ),
                  items: creditors.map((member) {
                    final balance = balances[member.id] ?? 0;
                    return DropdownMenuItem(
                      value: member.id,
                      child: Text(
                        '${member.name} (owed PKR ${balance.toStringAsFixed(2)})',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedToId = value),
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
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                if (_selectedFromId != null && _selectedToId != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Settlement Summary',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_getMemberName(_selectedFromId!)} pays ${_getMemberName(_selectedToId!)}',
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

  String _getMemberName(String memberId) {
    final provider = Provider.of<GroupDetailProvider>(context, listen: false);
    final member = provider.members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => Member(id: '', groupId: '', name: 'Unknown'),
    );
    return member.name;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}