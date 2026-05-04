
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tip_percentage.g.dart';



@riverpod
class TipPercentage extends _$TipPercentage {
  @override
  double build (){
    return 0.0;
  }

  void set(double value){
    state = value;
  }
}