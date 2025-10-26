import 'package:flutter/foundation.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../models/expense.dart';
import '../models/settlement.dart';
import '../services/group_service.dart';
import '../services/expense_service.dart';
import '../services/settlement_service.dart';
import '../utils/calculations.dart';

class GroupDetailProvider with ChangeNotifier {
  final GroupService _groupService;
  final ExpenseService _expenseService;
  final SettlementService _settlementService;
  
  Group? _group;
  List<Member> _members = [];
  List<Expense> _expenses = [];
  List<Settlement> _settlements = [];
  bool _isLoading = false;

  GroupDetailProvider(
    this._groupService,
    this._expenseService,
    this._settlementService,
  );

  Group? get group => _group;
  List<Member> get members => _members;
  List<Expense> get expenses => _expenses;
  List<Settlement> get settlements => _settlements;
  bool get isLoading => _isLoading;

  Map<String, double> get balances {
    return CalculationUtils.calculateBalances(_expenses, _members, _settlements);
  }

  List<Map<String, dynamic>> get settlementSuggestions {
    return CalculationUtils.getSettlementSuggestions(balances);
  }

  Future<void> loadGroupDetail(String groupId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _group = _groupService.getGroup(groupId);
      _members = _groupService.getMembersByGroup(groupId);
      _expenses = _expenseService.getExpensesByGroup(groupId);
      _settlements = _settlementService.getSettlementsByGroup(groupId);
    } catch (error) {
      if (kDebugMode) {
        print('Error loading group detail: $error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMember(Member member) async {
    try {
      await _groupService.addMember(member);
      if (_group != null) {
        _group!.memberIds.add(member.id);
        _group!.updatedAt = DateTime.now();
        await _groupService.updateGroup(_group!);
        await loadGroupDetail(_group!.id);
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      await _expenseService.addExpense(expense);
      await loadGroupDetail(expense.groupId);
    } catch (error) {
      rethrow;
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    try {
      await _expenseService.deleteExpense(expenseId);
      _expenses.removeWhere((expense) => expense.id == expenseId);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addSettlement(Settlement settlement) async {
    try {
      await _settlementService.addSettlement(settlement);
      await loadGroupDetail(settlement.groupId);
    } catch (error) {
      rethrow;
    }
  }
}