import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/living_frame_player.dart';
import '../../feed/domain/feed_model.dart';
import '../data/memories_api.dart';
import '../domain/memory_model.dart';

part 'memory_detail_screen.g.dart';

@riverpod
MemoriesApi memoryDetailApi(Ref ref) => MemoriesApi(ref.watch(dioProvider));

@riverpod
Future<Map<String, dynamic>> memoryDetail(Ref ref, String id) =>
    ref.watch(memoryDetailApiProvider).getMemoryDetail(id);

class MemoryDetailScreen extends ConsumerWidget {
  const MemoryDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(memoryDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Memory')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (data) {
          final memory = MemoryModel.fromJson(data['memory'] as Map<String, dynamic>);
          final photos = (data['photos'] as List)
              .map((e) => LivingPhoto.fromJson(e as Map<String, dynamic>))
              .toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(memory.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: memory.members
                              .map((m) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: AvatarWidget(url: m.avatarUrl, displayName: m.displayName, radius: 18),
                                  ))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 9 / 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => LivingFramePlayer(
                      photoId: photos[i].id,
                      frames: photos[i].frames,
                      durationMs: photos[i].durationMs,
                      audioUrl: photos[i].audioUrl,
                      autoPlay: false,
                    ),
                    childCount: photos.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }
}
