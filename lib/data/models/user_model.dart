import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final double totalCarbon; // kg CO2 all time
  final double weeklyCarbon; // kg CO2 this week
  final double monthlyCarbon; // kg CO2 this month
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
    this.totalCarbon = 0,
    this.weeklyCarbon = 0,
    this.monthlyCarbon = 0,
    this.streakDays = 0,
    this.rank = 0,
    this.greenPoints = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      totalCarbon: (data['totalCarbon'] ?? 0).toDouble(),
      weeklyCarbon: (data['weeklyCarbon'] ?? 0).toDouble(),
      monthlyCarbon: (data['monthlyCarbon'] ?? 0).toDouble(),
      streakDays: data['streakDays'] ?? 0,
      rank: data['rank'] ?? 0,
      greenPoints: data['greenPoints'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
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

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    double? totalCarbon,
    double? weeklyCarbon,
    double? monthlyCarbon,
    int? streakDays,
    int? rank,
    int? greenPoints,
  }) {
    return UserModel(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      totalCarbon: totalCarbon ?? this.totalCarbon,
      weeklyCarbon: weeklyCarbon ?? this.weeklyCarbon,
      monthlyCarbon: monthlyCarbon ?? this.monthlyCarbon,
      streakDays: streakDays ?? this.streakDays,
      rank: rank ?? this.rank,
      greenPoints: greenPoints ?? this.greenPoints,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
