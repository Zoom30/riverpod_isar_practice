// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_total_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(totalPrice)
final totalPriceProvider = TotalPriceProvider._();

final class TotalPriceProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  TotalPriceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalPriceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalPriceHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return totalPrice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$totalPriceHash() => r'6ff0e377fd0926a9193fdfcfe6687679fcaa907b';
