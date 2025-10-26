import 'package:flutter/material.dart';
import '../models/member.dart';

class BalanceSummary extends StatelessWidget {
  final List<Member> members;
  final Map<String, double> balances;
  final List<Map<String, dynamic>> settlementSuggestions;

  const BalanceSummary({
    super.key,
    required this.members,
    required this.balances,
    required this.settlementSuggestions,
  });

  @override
  Widget build(BuildContext context) {
    final debtors = members.where((m) => (balances[m.id] ?? 0) < 0).toList()
      ..sort((a, b) => (balances[a.id] ?? 0).compareTo(balances[b.id] ?? 0));
    
    final creditors = members.where((m) => (balances[m.id] ?? 0) > 0).toList()
      ..sort((a, b) => (balances[b.id] ?? 0).compareTo(balances[a.id] ?? 0));
    
    final settled = members.where((m) => (balances[m.id] ?? 0) == 0).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (settlementSuggestions.isNotEmpty) ...[
          const Text(
            'Settlement Suggestions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final suggestion in settlementSuggestions)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${_getMemberName(suggestion['from'])} → ${_getMemberName(suggestion['to'])}: PKR ${suggestion['amount'].toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (creditors.isNotEmpty) ...[
          const Text(
            'Owed Money',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
          ),
          const SizedBox(height: 8),
          ...creditors.map((member) => _buildBalanceCard(member, true)),
          const SizedBox(height: 16),
        ],
        if (debtors.isNotEmpty) ...[
          const Text(
            'Owes Money',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const SizedBox(height: 8),
          ...debtors.map((member) => _buildBalanceCard(member, false)),
          const SizedBox(height: 16),
        ],
        if (settled.isNotEmpty) ...[
          const Text(
            'All Settled',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          ...settled.map((member) => _buildBalanceCard(member, true)),
        ],
        if (members.isEmpty) ...[
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No members in this group',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBalanceCard(Member member, bool isPositive) {
    final balance = balances[member.id] ?? 0;
    final color = balance == 0 ? Colors.grey : (isPositive ? Colors.green : Colors.red);
    final icon = balance == 0 
        ? Icons.check_circle
        : (isPositive ? Icons.arrow_circle_up : Icons.arrow_circle_down);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(member.name),
        subtitle: member.contact != null ? Text(member.contact!) : null,
        trailing: Text(
          'PKR ${balance.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  String _getMemberName(String memberId) {
    final member = members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => Member(id: '', groupId: '', name: 'Unknown'),
    );
    return member.name;
  }
}