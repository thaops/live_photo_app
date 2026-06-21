// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$feedApiHash() => r'1950d2a1adc861e2a9dd48611b7282b990bf9df6';

/// See also [feedApi].
@ProviderFor(feedApi)
final feedApiProvider = AutoDisposeProvider<FeedApi>.internal(
  feedApi,
  name: r'feedApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$feedApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FeedApiRef = AutoDisposeProviderRef<FeedApi>;
String _$selectedFriendFilterHash() =>
    r'53f6adfc8704d01426c5307642c56cf4dcc56a24';

/// See also [SelectedFriendFilter].
@ProviderFor(SelectedFriendFilter)
final selectedFriendFilterProvider =
    AutoDisposeNotifierProvider<SelectedFriendFilter, String?>.internal(
      SelectedFriendFilter.new,
      name: r'selectedFriendFilterProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedFriendFilterHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedFriendFilter = AutoDisposeNotifier<String?>;
String _$feedNotifierHash() => r'9be4a47de50e0cc8265bce0a19bbb4096b5ad0a7';

/// See also [FeedNotifier].
@ProviderFor(FeedNotifier)
final feedNotifierProvider =
    AutoDisposeNotifierProvider<FeedNotifier, FeedState>.internal(
      FeedNotifier.new,
      name: r'feedNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$feedNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FeedNotifier = AutoDisposeNotifier<FeedState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
