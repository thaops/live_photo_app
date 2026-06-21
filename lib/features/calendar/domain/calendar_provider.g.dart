// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$calendarApiHash() => r'33df358b95d3b67cf9dd95e5183e6ff6f0706f34';

/// See also [calendarApi].
@ProviderFor(calendarApi)
final calendarApiProvider = AutoDisposeProvider<CalendarApi>.internal(
  calendarApi,
  name: r'calendarApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$calendarApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CalendarApiRef = AutoDisposeProviderRef<CalendarApi>;
String _$calendarNotifierHash() => r'5de5747e2923ebd507d4e050b18ccb8dea1467b5';

/// See also [CalendarNotifier].
@ProviderFor(CalendarNotifier)
final calendarNotifierProvider =
    AutoDisposeNotifierProvider<CalendarNotifier, CalendarState>.internal(
      CalendarNotifier.new,
      name: r'calendarNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$calendarNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CalendarNotifier = AutoDisposeNotifier<CalendarState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
