
import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 2)
class Expense extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String groupId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late double amount;

  @HiveField(4)
  late String payerId;

  @HiveField(5)
  late List<String> participants;

  @HiveField(6)
  late DateTime date;

  @HiveField(7)
  String? note;

  Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.payerId,
    required this.participants,
    required this.date,
    this.note,
  });
}