
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_isar_practice/providers/cart_provider.dart';

part 'cart_total_provider.g.dart';

@riverpod
double totalPrice(Ref ref){

  List<CartItem> cartItems = ref.watch(cartProvider);
  double total = 0;
  for (var cartItem in cartItems){
    total += cartItem.quantity;
  }
  return total;
}
