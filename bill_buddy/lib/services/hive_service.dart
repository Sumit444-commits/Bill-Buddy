import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../models/expense.dart';
import '../models/settlement.dart';

class HiveService {
  static Future<void> init() async {
    // Use initFlutter() for all platforms - it handles web automatically
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(GroupAdapter());
    Hive.registerAdapter(MemberAdapter());
    Hive.registerAdapter(ExpenseAdapter());
    Hive.registerAdapter(SettlementAdapter());
    
    // Open boxes
    await Hive.openBox<Group>('groups');
    await Hive.openBox<Member>('members');
    await Hive.openBox<Expense>('expenses');
    await Hive.openBox<Settlement>('settlements');
  }
}