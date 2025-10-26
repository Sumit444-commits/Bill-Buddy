import 'package:flutter/foundation.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../services/group_service.dart';

class GroupsProvider with ChangeNotifier {
  final GroupService _groupService;
  
  List<Group> _groups = [];
  bool _isLoading = false;

  GroupsProvider(this._groupService);

  List<Group> get groups => _groups;
  bool get isLoading => _isLoading;

  Future<void> loadGroups() async {
    _isLoading = true;
    notifyListeners();

    try {
      _groups = _groupService.getAllGroups();
    } catch (error) {
      if (kDebugMode) {
        print('Error loading groups: $error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createGroup(Group group) async {
    try {
      await _groupService.createGroup(group);
      await loadGroups();
    } catch (error) {
      if (kDebugMode) {
        print('Error creating group: $error');
      }
      rethrow;
    }
  }

  Future<void> addMember(Member member) async {
    try {
      await _groupService.addMember(member);
      final groupIndex = _groups.indexWhere((g) => g.id == member.groupId);
      if (groupIndex != -1) {
        _groups[groupIndex].memberIds.add(member.id);
        _groups[groupIndex].updatedAt = DateTime.now();
        notifyListeners();
      }
    } catch (error) {
      if (kDebugMode) {
        print('Error adding member: $error');
      }
      rethrow;
    }
  }

  Future<void> deleteGroup(String groupId) async {
    try {
      await _groupService.deleteGroup(groupId);
      _groups.removeWhere((group) => group.id == groupId);
      notifyListeners();
    } catch (error) {
      if (kDebugMode) {
        print('Error deleting group: $error');
      }
      rethrow;
    }
  }
}