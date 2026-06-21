// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$captureApiHash() => r'817f3fcc3a32e0e086ab9cd36fdcf7b9e87c7735';

/// See also [captureApi].
@ProviderFor(captureApi)
final captureApiProvider = AutoDisposeProvider<CaptureApi>.internal(
  captureApi,
  name: r'captureApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$captureApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CaptureApiRef = AutoDisposeProviderRef<CaptureApi>;
String _$captureNotifierHash() => r'4922e8b87fc11ebdfdb00609ace9e743ee18fa6a';

/// See also [CaptureNotifier].
@ProviderFor(CaptureNotifier)
final captureNotifierProvider =
    NotifierProvider<CaptureNotifier, CaptureState>.internal(
      CaptureNotifier.new,
      name: r'captureNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$captureNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CaptureNotifier = Notifier<CaptureState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
