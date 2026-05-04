

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tax_provider.g.dart';


@riverpod
double tax(Ref ref){
  return 2.5;
}