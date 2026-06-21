import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../feed/domain/feed_model.dart';
import '../data/calendar_api.dart';

part 'calendar_provider.g.dart';

@riverpod
CalendarApi calendarApi(Ref ref) => CalendarApi(ref.watch(dioProvider));

class CalendarState {
  const CalendarState({
    required this.year,
    required this.month,
    this.data = const {},
    this.loading = false,
    this.error,
  });
  final int year;
  final int month;
  final Map<String, List<LivingPhoto>> data;
  final bool loading;
  final String? error;

  CalendarState copyWith({
    int? year,
    int? month,
    Map<String, List<LivingPhoto>>? data,
    bool? loading,
    String? error,
  }) {
    return CalendarState(
      year: year ?? this.year,
      month: month ?? this.month,
      data: data ?? this.data,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

@riverpod
class CalendarNotifier extends _$CalendarNotifier {
  @override
  CalendarState build() {
    final now = DateTime.now();
    final initialState = CalendarState(year: now.year, month: now.month, loading: true);
    Future.microtask(() => _load(initialState.year, initialState.month));
    return initialState;
  }

  Future<void> _load(int year, int month) async {
    state = CalendarState(year: year, month: month, loading: true);
    try {
      final data = await ref.read(calendarApiProvider).getCalendar(year: year, month: month);
      state = CalendarState(year: year, month: month, data: data);
    } on Exception catch (e) {
      state = CalendarState(year: year, month: month, error: e.toString());
    }
  }

  void prevMonth() {
    final d = DateTime(state.year, state.month - 1);
    _load(d.year, d.month);
  }

  void nextMonth() {
    final d = DateTime(state.year, state.month + 1);
    _load(d.year, d.month);
  }
}
