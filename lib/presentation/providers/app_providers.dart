import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ecotrack/data/repositories/auth_repository.dart';
import 'package:ecotrack/data/repositories/activity_repository.dart';
import 'package:ecotrack/data/models/user_model.dart';
import 'package:ecotrack/data/models/activity_model.dart';
import 'package:ecotrack/data/models/leaderboard_model.dart';
import 'package:ecotrack/data/datasources/gemini_service.dart';
import 'package:ecotrack/data/datasources/weather_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final activityRepositoryProvider = Provider<ActivityRepository>((ref) => ActivityRepository());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (User? u) async {
      if (u == null) return null;
      return ref.read(authRepositoryProvider).getUserData(u.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

final activitiesProvider = StreamProvider<List<ActivityModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (User? u) {
      if (u == null) return const Stream<List<ActivityModel>>.empty();
      return ref.read(activityRepositoryProvider).getUserActivities(u.uid);
    },
    loading: () => const Stream<List<ActivityModel>>.empty(),
    error: (_, __) => const Stream<List<ActivityModel>>.empty(),
  );
});

final todayCarbonProvider = FutureProvider<double>((ref) async {
  final u = ref.watch(authStateProvider).asData?.value;
  if (u == null) return 0.0;
  return ref.read(activityRepositoryProvider).getTodayCarbon(u.uid);
});

final weeklyDataProvider = FutureProvider<Map<String, double>>((ref) async {
  final u = ref.watch(authStateProvider).asData?.value;
  if (u == null) return <String, double>{};
  return ref.read(activityRepositoryProvider).getWeeklyData(u.uid);
});

final monthlyDataProvider = FutureProvider<Map<String, double>>((ref) async {
  final u = ref.watch(authStateProvider).asData?.value;
  if (u == null) return <String, double>{};
  return ref.read(activityRepositoryProvider).getMonthlyData(u.uid);
});

final categoryBreakdownProvider = FutureProvider<Map<ActivityCategory, double>>((ref) async {
  final u = ref.watch(authStateProvider).asData?.value;
  if (u == null) return <ActivityCategory, double>{};
  return ref.read(activityRepositoryProvider).getCategoryBreakdown(u.uid);
});

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 500));
  return LeaderboardEntry.getMockData();
});

final greenTipsProvider = Provider<List<GreenTip>>((ref) => GreenTip.getDefaultTips());

final aiTipsProvider = FutureProvider<String>((ref) async {
  final double carbon = await ref.watch(todayCarbonProvider.future);
  final Map<ActivityCategory, double> breakdown = await ref.watch(categoryBreakdownProvider.future);
  return GeminiService.getGreenTips(todayCarbon: carbon, categoryBreakdown: breakdown);
});

final weatherProvider = FutureProvider<WeatherData>((ref) async => WeatherService.getWeather());

class AddActivityNotifier extends StateNotifier<AsyncValue<void>> {
  final ActivityRepository _repo;
  final String _userId;

  AddActivityNotifier(this._repo, this._userId) : super(const AsyncValue.data(null));

  Future<void> addActivity({required ActivityType type, required double quantity, String? note}) async {
    state = const AsyncValue.loading();
    try {
      await _repo.addActivity(userId: _userId, type: type, quantity: quantity, note: note);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final addActivityProvider = StateNotifierProvider<AddActivityNotifier, AsyncValue<void>>((ref) {
  final uid = ref.watch(authStateProvider).asData?.value?.uid ?? '';
  return AddActivityNotifier(ref.read(activityRepositoryProvider), uid);
});
