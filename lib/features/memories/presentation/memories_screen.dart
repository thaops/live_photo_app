import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../domain/memories_provider.dart';

class MemoriesScreen extends ConsumerWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(memoriesNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Memories')),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? ErrorView(message: state.error!, onRetry: () => ref.invalidate(memoriesNotifierProvider))
              : state.memories.isEmpty
                  ? const Center(child: Text('Chưa có memory nào', style: TextStyle(color: AppColors.onSurfaceMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: state.memories.length,
                      itemBuilder: (_, i) {
                        final m = state.memories[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          color: AppColors.surfaceVariant,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              DateFormat('dd/MM/yyyy').format(m.date),
                              style: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13),
                            ),
                            trailing: Text(
                              '${m.memberIds.length} thành viên',
                              style: const TextStyle(color: AppColors.secondary, fontSize: 13),
                            ),
                            onTap: () => context.push('/memories/${m.id}'),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    var date = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tạo Memory', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              const Text('Tên', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Tên memory...')),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (titleCtrl.text.isEmpty) return;
                  await ref.read(memoriesNotifierProvider.notifier).create(titleCtrl.text, date);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Tạo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
