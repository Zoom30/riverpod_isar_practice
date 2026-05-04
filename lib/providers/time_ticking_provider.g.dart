// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_ticking_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tickingTime)
final tickingTimeProvider = TickingTimeProvider._();

final class TickingTimeProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime>, DateTime, Stream<DateTime>>
    with $FutureModifier<DateTime>, $StreamProvider<DateTime> {
  TickingTimeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tickingTimeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tickingTimeHash();

  @$internal
  @override
  $StreamProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime> create(Ref ref) {
    return tickingTime(ref);
  }
}

String _$tickingTimeHash() => r'fb87e72133b43f7570095f1dec7d302d6a19074b';
