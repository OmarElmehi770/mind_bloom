import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../../domain/entities/milestone.dart';
import '../models/milestone_model.dart';

abstract interface class MilestonesRemoteDataSource {
  Future<List<MilestoneModel>> fetchCatalog({String? domain, int? ageMonths, String? search});
  Future<List<MilestoneModel>> fetchMilestonesForChild(String childId);
  Future<MilestoneModel> toggleMilestoneCompletion(
    String milestoneId,
    String childId,
    bool completed, {
    String? notes,
  });
}

class MockMilestonesRemoteDataSource implements MilestonesRemoteDataSource {
  MockMilestonesRemoteDataSource(this._db, this._latency);

  final MockDatabase _db;
  final MockLatency _latency;
  static const _table = 'milestones';

  @override
  Future<List<MilestoneModel>> fetchCatalog({
    String? domain,
    int? ageMonths,
    String? search,
  }) async {
    await _latency();
    var models = _db.all(_table).map(MilestoneModel.fromJson).toList();
    if (domain != null && domain.trim().isNotEmpty) {
      final parsedDomain = MilestoneDomain.fromApi(domain);
      models = models.where((m) => m.domain == parsedDomain).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      models = models
          .where((m) =>
              m.title.toLowerCase().contains(q) || m.description.toLowerCase().contains(q))
          .toList();
    }
    return models;
  }

  @override
  Future<List<MilestoneModel>> fetchMilestonesForChild(String childId) async {
    await _latency();
    final rows = _db.all(_table);
    return rows.map((row) => MilestoneModel.fromJson(row, childId: childId)).toList();
  }

  @override
  Future<MilestoneModel> toggleMilestoneCompletion(
    String milestoneId,
    String childId,
    bool completed, {
    String? notes,
  }) async {
    await _latency();
    final row = _db.findById(_table, milestoneId);
    if (row == null) throw const NotFoundException('Milestone not found');

    final completedList = (row['completedChildIds'] as List<dynamic>?)?.cast<String>().toList() ?? [];
    if (completed && !completedList.contains(childId)) {
      completedList.add(childId);
    } else if (!completed && completedList.contains(childId)) {
      completedList.remove(childId);
    }
    row['completedChildIds'] = completedList;
    final updated = await _db.update(_table, row);
    return MilestoneModel.fromJson(updated!, childId: childId);
  }
}
