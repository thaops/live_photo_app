import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/domain/auth_provider.dart';
import '../data/profile_api.dart';

part 'edit_profile_screen.g.dart';

@riverpod
ProfileApi profileApi(Ref ref) => ProfileApi(ref.watch(dioProvider));

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _nameCtrl = TextEditingController(text: ref.read(authNotifierProvider).user?.displayName);
  late final _bioCtrl = TextEditingController(text: ref.read(authNotifierProvider).user?.bio);
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final updated = await ref.read(profileApiProvider).updateProfile(
            displayName: _nameCtrl.text.trim(),
            bio: _bioCtrl.text.trim(),
          );
      ref.read(authNotifierProvider.notifier).updateUser(updated);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa hồ sơ')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tên hiển thị', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Tên hiển thị')),
            const SizedBox(height: 16),
            const Text('Bio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextField(controller: _bioCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Giới thiệu bản thân...')),
            const SizedBox(height: 32),
            PrimaryButton(label: 'Lưu', onPressed: _save, loading: _loading),
          ],
        ),
      ),
    );
  }
}
