import 'package:hive/hive.dart';
import '../models/expense.dart';
import '../models/group.dart';

class ExpenseService {
  final Box<Expense> _expenseBox;
  final Box<Group> _groupBox;

  ExpenseService(this._expenseBox, this._groupBox);

  List<Expense> getExpensesByGroup(String groupId) {
    return _expenseBox.values
        .where((expense) => expense.groupId == groupId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
    
    // Update group's expense list and timestamp
    final group = _groupBox.get(expense.groupId);
    if (group != null) {
      group.expenseIds.add(expense.id);
      group.updatedAt = DateTime.now();
      await _groupBox.put(group.id, group);
    }
  }

  Future<void> updateExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
    
    // Update group timestamp
    final group = _groupBox.get(expense.groupId);
    if (group != null) {
      group.updatedAt = DateTime.now();
      await _groupBox.put(group.id, group);
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    final expense = _expenseBox.get(expenseId);
    if (expense != null) {
      // Remove from group's expense list
      final group = _groupBox.get(expense.groupId);
      if (group != null) {
        group.expenseIds.remove(expenseId);
        group.updatedAt = DateTime.now();
        await _groupBox.put(group.id, group);
      }
      await _expenseBox.delete(expenseId);
    }
  }
}