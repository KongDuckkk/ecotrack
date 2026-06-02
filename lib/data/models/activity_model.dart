import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityCategory {
  transportation,
  food,
  energy,
  water,
  waste,
}

enum ActivityType {
  // Transportation
  motorcycle,
  carGasoline,
  carElectric,
  bus,
  bicycle,
  walking,
  airplane,

  // Food
  beefMeal,
  porkMeal,
  chickenMeal,
  vegetarianMeal,
  veganMeal,
  seafoodMeal,

  // Energy
  electricity,

  // Water
  water,

  // Waste
  wasteLandfill,
  wasteRecycled,
}

extension ActivityTypeExtension on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.motorcycle:
        return 'Xe máy';
      case ActivityType.carGasoline:
        return 'Ô tô (xăng)';
      case ActivityType.carElectric:
        return 'Ô tô điện';
      case ActivityType.bus:
        return 'Xe buýt';
      case ActivityType.bicycle:
        return 'Xe đạp';
      case ActivityType.walking:
        return 'Đi bộ';
      case ActivityType.airplane:
        return 'Máy bay';
      case ActivityType.beefMeal:
        return 'Ăn thịt bò';
      case ActivityType.porkMeal:
        return 'Ăn thịt lợn';
      case ActivityType.chickenMeal:
        return 'Ăn thịt gà';
      case ActivityType.vegetarianMeal:
        return 'Ăn chay';
      case ActivityType.veganMeal:
        return 'Ăn thuần chay';
      case ActivityType.seafoodMeal:
        return 'Ăn hải sản';
      case ActivityType.electricity:
        return 'Dùng điện';
      case ActivityType.water:
        return 'Dùng nước';
      case ActivityType.wasteLandfill:
        return 'Rác thải (chôn lấp)';
      case ActivityType.wasteRecycled:
        return 'Rác tái chế';
    }
  }

  String get unit {
    switch (this) {
      case ActivityType.motorcycle:
      case ActivityType.carGasoline:
      case ActivityType.carElectric:
      case ActivityType.bus:
      case ActivityType.bicycle:
      case ActivityType.walking:
      case ActivityType.airplane:
        return 'km';
      case ActivityType.beefMeal:
      case ActivityType.porkMeal:
      case ActivityType.chickenMeal:
      case ActivityType.vegetarianMeal:
      case ActivityType.veganMeal:
      case ActivityType.seafoodMeal:
        return 'bữa';
      case ActivityType.electricity:
        return 'kWh';
      case ActivityType.water:
        return 'm³';
      case ActivityType.wasteLandfill:
      case ActivityType.wasteRecycled:
        return 'kg';
    }
  }

  String get icon {
    switch (this) {
      case ActivityType.motorcycle:
        return '🛵';
      case ActivityType.carGasoline:
        return '🚗';
      case ActivityType.carElectric:
        return '⚡';
      case ActivityType.bus:
        return '🚌';
      case ActivityType.bicycle:
        return '🚲';
      case ActivityType.walking:
        return '🚶';
      case ActivityType.airplane:
        return '✈️';
      case ActivityType.beefMeal:
        return '🥩';
      case ActivityType.porkMeal:
        return '🍖';
      case ActivityType.chickenMeal:
        return '🍗';
      case ActivityType.vegetarianMeal:
        return '🥗';
      case ActivityType.veganMeal:
        return '🌱';
      case ActivityType.seafoodMeal:
        return '🦐';
      case ActivityType.electricity:
        return '💡';
      case ActivityType.water:
        return '💧';
      case ActivityType.wasteLandfill:
        return '🗑️';
      case ActivityType.wasteRecycled:
        return '♻️';
    }
  }

  String get factorKey {
    switch (this) {
      case ActivityType.motorcycle:
        return 'motorcycle';
      case ActivityType.carGasoline:
        return 'car_gasoline';
      case ActivityType.carElectric:
        return 'car_electric';
      case ActivityType.bus:
        return 'bus';
      case ActivityType.bicycle:
        return 'bicycle';
      case ActivityType.walking:
        return 'walking';
      case ActivityType.airplane:
        return 'airplane';
      case ActivityType.beefMeal:
        return 'beef_meal';
      case ActivityType.porkMeal:
        return 'pork_meal';
      case ActivityType.chickenMeal:
        return 'chicken_meal';
      case ActivityType.vegetarianMeal:
        return 'vegetarian_meal';
      case ActivityType.veganMeal:
        return 'vegan_meal';
      case ActivityType.seafoodMeal:
        return 'seafood_meal';
      case ActivityType.electricity:
        return 'electricity';
      case ActivityType.water:
        return 'water';
      case ActivityType.wasteLandfill:
        return 'waste_landfill';
      case ActivityType.wasteRecycled:
        return 'waste_recycled';
    }
  }

  ActivityCategory get category {
    switch (this) {
      case ActivityType.motorcycle:
      case ActivityType.carGasoline:
      case ActivityType.carElectric:
      case ActivityType.bus:
      case ActivityType.bicycle:
      case ActivityType.walking:
      case ActivityType.airplane:
        return ActivityCategory.transportation;
      case ActivityType.beefMeal:
      case ActivityType.porkMeal:
      case ActivityType.chickenMeal:
      case ActivityType.vegetarianMeal:
      case ActivityType.veganMeal:
      case ActivityType.seafoodMeal:
        return ActivityCategory.food;
      case ActivityType.electricity:
        return ActivityCategory.energy;
      case ActivityType.water:
        return ActivityCategory.water;
      case ActivityType.wasteLandfill:
      case ActivityType.wasteRecycled:
        return ActivityCategory.waste;
    }
  }
}

extension ActivityCategoryExtension on ActivityCategory {
  String get displayName {
    switch (this) {
      case ActivityCategory.transportation:
        return 'Di chuyển';
      case ActivityCategory.food:
        return 'Ăn uống';
      case ActivityCategory.energy:
        return 'Năng lượng';
      case ActivityCategory.water:
        return 'Nước';
      case ActivityCategory.waste:
        return 'Rác thải';
    }
  }

  String get icon {
    switch (this) {
      case ActivityCategory.transportation:
        return '🚗';
      case ActivityCategory.food:
        return '🍽️';
      case ActivityCategory.energy:
        return '⚡';
      case ActivityCategory.water:
        return '💧';
      case ActivityCategory.waste:
        return '♻️';
    }
  }
}

class ActivityModel {
  final String id;
  final String userId;
  final ActivityType type;
  final double quantity;
  final double carbonKg;
  final String? note;
  final String? imageUrl;
  final DateTime date;
  final DateTime createdAt;

  const ActivityModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.quantity,
    required this.carbonKg,
    this.note,
    this.imageUrl,
    required this.date,
    required this.createdAt,
  });

  ActivityCategory get category => type.category;

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => ActivityType.motorcycle,
      ),
      quantity: (data['quantity'] ?? 0).toDouble(),
      carbonKg: (data['carbonKg'] ?? 0).toDouble(),
      note: data['note'],
      imageUrl: data['imageUrl'],
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'type': type.name,
      'quantity': quantity,
      'carbonKg': carbonKg,
      'note': note,
      'imageUrl': imageUrl,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
