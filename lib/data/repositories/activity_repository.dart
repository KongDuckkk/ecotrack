import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecotrack/data/models/activity_model.dart';
import 'package:ecotrack/data/models/user_model.dart';
import 'package:ecotrack/core/constants/app_constants.dart';

class ActivityRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  double calculateCarbon(ActivityType type, double quantity) {
    final factor = AppConstants.emissionFactors[type.factorKey] ?? 0.0;
    return factor * quantity;
  }

  Future<ActivityModel> addActivity({
    required String userId,
    required ActivityType type,
    required double quantity,
    String? note,
  }) async {
    final carbonKg = calculateCarbon(type, quantity);
    final now = DateTime.now();
    final data = {
      'userId': userId, 'type': type.name, 'quantity': quantity, 'carbonKg': carbonKg,
      'note': note, 'imageUrl': null,
      'date': Timestamp.fromDate(now), 'createdAt': Timestamp.fromDate(now),
    };
    final docRef = await _db.collection(AppConstants.activitiesCollection).add(data);
    await _updateUserStats(userId, carbonKg);
    return ActivityModel(
      id: docRef.id, userId: userId, type: type, quantity: quantity,
      carbonKg: carbonKg, note: note, date: now, createdAt: now,
    );
  }

  Stream<List<ActivityModel>> getUserActivities(String userId) {
    return _db
        .collection(AppConstants.activitiesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ActivityModel.fromFirestore).toList());
  }

  Future<List<ActivityModel>> getActivitiesByDateRange({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final snap = await _db
        .collection(AppConstants.activitiesCollection)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map(ActivityModel.fromFirestore).toList();
  }

  Future<double> getTodayCarbon(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final List<ActivityModel> list =
        await getActivitiesByDateRange(userId: userId, start: start, end: end);
    double total = 0.0;
    for (final a in list) {
      total = total + a.carbonKg;
    }
    return total;
  }

  Future<Map<String, double>> getWeeklyData(String userId) async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    final List<ActivityModel> list =
        await getActivitiesByDateRange(userId: userId, start: start, end: now);
    final Map<String, double> result = {};
    for (int i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      result['${d.day}/${d.month}'] = 0.0;
    }
    for (final a in list) {
      final key = '${a.date.day}/${a.date.month}';
      if (result.containsKey(key)) result[key] = result[key]! + a.carbonKg;
    }
    return result;
  }

  Future<Map<String, double>> getMonthlyData(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final List<ActivityModel> list =
        await getActivitiesByDateRange(userId: userId, start: start, end: now);
    final Map<String, double> result = {'Tuan 1': 0.0, 'Tuan 2': 0.0, 'Tuan 3': 0.0, 'Tuan 4': 0.0};
    for (final a in list) {
      final w = 'Tuan ${((a.date.day - 1) ~/ 7) + 1}';
      result[w] = (result[w] ?? 0.0) + a.carbonKg;
    }
    return result;
  }

  Future<Map<ActivityCategory, double>> getCategoryBreakdown(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final List<ActivityModel> list =
        await getActivitiesByDateRange(userId: userId, start: start, end: now);
    final Map<ActivityCategory, double> result = {for (final c in ActivityCategory.values) c: 0.0};
    for (final a in list) {
      result[a.category] = (result[a.category] ?? 0.0) + a.carbonKg;
    }
    return result;
  }

  Future<void> deleteActivity(String activityId, String userId, double carbonKg) async {
    await _db.collection(AppConstants.activitiesCollection).doc(activityId).delete();
    await _updateUserStats(userId, -carbonKg);
  }

  Future<void> _updateUserStats(String userId, double carbonKg) async {
    final ref = _db.collection(AppConstants.usersCollection).doc(userId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final user = UserModel.fromFirestore(snap);
      final pointsGain = carbonKg < 0 ? 10 : (carbonKg < 0.5 ? 5 : 0);
      tx.update(ref, {
        'totalCarbon': (user.totalCarbon + carbonKg).clamp(0.0, double.infinity),
        'weeklyCarbon': (user.weeklyCarbon + carbonKg).clamp(0.0, double.infinity),
        'monthlyCarbon': (user.monthlyCarbon + carbonKg).clamp(0.0, double.infinity),
        'greenPoints': user.greenPoints + pointsGain,
        'updatedAt': Timestamp.now(),
      });
    });
  }
}
