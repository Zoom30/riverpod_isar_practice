# Activity Answers

Solutions for each activity in GUIDE.md. Try each one yourself first!

---

## Activity 1 — Functional provider (tax rate)

```dart
// lib/providers/tax_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tax_provider.g.dart';

@riverpod
double taxRate(Ref ref) => 0.13;
```

```dart
// In a widget
class TaxScreen extends ConsumerWidget {
  const TaxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tax = ref.watch(taxRateProvider);
    return Text('Tax: ${(tax * 100).toStringAsFixed(0)}%');
  }
}
```

---

## Activity 2 — Class-based provider (tip slider)

```dart
// lib/providers/tip_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tip_provider.g.dart';

@riverpod
class TipPercentage extends _$TipPercentage {
  @override
  double build() => 0.15;

  void set(double value) => state = value;
}
```

```dart
// lib/screens/tip_screen.dart
class TipScreen extends ConsumerWidget {
  const TipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tip = ref.watch(tipPercentageProvider);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${(tip * 100).toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.headlineLarge),
        Slider(
          value: tip,
          min: 0,
          max: 0.30,
          divisions: 30,
          label: '${(tip * 100).toStringAsFixed(0)}%',
          onChanged: (v) => ref.read(tipPercentageProvider.notifier).set(v),
        ),
      ],
    );
  }
}
```

---

## Activity 3 — Cart with derived total

```dart
// lib/providers/cart_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cart_provider.g.dart';

class CartItem {
  final String name;
  final double price;
  final int quantity;
  CartItem(this.name, this.price, {this.quantity = 1});

  CartItem copyWith({String? name, double? price, int? quantity}) =>
      CartItem(name ?? this.name, price ?? this.price,
          quantity: quantity ?? this.quantity);
}

@riverpod
class Cart extends _$Cart {
  @override
  List<CartItem> build() => [];

  void addItem(String name, double price) {
    final idx = state.indexWhere((e) => e.name == name);
    if (idx >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == idx) state[i].copyWith(quantity: state[i].quantity + 1)
          else state[i],
      ];
    } else {
      state = [...state, CartItem(name, price)];
    }
  }

  void removeItem(String name) {
    state = state.where((e) => e.name != name).toList();
  }

  void updateQuantity(String name, int quantity) {
    if (quantity <= 0) return removeItem(name);
    state = [
      for (final item in state)
        if (item.name == name) item.copyWith(quantity: quantity) else item,
    ];
  }
}

// Derived total
@riverpod
double cartTotal(Ref ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.price * item.quantity);
}
```

---

## Activity 4 — Async provider (simulated API)

```dart
// lib/providers/items_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'items_provider.g.dart';

@riverpod
Future<List<String>> fetchItems(Ref ref) async {
  await Future.delayed(const Duration(seconds: 2));
  return ['Flutter', 'Dart', 'Riverpod', 'Isar', 'Material Design'];
}
```

```dart
// lib/screens/items_screen.dart
class ItemsScreen extends ConsumerWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(fetchItemsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (items) => ListView(
          children: items.map((i) => ListTile(title: Text(i))).toList(),
        ),
      ),
    );
  }
}
```

---

## Activity 5 — Stream provider (clock)

```dart
// lib/providers/clock_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock_provider.g.dart';

@riverpod
Stream<DateTime> clock(Ref ref) {
  return Stream.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now(),
  );
}
```

```dart
// lib/screens/clock_screen.dart
class ClockScreen extends ConsumerWidget {
  const ClockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeAsync = ref.watch(clockProvider);

    return Center(
      child: timeAsync.when(
        loading: () => const Text('...'),
        error: (e, _) => Text('Error: $e'),
        data: (time) => Text(
          '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}:'
          '${time.second.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.displayMedium,
        ),
      ),
    );
  }
}
```

---

## Activity 6 — Parameterized provider (price + tax)

```dart
// lib/providers/taxed_price_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'tax_provider.dart';

part 'taxed_price_provider.g.dart';

@riverpod
double taxedPrice(Ref ref, double price) {
  final rate = ref.watch(taxRateProvider);
  return price * (1 + rate);
}
```

```dart
// lib/screens/prices_screen.dart
class PricesScreen extends ConsumerWidget {
  const PricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = [9.99, 24.50, 149.00];

    return ListView(
      children: prices.map((price) {
        final withTax = ref.watch(taxedPriceProvider(price));
        return ListTile(
          title: Text('\$${price.toStringAsFixed(2)}'),
          trailing: Text('\$${withTax.toStringAsFixed(2)} with tax'),
        );
      }).toList(),
    );
  }
}
```

---

## Activity 7 — Theme + accent color

```dart
// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

enum AppThemeMode { light, dark, system }

@Riverpod(keepAlive: true)
class AppTheme extends _$AppTheme {
  @override
  AppThemeMode build() => AppThemeMode.system;

  void setTheme(AppThemeMode mode) => state = mode;
  void toggle() {
    state = state == AppThemeMode.light ? AppThemeMode.dark : AppThemeMode.light;
  }
}

@Riverpod(keepAlive: true)
class AccentColor extends _$AccentColor {
  @override
  Color build() => Colors.blue;

  void set(Color color) => state = color;
}

@riverpod
ThemeData appThemeData(Ref ref) {
  final mode = ref.watch(appThemeProvider);
  final accent = ref.watch(accentColorProvider);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: mode == AppThemeMode.dark ? Brightness.dark : Brightness.light,
  );

  return ThemeData(colorScheme: colorScheme, useMaterial3: true);
}

@riverpod
ThemeMode themeMode(Ref ref) {
  return switch (ref.watch(appThemeProvider)) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    AppThemeMode.system => ThemeMode.system,
  };
}
```

