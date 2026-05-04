import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_isar_practice/providers/tip_percentage.dart';


class TipPercentageScreen extends ConsumerStatefulWidget {
  const TipPercentageScreen({super.key});

  @override
  ConsumerState<TipPercentageScreen> createState() =>
      _TipPercentageScreenState();
}



class _TipPercentageScreenState extends ConsumerState<TipPercentageScreen> {
  late double _currentSliderPrimaryValue = 0.0;

  @override
  Widget build(BuildContext context) {
    // double tip = ref.watch(tipPercentageProvider);

    double _currentSliderSecondaryValue = ref.watch(tipPercentageProvider);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Slider(
          value: _currentSliderPrimaryValue,
          secondaryTrackValue: _currentSliderSecondaryValue,
          label: _currentSliderPrimaryValue.round().toString(),
          onChanged: (double value) {
            setState(() {
              _currentSliderPrimaryValue = value;
            });
          },
        ),
        Slider(
          value: _currentSliderSecondaryValue,
          label: _currentSliderSecondaryValue.round().toString(),
          onChanged: (double value) {
            ref.read(tipPercentageProvider.notifier).set(value);
          },
        ),
      ],
    );
  }
}











