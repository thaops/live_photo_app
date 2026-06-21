import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/error_view.dart';
import '../../auth/domain/auth_model.dart';
import '../domain/friends_provider.dart';

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 2, vsync: this);
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(friendsNotifierProvider);
    final notifier = ref.read(friendsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Bạn bè')),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: ErrorView(
                message: state.error!,
                onRetry: () => ref.invalidate(friendsNotifierProvider),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: notifier.search,
              decoration: const InputDecoration(
                hintText: 'Tìm kiếm người dùng...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          if (state.searchResults.isNotEmpty) ...[
            const SizedBox(height: 8),
            Expanded(child: _SearchResults(users: state.searchResults, onAdd: notifier.sendRequest)),
          ] else ...[
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.onSurfaceMuted,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Bạn bè (${state.friends.length})'),
                Tab(text: 'Lời mời (${state.requests.length})'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _FriendList(friends: state.friends, onRemove: notifier.remove),
                  _RequestList(requests: state.requests, onAccept: notifier.accept),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.users, required this.onAdd});
  final List<UserModel> users;
  final Future<void> Function(String username) onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (_, i) {
        final u = users[i];
        return ListTile(
          leading: AvatarWidget(url: u.avatarUrl, displayName: u.displayName),
          title: Text(u.displayName),
          subtitle: Text('@${u.username}'),
          trailing: IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => onAdd(u.username),
            color: AppColors.primary,
          ),
        );
      },
    );
  }
}

class _FriendList extends StatelessWidget {
  const _FriendList({required this.friends, required this.onRemove});
  final List<Map<String, dynamic>> friends;
  final Future<void> Function(String id) onRemove;

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) {
      return const Center(child: Text('Chưa có bạn bè', style: TextStyle(color: AppColors.onSurfaceMuted)));
    }
    return ListView.builder(
      itemCount: friends.length,
      itemBuilder: (_, i) {
        final f = friends[i];
        final user = UserModel.fromJson(f['receiver'] as Map<String, dynamic>? ?? f['requester'] as Map<String, dynamic>);
        return ListTile(
          leading: AvatarWidget(url: user.avatarUrl, displayName: user.displayName),
          title: Text(user.displayName),
          subtitle: Text('@${user.username}'),
          trailing: TextButton(
            onPressed: () => onRemove(f['_id'] as String),
            child: const Text('Huỷ kết bạn', style: TextStyle(color: AppColors.error)),
          ),
        );
      },
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({required this.requests, required this.onAccept});
  final List<Map<String, dynamic>> requests;
  final Future<void> Function(String id) onAccept;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const Center(child: Text('Không có lời mời nào', style: TextStyle(color: AppColors.onSurfaceMuted)));
    }
    return ListView.builder(
      itemCount: requests.length,
      itemBuilder: (_, i) {
        final r = requests[i];
        final user = UserModel.fromJson(r['requester'] as Map<String, dynamic>);
        return ListTile(
          leading: AvatarWidget(url: user.avatarUrl, displayName: user.displayName),
          title: Text(user.displayName),
          subtitle: Text('@${user.username}'),
          trailing: ElevatedButton(
            onPressed: () => onAccept(r['_id'] as String),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Chấp nhận'),
          ),
        );
      },
    );
  }
}
