import 'package:riverpod_annotation/riverpod_annotation.dart';


part 'cart_provider.g.dart';

class CartItem{
  String name;
  final double price;
  int quantity;

  CartItem(this.name, this.price, this.quantity);
}

@riverpod
class Cart extends _$Cart {
  @override
  List<CartItem> build(){
    return [];
  }
  void addItem(CartItem item){
    state = [...state, item];
  }
  void removeItem(String cartItemName){
    state = state.where((e) => e.name != cartItemName).toList();
  }
  void updateQuantity(){

  }
}





