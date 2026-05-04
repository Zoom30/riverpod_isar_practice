// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fetch_food_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getFoods)
final getFoodsProvider = GetFoodsProvider._();

final class GetFoodsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  GetFoodsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getFoodsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getFoodsHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return getFoods(ref);
  }
}

String _$getFoodsHash() => r'47cdf71e91cc36dcce3a470e8e2d7a5db9d36074';
