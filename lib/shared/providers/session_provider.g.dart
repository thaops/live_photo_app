// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sessionPlayedHash() => r'7f9504876067431778b5072c0dd207b0eb12fe75';

/// Tracks which photo IDs have auto-played in this session.
/// keepAlive = true so it survives widget rebuilds.
///
/// Copied from [SessionPlayed].
@ProviderFor(SessionPlayed)
final sessionPlayedProvider =
    NotifierProvider<SessionPlayed, Set<String>>.internal(
      SessionPlayed.new,
      name: r'sessionPlayedProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$sessionPlayedHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SessionPlayed = Notifier<Set<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
