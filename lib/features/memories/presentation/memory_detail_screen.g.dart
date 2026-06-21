// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_detail_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$memoryDetailApiHash() => r'31a6a7c71a52133c4d82d35121f36c714661247e';

/// See also [memoryDetailApi].
@ProviderFor(memoryDetailApi)
final memoryDetailApiProvider = AutoDisposeProvider<MemoriesApi>.internal(
  memoryDetailApi,
  name: r'memoryDetailApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$memoryDetailApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MemoryDetailApiRef = AutoDisposeProviderRef<MemoriesApi>;
String _$memoryDetailHash() => r'4f28d0e927106eeb25347c324c96127c2ab573db';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [memoryDetail].
@ProviderFor(memoryDetail)
const memoryDetailProvider = MemoryDetailFamily();

/// See also [memoryDetail].
class MemoryDetailFamily extends Family<AsyncValue<Map<String, dynamic>>> {
  /// See also [memoryDetail].
  const MemoryDetailFamily();

  /// See also [memoryDetail].
  MemoryDetailProvider call(String id) {
    return MemoryDetailProvider(id);
  }

  @override
  MemoryDetailProvider getProviderOverride(
    covariant MemoryDetailProvider provider,
  ) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'memoryDetailProvider';
}

/// See also [memoryDetail].
class MemoryDetailProvider
    extends AutoDisposeFutureProvider<Map<String, dynamic>> {
  /// See also [memoryDetail].
  MemoryDetailProvider(String id)
    : this._internal(
        (ref) => memoryDetail(ref as MemoryDetailRef, id),
        from: memoryDetailProvider,
        name: r'memoryDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$memoryDetailHash,
        dependencies: MemoryDetailFamily._dependencies,
        allTransitiveDependencies:
            MemoryDetailFamily._allTransitiveDependencies,
        id: id,
      );

  MemoryDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    FutureOr<Map<String, dynamic>> Function(MemoryDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MemoryDetailProvider._internal(
        (ref) => create(ref as MemoryDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Map<String, dynamic>> createElement() {
    return _MemoryDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MemoryDetailProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MemoryDetailRef on AutoDisposeFutureProviderRef<Map<String, dynamic>> {
  /// The parameter `id` of this provider.
  String get id;
}

class _MemoryDetailProviderElement
    extends AutoDisposeFutureProviderElement<Map<String, dynamic>>
    with MemoryDetailRef {
  _MemoryDetailProviderElement(super.provider);

  @override
  String get id => (origin as MemoryDetailProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