```dart
// lib/screens/settings_screen.dart (accent picker portion)
class AccentPicker extends ConsumerWidget {
  const AccentPicker({super.key});

  static const _colors = [
    Colors.blue, Colors.red, Colors.green,
    Colors.purple, Colors.orange, Colors.teal,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(accentColorProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _colors.map((color) {
        return GestureDetector(
          onTap: () => ref.read(accentColorProvider.notifier).set(color),
          child: Container(
            margin: const EdgeInsets.all(4),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: current == color
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}
```

```dart
// lib/main.dart
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(appThemeDataProvider);
    final mode = ref.watch(themeModeProvider);

    return MaterialApp(
      theme: themeData,
      darkTheme: themeData,
      themeMode: mode,
      home: const HomeScreen(),
    );
  }
}
```

---

## Activity 8 — Two-screen shared state (work entries)

```dart
// lib/providers/work_entries_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'work_entries_provider.g.dart';

class WorkEntry {
  final String name;
  final double hours;
  final double rate;
  WorkEntry(this.name, this.hours, this.rate);

  double get pay => hours * rate;
}

@Riverpod(keepAlive: true)
class WorkEntries extends _$WorkEntries {
  @override
  List<WorkEntry> build() => [];

  void add(String name, double hours, double rate) {
    state = [...state, WorkEntry(name, hours, rate)];
  }
}

@riverpod
double totalPay(Ref ref) {
  final entries = ref.watch(workEntriesProvider);
  return entries.fold(0, (sum, e) => sum + e.pay);
}
```

```dart
// lib/screens/entry_form_screen.dart
class EntryFormScreen extends ConsumerStatefulWidget {
  const EntryFormScreen({super.key});

  @override
  ConsumerState<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends ConsumerState<EntryFormScreen> {
  final _nameCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hoursCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SummaryScreen())),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _hoursCtrl, decoration: const InputDecoration(labelText: 'Hours'), keyboardType: TextInputType.number),
            TextField(controller: _rateCtrl, decoration: const InputDecoration(labelText: 'Hourly rate'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(workEntriesProvider.notifier).add(
                  _nameCtrl.text,
                  double.tryParse(_hoursCtrl.text) ?? 0,
                  double.tryParse(_rateCtrl.text) ?? 0,
                );
                _nameCtrl.clear();
                _hoursCtrl.clear();
                _rateCtrl.clear();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
```

```dart
// lib/screens/summary_screen.dart
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(workEntriesProvider);
    final total = ref.watch(totalPayProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Summary')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: entries.map((e) => ListTile(
                title: Text(e.name),
                subtitle: Text('${e.hours}h × \$${e.rate.toStringAsFixed(2)}/h'),
                trailing: Text('\$${e.pay.toStringAsFixed(2)}'),
              )).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Total: \$${total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineMedium),
          ),
        ],
      ),
    );
  }
}
```

---

## Activity 9 — Isar Expense collection & queries

```dart
// lib/models/expense.dart
import 'package:isar/isar.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement;

  late String description;
  late double amount;
  late String category;
  late DateTime date;
}
```

```dart
// Queries (inside a notifier or test)
final isar = ref.read(isarProvider);

// 1. Over $50
final expensive = await isar.expenses.filter()
    .amountGreaterThan(50)
    .findAll();

// 2. By category
final food = await isar.expenses.filter()
    .categoryEqualTo('Food')
    .findAll();

// 3. Total spending
final all = await isar.expenses.where().findAll();
final total = all.fold<double>(0, (sum, e) => sum + e.amount);

// 4. Last 30 days, sorted desc
final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
final recent = await isar.expenses.filter()
    .dateGreaterThan(thirtyDaysAgo)
    .sortByAmountDesc()
    .findAll();
```

---

## Activity 10 — Stream provider for expenses

```dart
// lib/providers/expenses_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar/isar.dart';
import '../models/expense.dart';
import '../main.dart';

part 'expenses_provider.g.dart';

// Stream — auto-updates when DB changes
@riverpod
Stream<List<Expense>> expensesStream(Ref ref) {
  final isar = ref.read(isarProvider);
  return isar.expenses.where().watch(fireImmediately: true);
}

// Write operations
@Riverpod(keepAlive: true)
class Expenses extends _$Expenses {
  Isar get _isar => ref.read(isarProvider);

  @override
  List<Expense> build() => _isar.expenses.where().findAllSync();

  Future<void> add(String description, double amount, String category) async {
    final expense = Expense()
      ..description = description
      ..amount = amount
      ..category = category
      ..date = DateTime.now();

    await _isar.writeTxn(() => _isar.expenses.put(expense));
    state = _isar.expenses.where().findAllSync();
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.expenses.delete(id));
    state = _isar.expenses.where().findAllSync();
  }
}

// Derived total
@riverpod
double expensesTotal(Ref ref) {
  final expenses = ref.watch(expensesProvider);
  return expenses.fold(0, (sum, e) => sum + e.amount);
}
```

```dart
// lib/screens/expenses_screen.dart
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Using stream — updates automatically when DB changes
    final expensesAsync = ref.watch(expensesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (expenses) => ListView(
          children: expenses.map((e) => ListTile(
            title: Text(e.description),
            subtitle: Text(e.category),
            trailing: Text('\$${e.amount.toStringAsFixed(2)}'),
          )).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
            TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(expensesProvider.notifier).add(
                descCtrl.text,
                double.tryParse(amountCtrl.text) ?? 0,
                categoryCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
```
