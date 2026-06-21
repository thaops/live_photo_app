import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../data/feed_api.dart';
import 'feed_model.dart';

part 'feed_provider.g.dart';

@riverpod
FeedApi feedApi(Ref ref) => FeedApi(ref.watch(dioProvider));

// Người bạn đang filter (null = tất cả)
@riverpod
class SelectedFriendFilter extends _$SelectedFriendFilter {
  @override
  String? build() => null;
  void select(String? id) => state = id;
}

class FeedState {
  const FeedState({
    this.items = const [],
    this.loading = false,
    this.loadingMore = false,
    this.nextCursor,
    this.error,
  });
  final List<LivingPhoto> items;
  final bool loading;
  final bool loadingMore;
  final String? nextCursor;
  final String? error;

  bool get hasMore => nextCursor != null;

  FeedState copyWith({
    List<LivingPhoto>? items,
    bool? loading,
    bool? loadingMore,
    String? nextCursor,
    String? error,
    bool clearCursor = false,
    bool clearError = false,
  }) =>
      FeedState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
        error: clearError ? null : (error ?? this.error),
      );
}

@riverpod
class FeedNotifier extends _$FeedNotifier {
  @override
  FeedState build() {
    Future.microtask(loadFeed);
    return const FeedState(loading: true);
  }

  Future<void> loadFeed() async {
    state = state.copyWith(loading: true, clearError: true, clearCursor: true);
    try {
      final res = await ref.read(feedApiProvider).getFeed();
      state = FeedState(items: res.items, nextCursor: res.nextCursor);
    } on Exception catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore) return;
    state = state.copyWith(loadingMore: true);
    try {
      final res = await ref.read(feedApiProvider).getFeed(cursor: state.nextCursor);
      state = state.copyWith(
        items: [...state.items, ...res.items],
        nextCursor: res.nextCursor,
        loadingMore: false,
        clearCursor: res.nextCursor == null,
      );
    } on Exception catch (e) {
      state = state.copyWith(loadingMore: false, error: e.toString());
    }
  }

  Future<void> toggleLike(String photoId) async {
    // Optimistic update
    final idx = state.items.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;

    final original = state.items[idx];
    final optimistic = original.copyWith(
      isLikedByMe: !original.isLikedByMe,
      likeCount: original.isLikedByMe
          ? (original.likeCount - 1).clamp(0, 999999)
          : original.likeCount + 1,
    );

    final updated = [...state.items];
    updated[idx] = optimistic;
    state = state.copyWith(items: updated);

    try {
      final result = await ref.read(feedApiProvider).toggleLike(photoId);
      final confirmed = original.copyWith(
        isLikedByMe: result.liked,
        likeCount: result.likeCount,
      );
      final confirmedList = [...state.items];
      final confirmedIdx = confirmedList.indexWhere((p) => p.id == photoId);
      if (confirmedIdx != -1) {
        confirmedList[confirmedIdx] = confirmed;
        state = state.copyWith(items: confirmedList);
      }
    } on Exception {
      // Revert
      final revertList = [...state.items];
      final revertIdx = revertList.indexWhere((p) => p.id == photoId);
      if (revertIdx != -1) {
        revertList[revertIdx] = original;
        state = state.copyWith(items: revertList);
      }
    }
  }

  void incrementCommentCount(String photoId) {
    final idx = state.items.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    final updated = [...state.items];
    updated[idx] = updated[idx].copyWith(commentCount: updated[idx].commentCount + 1);
    state = state.copyWith(items: updated);
  }
}
