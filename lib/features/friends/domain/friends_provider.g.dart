// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$friendsApiHash() => r'e39aa7fd6970edfba80c657b4e08cadb0bc3ea81';

/// See also [friendsApi].
@ProviderFor(friendsApi)
final friendsApiProvider = AutoDisposeProvider<FriendsApi>.internal(
  friendsApi,
  name: r'friendsApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$friendsApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FriendsApiRef = AutoDisposeProviderRef<FriendsApi>;
String _$friendsNotifierHash() => r'20098cf0dfcaef1460b6b0bdb483a94c533121cd';

/// See also [FriendsNotifier].
@ProviderFor(FriendsNotifier)
final friendsNotifierProvider =
    AutoDisposeNotifierProvider<FriendsNotifier, FriendsState>.internal(
      FriendsNotifier.new,
      name: r'friendsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$friendsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FriendsNotifier = AutoDisposeNotifier<FriendsState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
