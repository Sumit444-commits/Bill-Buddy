import 'package:hive/hive.dart';
import '../models/settlement.dart';
import '../models/group.dart';

class SettlementService {
  final Box<Settlement> _settlementBox;
  final Box<Group> _groupBox;

  SettlementService(this._settlementBox, this._groupBox);

  List<Settlement> getSettlementsByGroup(String groupId) {
    return _settlementBox.values
        .where((settlement) => settlement.groupId == groupId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addSettlement(Settlement settlement) async {
    await _settlementBox.put(settlement.id, settlement);
    
    // Update group timestamp
    final group = _groupBox.get(settlement.groupId);
    if (group != null) {
      group.updatedAt = DateTime.now();
      await _groupBox.put(group.id, group);
    }
  }

  Future<void> deleteSettlement(String settlementId) async {
    await _settlementBox.delete(settlementId);
  }
}