import '../models/expense.dart';
import '../models/member.dart';
import '../models/settlement.dart';

class CalculationUtils {
  static double calculateShare(Expense expense) {
    if (expense.participants.isEmpty) return 0;
    return expense.amount / expense.participants.length;
  }

  static Map<String, double> calculateBalances(
    List<Expense> expenses,
    List<Member> members,
    List<Settlement> settlements,
  ) {
    final balances = <String, double>{};
    
    // Initialize all members with zero balance
    for (final member in members) {
      balances[member.id] = 0;
    }

    // Calculate balances from expenses
    for (final expense in expenses) {
      final share = calculateShare(expense);
      
      for (final participantId in expense.participants) {
        if (participantId == expense.payerId) {
          // Payer gets back the shares of other participants
          balances[participantId] = balances[participantId]! + (expense.amount - share);
        } else {
          // Participants owe money (negative balance)
          balances[participantId] = balances[participantId]! - share;
        }
      }
    }

    // Adjust balances with settlements
    for (final settlement in settlements) {
      balances[settlement.fromMemberId] = balances[settlement.fromMemberId]! - settlement.amount;
      balances[settlement.toMemberId] = balances[settlement.toMemberId]! + settlement.amount;
    }

    return balances;
  }

  static List<Map<String, dynamic>> getSettlementSuggestions(Map<String, double> balances) {
    final creditors = <String, double>{};
    final debtors = <String, double>{};
    final suggestions = <Map<String, dynamic>>[];

    // Separate creditors and debtors
    balances.forEach((memberId, balance) {
      if (balance > 0) {
        creditors[memberId] = balance;
      } else if (balance < 0) {
        debtors[memberId] = -balance; // Store as positive amount
      }
    });

    // Simple greedy algorithm for settlement suggestions
    final creditorEntries = creditors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final debtorEntries = debtors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final debtor in debtorEntries) {
      double remainingDebt = debtor.value;
      
      for (final creditor in creditorEntries) {
        if (creditor.value > 0 && remainingDebt > 0) {
          final settlementAmount = remainingDebt < creditor.value 
              ? remainingDebt 
              : creditor.value;
          
          suggestions.add({
            'from': debtor.key,
            'to': creditor.key,
            'amount': settlementAmount,
          });
          
          remainingDebt -= settlementAmount;
          creditors[creditor.key] = creditor.value - settlementAmount;
        }
        if (remainingDebt <= 0) break;
      }
    }

    return suggestions;
  }
}