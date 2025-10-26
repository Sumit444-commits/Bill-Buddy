import 'package:hive/hive.dart';

part 'group.g.dart';

@HiveType(typeId: 0)
class Group extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  late List<String> memberIds;

  @HiveField(4)
  late List<String> expenseIds;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  late DateTime updatedAt;

  Group({
    required this.id,
    required this.name,
    this.description,
    required this.memberIds,
    required this.expenseIds,
    required this.createdAt,
    required this.updatedAt,
  });
}