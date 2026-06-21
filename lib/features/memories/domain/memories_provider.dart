import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../data/memories_api.dart';
import '../domain/memory_model.dart';

part 'memories_provider.g.dart';

@riverpod
MemoriesApi memoriesApi(Ref ref) => MemoriesApi(ref.watch(dioProvider));

class MemoriesState {
  const MemoriesState({this.memories = const [], this.loading = false, this.error});
  final List<MemoryModel> memories;
  final bool loading;
  final String? error;
}

@riverpod
class MemoriesNotifier extends _$MemoriesNotifier {
  @override
  MemoriesState build() {
    Future.microtask(_load);
    return const MemoriesState(loading: true);
  }

  Future<void> _load() async {
    state = const MemoriesState(loading: true);
    try {
      final memories = await ref.read(memoriesApiProvider).getMyMemories();
      state = MemoriesState(memories: memories);
    } on Exception catch (e) {
      state = MemoriesState(error: e.toString());
    }
  }

  Future<void> create(String title, DateTime date) async {
    try {
      await ref.read(memoriesApiProvider).createMemory(title: title, date: date);
      await _load();
    } on Exception catch (e) {
      state = MemoriesState(memories: state.memories, error: e.toString());
    }
  }
}
