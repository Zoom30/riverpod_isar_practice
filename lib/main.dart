import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_isar_practice/providers/async_user_provider.dart';
import 'package:riverpod_isar_practice/providers/fetch_food_provider.dart';
import 'package:riverpod_isar_practice/providers/tax_provider.dart';
import 'package:riverpod_isar_practice/providers/time_ticking_provider.dart';
import 'package:riverpod_isar_practice/screens/counter_screen.dart';
import 'package:riverpod_isar_practice/screens/greeting_screen.dart';
import 'package:riverpod_isar_practice/screens/tip_percentage_screen.dart';
import 'package:riverpod_isar_practice/screens/todo_screen.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tax = ref.watch(taxProvider);
    final listOfFoods = ref.watch(getFoodsProvider);
    final users = ref.watch(getUserNameProvider);
    final time = ref.watch(tickingTimeProvider);
    return MaterialApp(
      home: Scaffold(
        body: Column(
          mainAxisAlignment: .center,
          children: [
            // Center(child: GreetingScreen()),
            // Center(child: Text('$tax%')),
            // CounterScreen(),
            // TipPercentageScreen()
            // listOfFoods.when(
            //     data: (items) => ListView(children: items.map((i) => ListTile(title: Text(i))).toList()),
            //     error: error,
            //     loading: loading)
            // users.when(
            //     data: (users) => ListView(children: users.map((user) => ListTile(title: Text(user))).toList()),
            //     error: error,
            //     loading: loading)
            time.when(
              data: (date) => Center(child: Text(date.toLocal().toIso8601String())),
              error: (e, _) => Center(child: Text('some error')),
              loading: () => Center(child: Text('loading')),
            ),
          ],
        ),
      ),
    );
  }
}
