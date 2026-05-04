import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'time_ticking_provider.g.dart';

@riverpod
Stream<DateTime> tickingTime(Ref ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
}