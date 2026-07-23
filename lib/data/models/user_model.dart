import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final double totalCarbon;
  final double weeklyCarbon;
  final double monthlyCarbon;
  final int streakDays;
  final int rank;
  final int greenPoints;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.totalCarbon = 0.0,
    this.weeklyCarbon = 0.0,
    this.monthlyCarbon = 0.0,
    this.streakDays = 0,
    this.rank = 0,
    this.greenPoints = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: d['email'] ?? '',
      displayName: d['displayName'] ?? '',
      photoUrl: d['photoUrl'],
      totalCarbon: (d['totalCarbon'] ?? 0).toDouble(),
      weeklyCarbon: (d['weeklyCarbon'] ?? 0).toDouble(),
      monthlyCarbon: (d['monthlyCarbon'] ?? 0).toDouble(),
      streakDays: d['streakDays'] ?? 0,
      rank: d['rank'] ?? 0,
      greenPoints: d['greenPoints'] ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'totalCarbon': totalCarbon,
        'weeklyCarbon': weeklyCarbon,
        'monthlyCarbon': monthlyCarbon,
        'streakDays': streakDays,
        'rank': rank,
        'greenPoints': greenPoints,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };
}
