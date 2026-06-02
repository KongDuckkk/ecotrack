import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/activity_repository.dart';
import '../data/models/user_model.dart';
import '../data/models/activity_model.dart';
import '../data/models/leaderboard_model.dart';
import '../data/datasources/gemini_service.dart';
import '../data/datasources/weather_service.dart';

// ─── Repositories ─────────────────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final activityRepositoryProvider = Provider<ActivityRepository>((ref) => ActivityRepository());

// ─── Auth ─────────────────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return ref.read(authRepositoryProvider).getUserData(user.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ─── Activities ───────────────────────────────────────────────────────────────
final activitiesProvider = StreamProvider<List<ActivityModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return ref.read(activityRepositoryProvider).getUserActivities(user.uid);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

final todayCarbonProvider = FutureProvider<double>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.asData?.value;
  if (user == null) return 0.0;
  return ref.read(activityRepositoryProvider).getTodayCarbon(user.uid);
});

final weeklyDataProvider = FutureProvider<Map<String, double>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.asData?.value;
  if (user == null) return {};
  return ref.read(activityRepositoryProvider).getWeeklyData(user.uid);
});

final monthlyDataProvider = FutureProvider<Map<String, double>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.asData?.value;
  if (user == null) return {};
  return ref.read(activityRepositoryProvider).getMonthlyData(user.uid);
});

final categoryBreakdownProvider =
    FutureProvider<Map<ActivityCategory, double>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.asData?.value;
  if (user == null) return {};
  return ref.read(activityRepositoryProvider).getCategoryBreakdown(user.uid);
});

// ─── Leaderboard ──────────────────────────────────────────────────────────────
final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return LeaderboardEntry.getMockData();
});

// ─── Tips & AI ────────────────────────────────────────────────────────────────
final greenTipsProvider = Provider<List<GreenTip>>((ref) => GreenTip.getDefaultTips());

final aiTipsProvider = FutureProvider<String>((ref) async {
  final todayCarbon = await ref.watch(todayCarbonProvider.future);
  final categoryBreakdown = await ref.watch(categoryBreakdownProvider.future);
  return GeminiService.getGreenTips(
    todayCarbon: todayCarbon,
    categoryBreakdown: categoryBreakdown,
  );
});

// ─── Weather ──────────────────────────────────────────────────────────────────
final weatherProvider = FutureProvider<WeatherData>((ref) async {
  return WeatherService.getWeather();
});

// ─── Add Activity ─────────────────────────────────────────────────────────────
class AddActivityNotifier extends StateNotifier<AsyncValue<void>> {
  final ActivityRepository _repo;
  final String _userId;

  AddActivityNotifier(this._repo, this._userId) : super(const AsyncValue.data(null));

  Future<void> addActivity({
    required ActivityType type,
    required double quantity,
    String? note,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.addActivity(userId: _userId, type: type, quantity: quantity, note: note);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final addActivityProvider =
    StateNotifierProvider<AddActivityNotifier, AsyncValue<void>>((ref) {
  final authState = ref.watch(authStateProvider);
  final userId = authState.asData?.value?.uid ?? '';
  return AddActivityNotifier(ref.read(activityRepositoryProvider), userId);
});
