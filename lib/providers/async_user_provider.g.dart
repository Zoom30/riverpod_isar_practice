// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'async_user_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getUserName)
final getUserNameProvider = GetUserNameProvider._();

final class GetUserNameProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  GetUserNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getUserNameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getUserNameHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return getUserName(ref);
  }
}

String _$getUserNameHash() => r'6385054c5bc93302db7e5e922f6d39251f3bb0c4';
