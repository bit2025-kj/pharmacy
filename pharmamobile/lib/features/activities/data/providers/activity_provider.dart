import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import '../repositories/activity_repository.dart';

class ActivityState {
  final List<ActivityModel> activities;
  final bool isLoading;
  final String? error;

  const ActivityState({
    this.activities = const [],
    this.isLoading = false,
    this.error,
  });

  ActivityState copyWith({
    List<ActivityModel>? activities,
    bool? isLoading,
    String? error,
  }) {
    return ActivityState(
      activities: activities ?? this.activities,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityRepository _repo;

  ActivityNotifier(this._repo) : super(const ActivityState()) {
    load();
  }

  Future<void> load({String? userId, String? action}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _repo.getActivities(userId: userId, action: action);
      state = state.copyWith(activities: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final activityProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  return ActivityNotifier(ref.read(activityRepositoryProvider));
});
