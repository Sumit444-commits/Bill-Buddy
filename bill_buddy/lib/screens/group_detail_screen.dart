import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/group_detail_provider.dart';
import '../widgets/expense_list.dart';
import '../widgets/balance_summary.dart';
import 'add_expense_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupDetailProvider>(context, listen: false)
          .loadGroupDetail(widget.groupId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _deleteExpense(String expenseId) async {
    try {
      await Provider.of<GroupDetailProvider>(context, listen: false)
      .deleteExpense(expenseId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense deleted successfully')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting expense: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupDetailProvider>(
      builder: (context, groupProvider, child) {
        final group = groupProvider.group;
        
        return Scaffold(
          appBar: AppBar(
            title: group == null 
                ? const Text('Loading...')
                : Text(group.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: _shareSummary,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Expenses'),
                Tab(text: 'Summary'),
              ],
            ),
          ),
          body: groupProvider.isLoading || group == null
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    ExpenseList(
                      expenses: groupProvider.expenses,
                      onDelete: _deleteExpense,
                    ),
                    BalanceSummary(
                      members: groupProvider.members,
                      balances: groupProvider.balances,
                      settlementSuggestions: groupProvider.settlementSuggestions,
                    ),
                  ],
                ),
          floatingActionButton: _tabController.index == 0
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddExpenseScreen(
                          groupId: widget.groupId,
                        ),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }

  void _shareSummary() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share functionality coming soon')),
    );
  }
}