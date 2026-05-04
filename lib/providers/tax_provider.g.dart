// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tax_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tax)
final taxProvider = TaxProvider._();

final class TaxProvider extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  TaxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taxProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taxHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return tax(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$taxHash() => r'6d8fc484181ac51597f160a72aec30ff77a6646c';
