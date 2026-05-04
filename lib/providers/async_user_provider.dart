import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'async_user_provider.g.dart';

@riverpod
Future<List<String>> getUserName(Ref ref) async {
  await Future.delayed(const Duration(seconds: 2));
  return ['Dani', 'Seyeong'];
}