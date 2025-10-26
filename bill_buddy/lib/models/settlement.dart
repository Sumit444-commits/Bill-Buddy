import 'package:hive/hive.dart';

part 'settlement.g.dart';

@HiveType(typeId: 3)
class Settlement extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String groupId;

  @HiveField(2)
  late String fromMemberId;

  @HiveField(3)
  late String toMemberId;

  @HiveField(4)
  late double amount;

  @HiveField(5)
  late DateTime date;

  @HiveField(6)
  String? note;

  Settlement({
    required this.id,
    required this.groupId,
    required this.fromMemberId,
    required this.toMemberId,
    required this.amount,
    required this.date,
    this.note,
  });
}