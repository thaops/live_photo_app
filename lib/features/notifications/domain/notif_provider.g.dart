// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notif_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$notifApiHash() => r'9f7c09fafa0eb8c03057cf8d634debde0901a681';

/// See also [notifApi].
@ProviderFor(notifApi)
final notifApiProvider = AutoDisposeProvider<NotifApi>.internal(
  notifApi,
  name: r'notifApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$notifApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef NotifApiRef = AutoDisposeProviderRef<NotifApi>;
String _$unreadCountHash() => r'81ceafa1f5d0e8aa6f6566a613f6be76782a8b3b';

/// See also [unreadCount].
@ProviderFor(unreadCount)
final unreadCountProvider = AutoDisposeFutureProvider<int>.internal(
  unreadCount,
  name: r'unreadCountProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$unreadCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UnreadCountRef = AutoDisposeFutureProviderRef<int>;
String _$notifNotifierHash() => r'42d497bdc995ae5aa2659c8ada32a74d8fbfb560';

/// See also [NotifNotifier].
@ProviderFor(NotifNotifier)
final notifNotifierProvider =
    AutoDisposeNotifierProvider<NotifNotifier, NotifState>.internal(
      NotifNotifier.new,
      name: r'notifNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notifNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NotifNotifier = AutoDisposeNotifier<NotifState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
