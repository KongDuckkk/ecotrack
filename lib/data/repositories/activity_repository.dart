import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/activity_model.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class ActivityRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  double calculateCarbon(ActivityType type, double quantity) {
    final factor = AppConstants.emissionFactors[type.factorKey] ?? 0.0;
    return factor * quantity;
  }

  Future<ActivityModel> addActivity({
    required String userId,
    required ActivityType type,
    required double quantity,
    String? note,
    File? imageFile,
  }) async {
    final carbonKg = calculateCarbon(type, quantity);
    String? imageUrl;

    if (imageFile != null) {
      final ref = _storage.ref()
          .child('activities')
          .child(userId)
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(imageFile);
      imageUrl = await ref.getDownloadURL();
    }

    final now = DateTime.now();
    final data = {
      'userId': userId,
      'type': type.name,
      'quantity': quantity,
      'carbonKg': carbonKg,
      'note': note,
      'imageUrl': imageUrl,
      'date': Timestamp.fromDate(now),
      'createdAt': Timestamp.fromDate(now),
    };

    final docRef = await _db.collection(AppConstants.activitiesCollection).add(data);
    await _updateUserStats(userId, carbonKg);

    return ActivityModel(
      id: docRef.id,
      userId: userId,
      type: type,
      quantity: quantity,
      carbonKg: carbonKg,
      note: note,
      imageUrl: imageUrl,
      date: now,
      createdAt: now,
    );
  }

  Stream<List<ActivityModel>> getUserActivities(String userId) {
    return _db
        .collection(AppConstants.activitiesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ActivityModel.fromFirestore(d)).toList());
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
    return snap.docs.map((d) => ActivityModel.fromFirestore(d)).toList();
  }

  Future<double> getTodayCarbon(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final list = await getActivitiesByDateRange(userId: userId, start: start, end: end);
    return list.fold(0.0, (s, a) => s + a.carbonKg);
  }

  Future<Map<String, double>> getWeeklyData(String userId) async {
    final now = DateTime.now();
    // Start of current week (Monday)
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    final list = await getActivitiesByDateRange(userId: userId, start: start, end: now);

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
    final list = await getActivitiesByDateRange(userId: userId, start: start, end: now);

    final result = {'Tuan 1': 0.0, 'Tuan 2': 0.0, 'Tuan 3': 0.0, 'Tuan 4': 0.0};
    for (final a in list) {
      final week = 'Tuan ${((a.date.day - 1) ~/ 7) + 1}';
      result[week] = (result[week] ?? 0.0) + a.carbonKg;
    }
    return result;
  }

  Future<Map<ActivityCategory, double>> getCategoryBreakdown(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final list = await getActivitiesByDateRange(userId: userId, start: start, end: now);

    final result = <ActivityCategory, double>{};
    for (final cat in ActivityCategory.values) result[cat] = 0.0;
    for (final a in list) result[a.category] = (result[a.category] ?? 0.0) + a.carbonKg;
    return result;
  }

  Future<void> deleteActivity(String activityId, String userId, double carbonKg) async {
    await _db.collection(AppConstants.activitiesCollection).doc(activityId).delete();
    await _updateUserStats(userId, -carbonKg);
  }

  Future<void> _updateUserStats(String userId, double carbonKg) async {
    final userRef = _db.collection(AppConstants.usersCollection).doc(userId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      if (!snap.exists) return;
      final user = UserModel.fromFirestore(snap);
      final newTotal = (user.totalCarbon + carbonKg).clamp(0.0, double.infinity);
      final newWeekly = (user.weeklyCarbon + carbonKg).clamp(0.0, double.infinity);
      final newMonthly = (user.monthlyCarbon + carbonKg).clamp(0.0, double.infinity);
      // Award green points for eco actions
      final pointsGain = carbonKg < 0 ? 10 : (carbonKg < 0.5 ? 5 : 0);
      tx.update(userRef, {
        'totalCarbon': newTotal,
        'weeklyCarbon': newWeekly,
        'monthlyCarbon': newMonthly,
        'greenPoints': user.greenPoints + pointsGain,
        'updatedAt': Timestamp.now(),
      });
    });
  }
}
