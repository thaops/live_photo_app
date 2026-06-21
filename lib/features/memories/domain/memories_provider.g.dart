// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$memoriesApiHash() => r'6c254e33d006417dbf628e25d9d099bcb29344c5';

/// See also [memoriesApi].
@ProviderFor(memoriesApi)
final memoriesApiProvider = AutoDisposeProvider<MemoriesApi>.internal(
  memoriesApi,
  name: r'memoriesApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$memoriesApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MemoriesApiRef = AutoDisposeProviderRef<MemoriesApi>;
String _$memoriesNotifierHash() => r'06279547856f821cd12b9cf4422380a3e4822f3c';

/// See also [MemoriesNotifier].
@ProviderFor(MemoriesNotifier)
final memoriesNotifierProvider =
    AutoDisposeNotifierProvider<MemoriesNotifier, MemoriesState>.internal(
      MemoriesNotifier.new,
      name: r'memoriesNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$memoriesNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$MemoriesNotifier = AutoDisposeNotifier<MemoriesState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
