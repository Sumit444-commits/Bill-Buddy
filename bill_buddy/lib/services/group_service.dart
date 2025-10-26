import 'package:hive/hive.dart';
import '../models/group.dart';
import '../models/member.dart';

class GroupService {
  final Box<Group> _groupBox;
  final Box<Member> _memberBox;

  GroupService(this._groupBox, this._memberBox);

  List<Group> getAllGroups() {
    return _groupBox.values.toList();
  }

  Group? getGroup(String id) {
    return _groupBox.get(id);
  }

  Future<void> createGroup(Group group) async {
    await _groupBox.put(group.id, group);
  }

  Future<void> updateGroup(Group group) async {
    group.updatedAt = DateTime.now();
    await _groupBox.put(group.id, group);
  }

  Future<void> deleteGroup(String id) async {
    await _groupBox.delete(id);
  }

  List<Member> getMembersByGroup(String groupId) {
    return _memberBox.values
        .where((member) => member.groupId == groupId)
        .toList();
  }

  Future<void> addMember(Member member) async {
    await _memberBox.put(member.id, member);
  }

  Future<void> removeMember(String memberId) async {
    await _memberBox.delete(memberId);
  }
}