import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'services/hive_service.dart';
import 'services/group_service.dart';
import 'services/expense_service.dart';
import 'services/settlement_service.dart';
import 'providers/groups_provider.dart';
import 'providers/group_detail_provider.dart';
import 'screens/home_screen.dart';
import 'models/group.dart';
import 'models/member.dart';
import 'models/settlement.dart';
import 'models/expense.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await HiveService.init();
    
    // Initialize services
    final groupBox = Hive.box<Group>('groups');
    final memberBox = Hive.box<Member>('members');
    final expenseBox = Hive.box<Expense>('expenses');
    final settlementBox = Hive.box<Settlement>('settlements');
    
    final groupService = GroupService(groupBox, memberBox);
    final expenseService = ExpenseService(expenseBox, groupBox);
    final settlementService = SettlementService(settlementBox, groupBox);

    runApp(MyApp(
      groupService: groupService,
      expenseService: expenseService,
      settlementService: settlementService,
    ));
  } catch (error) {
    // Fallback UI if Hive initialization fails
    runApp(const ErrorApp());
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'App Initialization Failed',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please restart the app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => main(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final GroupService groupService;
  final ExpenseService expenseService;
  final SettlementService settlementService;

  const MyApp({
    super.key,
    required this.groupService,
    required this.expenseService,
    required this.settlementService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => GroupsProvider(groupService),
        ),
        ChangeNotifierProxyProvider<GroupsProvider, GroupDetailProvider>(
          create: (context) => GroupDetailProvider(
            groupService,
            expenseService,
            settlementService,
          ),
          update: (context, groupsProvider, groupDetailProvider) {
            return GroupDetailProvider(
              groupService,
              expenseService,
              settlementService,
            );
          },
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BillBuddy',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}