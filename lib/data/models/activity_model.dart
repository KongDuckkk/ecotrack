import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityCategory { transportation, food, energy, water, waste }

enum ActivityType {
  motorcycle, carGasoline, carElectric, bus, bicycle, walking, airplane,
  beefMeal, porkMeal, chickenMeal, vegetarianMeal, veganMeal, seafoodMeal,
  electricity, water, wasteLandfill, wasteRecycled,
}

extension ActivityTypeX on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.motorcycle: return 'Xe may';
      case ActivityType.carGasoline: return 'O to (xang)';
      case ActivityType.carElectric: return 'O to dien';
      case ActivityType.bus: return 'Xe buyt';
      case ActivityType.bicycle: return 'Xe dap';
      case ActivityType.walking: return 'Di bo';
      case ActivityType.airplane: return 'May bay';
      case ActivityType.beefMeal: return 'An thit bo';
      case ActivityType.porkMeal: return 'An thit lon';
      case ActivityType.chickenMeal: return 'An thit ga';
      case ActivityType.vegetarianMeal: return 'An chay';
      case ActivityType.veganMeal: return 'An thuan chay';
      case ActivityType.seafoodMeal: return 'An hai san';
      case ActivityType.electricity: return 'Dung dien';
      case ActivityType.water: return 'Dung nuoc';
      case ActivityType.wasteLandfill: return 'Rac thai';
      case ActivityType.wasteRecycled: return 'Rac tai che';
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
        return 'bua';
      case ActivityType.electricity: return 'kWh';
      case ActivityType.water: return 'm3';
      case ActivityType.wasteLandfill:
      case ActivityType.wasteRecycled: return 'kg';
    }
  }

  String get icon {
    switch (this) {
      case ActivityType.motorcycle: return '🛵';
      case ActivityType.carGasoline: return '🚗';
      case ActivityType.carElectric: return '⚡';
      case ActivityType.bus: return '🚌';
      case ActivityType.bicycle: return '🚲';
      case ActivityType.walking: return '🚶';
      case ActivityType.airplane: return '✈️';
      case ActivityType.beefMeal: return '🥩';
      case ActivityType.porkMeal: return '🍖';
      case ActivityType.chickenMeal: return '🍗';
      case ActivityType.vegetarianMeal: return '🥗';
      case ActivityType.veganMeal: return '🌱';
      case ActivityType.seafoodMeal: return '🦐';
      case ActivityType.electricity: return '💡';
      case ActivityType.water: return '💧';
      case ActivityType.wasteLandfill: return '🗑️';
      case ActivityType.wasteRecycled: return '♻️';
    }
  }

  String get factorKey {
    switch (this) {
      case ActivityType.motorcycle: return 'motorcycle';
      case ActivityType.carGasoline: return 'car_gasoline';
      case ActivityType.carElectric: return 'car_electric';
      case ActivityType.bus: return 'bus';
      case ActivityType.bicycle: return 'bicycle';
      case ActivityType.walking: return 'walking';
      case ActivityType.airplane: return 'airplane';
      case ActivityType.beefMeal: return 'beef_meal';
      case ActivityType.porkMeal: return 'pork_meal';
      case ActivityType.chickenMeal: return 'chicken_meal';
      case ActivityType.vegetarianMeal: return 'vegetarian_meal';
      case ActivityType.veganMeal: return 'vegan_meal';
      case ActivityType.seafoodMeal: return 'seafood_meal';
      case ActivityType.electricity: return 'electricity';
      case ActivityType.water: return 'water';
      case ActivityType.wasteLandfill: return 'waste_landfill';
      case ActivityType.wasteRecycled: return 'waste_recycled';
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
      case ActivityType.electricity: return ActivityCategory.energy;
      case ActivityType.water: return ActivityCategory.water;
      case ActivityType.wasteLandfill:
      case ActivityType.wasteRecycled: return ActivityCategory.waste;
    }
  }
}

extension ActivityCategoryX on ActivityCategory {
  String get displayName {
    switch (this) {
      case ActivityCategory.transportation: return 'Di chuyen';
      case ActivityCategory.food: return 'An uong';
      case ActivityCategory.energy: return 'Nang luong';
      case ActivityCategory.water: return 'Nuoc';
      case ActivityCategory.waste: return 'Rac thai';
    }
  }

  String get icon {
    switch (this) {
      case ActivityCategory.transportation: return '🚗';
      case ActivityCategory.food: return '🍽️';
      case ActivityCategory.energy: return '⚡';
      case ActivityCategory.water: return '💧';
      case ActivityCategory.waste: return '♻️';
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
    final d = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      userId: d['userId'] ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.name == d['type'],
        orElse: () => ActivityType.motorcycle,
      ),
      quantity: (d['quantity'] ?? 0).toDouble(),
      carbonKg: (d['carbonKg'] ?? 0).toDouble(),
      note: d['note'],
      imageUrl: d['imageUrl'],
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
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
