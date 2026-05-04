// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tip_percentage.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TipPercentage)
final tipPercentageProvider = TipPercentageProvider._();

final class TipPercentageProvider
    extends $NotifierProvider<TipPercentage, double> {
  TipPercentageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tipPercentageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tipPercentageHash();

  @$internal
  @override
  TipPercentage create() => TipPercentage();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$tipPercentageHash() => r'53b2584364be38ac6c82a00abd7e72a83a2f24ad';

abstract class _$TipPercentage extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
