import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fetch_food_provider.g.dart';

@riverpod
Future<List<String>> getFoods(Ref ref) async {
  return ['hummus', 'bread'];
}