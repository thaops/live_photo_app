import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../auth/domain/auth_model.dart';

part 'user_profile_screen.g.dart';

@riverpod
Future<UserModel> userByUsername(Ref ref, String username) async {
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>('/users/$username');
  final data = res.data!['data'] as Map<String, dynamic>;
  return UserModel.fromJson(data);
}

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.username});
  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userByUsernameProvider(username));

    return Scaffold(
      appBar: AppBar(title: Text('@$username')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Không tải được profile: $e')),
        data: (user) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              AvatarWidget(url: user.avatarUrl, displayName: user.displayName, radius: 44),
              const SizedBox(height: 12),
              Text(user.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('@${user.username}', style: const TextStyle(color: AppColors.onSurfaceMuted)),
              if (user.bio != null && user.bio!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(user.bio!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.onSurfaceMuted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
