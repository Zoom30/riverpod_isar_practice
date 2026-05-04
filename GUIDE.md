# Riverpod 3 & Isar — Practical Learning Guide

A hands-on guide using **Riverpod 3** with code generation (`@riverpod`). Each section introduces a concept, shows minimal code, then gives you something to build.

> **Riverpod 3 uses code generation.** You annotate functions/classes with `@riverpod` and run `build_runner` to generate providers. No more `StateProvider`, `StateNotifierProvider`, or manually typed `NotifierProvider` constructors. Everything goes through `@riverpod`.

---

## Table of Contents

1. [Setup](#1-setup)
2. [Riverpod Fundamentals](#2-riverpod-fundamentals)
   - [Functional providers (read-only)](#21-functional-providers-read-only)
   - [Consuming Providers (ref.watch, ref.read)](#22-consuming-providers)
   - [Class-based providers / Notifier (mutable state)](#23-class-based-providers--notifier)
   - [Async providers (Future)](#24-async-providers-future)
   - [Stream providers](#25-stream-providers)
   - [Parameters (replaces .family)](#26-parameters-replaces-family)
   - [keepAlive & autoDispose](#27-keepalive--autodispose)
3. [Real Pattern: Theming with Riverpod](#3-real-pattern-theming-with-riverpod)
4. [Real Pattern: Sharing State Across Screens](#4-real-pattern-sharing-state-across-screens)
5. [Isar Fundamentals](#5-isar-fundamentals)
   - [Schema & Collections](#51-schema--collections)
   - [CRUD Operations](#52-crud-operations)
   - [Queries & Filters](#53-queries--filters)
   - [Watching Changes (Streams)](#54-watching-changes-streams)
6. [Bringing It Together: Riverpod + Isar](#6-bringing-it-together-riverpod--isar)
7. [Capstone Project](#7-capstone-project)

---

## 1. Setup

### Install dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^3.0.0
  riverpod_annotation: ^4.0.0
  isar_community: ^3.3.2
  isar_community_flutter_libs: ^3.3.2
  path_provider: ^2.1.5

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  riverpod_generator: ^4.0.0
  isar_community_generator: ^3.3.2
  build_runner: ^2.4.14
  custom_lint: # enables riverpod_lint
  riverpod_lint:
```

```bash
flutter pub get
```

### The code generation workflow

Every time you create or modify a provider file, run:

```bash
dart run build_runner build
```

Or keep it running in watch mode while you work:

```bash
dart run build_runner watch
```

This generates `.g.dart` files containing the actual provider declarations.

### Wrap your app in ProviderScope

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Hello World!')),
      ),
    );
  }
}
```

**Key concept:** `ProviderScope` is the container that holds all your state. Widgets below it can access any provider.

---

## 2. Riverpod Fundamentals

### Mental Model

Think of providers as **global variables with superpowers**: they're lazy (created on first read), testable (easily overridden), and reactive (UI rebuilds when they change). The widget tree doesn't own the state — providers do.

In Riverpod 3, there are two shapes:

| Shape | What it is | When to use |
|---|---|---|
| **Functional** (`@riverpod` on a function) | Returns a computed/read-only value | Derived data, constants, one-shot async |
| **Class-based** (`@riverpod` on a class) | A `Notifier` with mutable `state` | Anything you need to change over time |

### 2.1 Functional providers (read-only)

The simplest provider. A function annotated with `@riverpod`:

```dart
// lib/providers/greeting_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'greeting_provider.g.dart';

@riverpod
String greeting(Ref ref) {
  return 'Hello from Riverpod 3!';
}
```

After running `build_runner`, this generates a `greetingProvider` you can use:

```dart
// Use ConsumerWidget instead of StatelessWidget
class GreetingScreen extends ConsumerWidget {
  const GreetingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greeting = ref.watch(greetingProvider);
    return Text(greeting);
  }
}
```

**`ConsumerWidget`** is just `StatelessWidget` + access to `ref`.  
**`ref.watch`** subscribes — the widget rebuilds when the value changes.

**Naming convention:** The function name (e.g., `greeting`) becomes the provider name with `Provider` appended → `greetingProvider`. This is enforced by codegen.

#### Activity 1
Create a functional `@riverpod` provider that returns a tax rate (`0.13`). Display it in a `Text` widget formatted as a percentage.

---

### 2.2 Consuming Providers

Three ways to read a provider:

| Method | When to use | Rebuilds? |
|---|---|---|
| `ref.watch(provider)` | Inside `build()` — for displaying state | Yes |
| `ref.read(provider)` | Inside callbacks (onPressed, etc.) — for one-time reads | No |
| `ref.listen(provider, callback)` | Side effects (show snackbar, navigate) | Triggers callback |

```dart
ElevatedButton(
  onPressed: () => ref.read(counterProvider.notifier).increment(),
  child: Text('Count: ${ref.watch(counterProvider)}'),
)
```

**Rule of thumb:** `watch` in build, `read` in callbacks.

---

### 2.3 Class-based providers / Notifier

When you need **mutable state**, use a class annotated with `@riverpod`. This replaces the old `StateProvider`, `StateNotifierProvider`, and hand-written `NotifierProvider`.

#### Simple counter (replaces old StateProvider):

```dart
// lib/providers/counter_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_provider.g.dart';

@riverpod
class Counter extends _$Counter {
  @override
  int build() => 0; // initial state

  void increment() => state++;
  void decrement() => state--;
}
```

```dart
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$count', style: Theme.of(context).textTheme.headlineLarge),
        ElevatedButton(
          onPressed: () => ref.read(counterProvider.notifier).increment(),
          child: const Text('Increment'),
        ),
      ],
    );
  }
}
```

#### Notifier with complex state (todo list):

```dart
// lib/providers/todo_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'todo_provider.g.dart';

class Todo {
  final String title;
  final bool done;
  Todo(this.title, {this.done = false});

  Todo copyWith({String? title, bool? done}) =>
      Todo(title ?? this.title, done: done ?? this.done);
}

@riverpod
class TodoList extends _$TodoList {
  @override
  List<Todo> build() => []; // initial state

  void add(String title) {
    state = [...state, Todo(title)];
  }

  void toggle(int index) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(done: !state[i].done)
        else state[i],
    ];
  }

  void remove(int index) {
    state = [...state]..removeAt(index);
  }
}
```

```dart
class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoListProvider);

    return ListView.builder(
      itemCount: todos.length,
      itemBuilder: (_, i) => CheckboxListTile(
        title: Text(todos[i].title),
        value: todos[i].done,
        onChanged: (_) => ref.read(todoListProvider.notifier).toggle(i),
      ),
    );
  }
}
```

**Key ideas:**
- `build()` returns the initial state
- Mutate by reassigning `state = newValue` (immutable updates)
- `ref` is available inside the Notifier to read other providers
- The generated provider name is the class name in camelCase + `Provider` → `todoListProvider`

#### Activity 2
Create a `@riverpod class TipPercentage` that holds a `double`. Add a `set(double value)` method. Build a screen with a `Slider` that updates it and a `Text` that shows the current value.

#### Activity 3
Create a `@riverpod class Cart` that manages a `List<CartItem>` where `CartItem` has `name`, `price`, `quantity`. Implement `addItem`, `removeItem`, `updateQuantity`. Create a functional `@riverpod` provider that **derives** the total price by watching the cart.

---

### 2.4 Async providers (Future)

For data from async sources. Just make the function/build method return a `Future`:

**Functional (read-only async):**

```dart
@riverpod
Future<List<String>> fetchItems(Ref ref) async {
  await Future.delayed(const Duration(seconds: 2)); // simulate API
  return ['Item A', 'Item B', 'Item C'];
}
```

**Class-based (async + mutable):**

```dart
@riverpod
class Users extends _$Users {
  @override
  Future<List<User>> build() async {
    return await fetchUsersFromApi();
  }

  Future<void> addUser(User user) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await api.createUser(user);
      return await fetchUsersFromApi();
    });
  }
}
```

Consuming async state — pattern match on loading/error/data:

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final itemsAsync = ref.watch(fetchItemsProvider);

  return itemsAsync.when(
    loading: () => const CircularProgressIndicator(),
    error: (err, stack) => Text('Error: $err'),
    data: (items) => ListView(
      children: items.map((i) => ListTile(title: Text(i))).toList(),
    ),
  );
}
```

**`AsyncValue.when`** eliminates null-check hell. You always handle all three states.

#### Activity 4
Create a functional `@riverpod` async provider that simulates an API call (`Future.delayed` for 2 seconds, returns a list of strings). Display it with loading/error/data handling.

---

### 2.5 Stream providers

For data that changes over time — websockets, database watchers, timers. Just return a `Stream`:

```dart
@riverpod
Stream<int> tick(Ref ref) {
  return Stream.periodic(const Duration(seconds: 1), (count) => count);
}
```

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final tick = ref.watch(tickProvider);

  return tick.when(
    loading: () => const Text('Starting...'),
    error: (e, _) => Text('Error: $e'),
    data: (value) => Text('Tick: $value'),
  );
}
```

Same `when` pattern as async providers.

#### Activity 5
Create a `@riverpod` stream provider that emits `DateTime.now()` every second. Display it formatted as `HH:mm:ss`.

---

### 2.6 Parameters (replaces .family)

In Riverpod 3, just add parameters to your function or `build()` method. No `.family` modifier needed:

```dart
@riverpod
Future<User> userById(Ref ref, int userId) async {
  return await fetchUser(userId);
}

// Usage
ref.watch(userByIdProvider(42));
```

Class-based with parameter:

```dart
@riverpod
class ItemDetails extends _$ItemDetails {
  @override
  Future<Item> build(int itemId) async {
    return await fetchItem(itemId);
  }
}

// Usage
ref.watch(itemDetailsProvider(99));
```

#### Activity 6
Create a functional `@riverpod` provider that takes a `price` (double) parameter and returns the price with tax applied (read the tax rate from the provider you made in Activity 1). Display taxed prices for 3 different items.

---

### 2.7 keepAlive & autoDispose

By default, `@riverpod` providers **auto-dispose** — state is destroyed when no widget watches them. This prevents memory leaks.

To keep state alive for the app's lifetime, use `@Riverpod(keepAlive: true)`:

```dart
@Riverpod(keepAlive: true)
class AppSettings extends _$AppSettings {
  @override
  ThemeMode build() => ThemeMode.system;

  void setTheme(ThemeMode mode) => state = mode;
}
```

| Annotation | Behavior |
|---|---|
| `@riverpod` | Auto-disposes when no longer watched |
| `@Riverpod(keepAlive: true)` | Lives forever once created |

**Rule of thumb:** Use `keepAlive: true` for app-wide state (theme, auth, settings). Leave the default for screen-specific state.

---

## 3. Real Pattern: Theming with Riverpod

A complete theme switcher:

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

// Derived: convert our enum to Flutter's ThemeMode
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
// lib/main.dart
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      themeMode: themeMode,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
```

```dart
// Anywhere in the app
IconButton(
  icon: const Icon(Icons.brightness_6),
  onPressed: () => ref.read(appThemeProvider.notifier).toggle(),
)
```

**Why this works:** `MaterialApp` is a `ConsumerWidget`, so it rebuilds with the new `ThemeMode`. Every screen below it automatically gets the new theme.

#### Activity 7
Extend the theme system: add a `@Riverpod(keepAlive: true)` class for accent color. Create a derived functional `@riverpod` provider that builds a full `ThemeData` from theme mode + accent color. Add a row of colored buttons to pick the accent.

---

## 4. Real Pattern: Sharing State Across Screens

Providers are **global by nature** — any screen can read any provider. Here's a shopping example:

```dart
// lib/providers/cart_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cart_provider.g.dart';

class CartItem {
  final String name;
  final double price;
  final int quantity;
  CartItem(this.name, this.price, {this.quantity = 1});
}

@Riverpod(keepAlive: true)
class Cart extends _$Cart {
  @override
  List<CartItem> build() => [];

  void add(CartItem item) {
    final existing = state.indexWhere((e) => e.name == item.name);
    if (existing >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existing)
            CartItem(state[i].name, state[i].price,
                quantity: state[i].quantity + 1)
          else
            state[i],
      ];
    } else {
      state = [...state, item];
    }
  }

  void remove(String name) {
    state = state.where((e) => e.name != name).toList();
  }
}

// Derived — any widget can watch these
@riverpod
double cartTotal(Ref ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.price * item.quantity);
}

@riverpod
int cartCount(Ref ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
}
```

```dart
// Screen A — Product list
class ProductScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        ListTile(
          title: const Text('Widget Book'),
          subtitle: const Text('\$29.99'),
          trailing: IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => ref.read(cartProvider.notifier)
                .add(CartItem('Widget Book', 29.99)),
          ),
        ),
      ],
    );
  }
}

// Screen B — Cart summary (completely different route)
class CartScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Column(
      children: [
        ...items.map((item) => ListTile(
          title: Text('${item.name} x${item.quantity}'),
          trailing: Text('\$${(item.price * item.quantity).toStringAsFixed(2)}'),
        )),
        const Divider(),
        Text('Total: \$${total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
```

**Pattern:** Define the state and its derived computations as providers. Screens are dumb — they just `watch` and call methods. No passing data through constructors or route arguments.

#### Activity 8
Build a two-screen app:
- **Screen 1:** Input form with `name`, `hours worked`, `hourly rate`. A button adds the entry to a shared `workEntries` provider.
- **Screen 2:** Displays all entries and shows **total pay** as a derived provider.
Navigate between them with `Navigator.push`.

---

## 5. Isar Fundamentals

Isar is a local NoSQL database. It's fast, type-safe, and generates query APIs from your Dart classes.

> **Note:** This project uses `isar_community` (the maintained community fork). The API is the same as the original `isar` package.

### 5.1 Schema & Collections

A **collection** is like a table. Define it with annotations:

```dart
// lib/models/note.dart
import 'package:isar/isar.dart';

part 'note.g.dart'; // generated file

@collection
class Note {
  Id id = Isar.autoIncrement;

  late String title;
  late String body;

  DateTime createdAt = DateTime.now();

  bool isPinned = false;
}
```

Generate the code:
```bash
dart run build_runner build
```

This creates `note.g.dart` with all the query/filter infrastructure.

### Initialize Isar

```dart
// lib/main.dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'models/note.dart';

part 'main.g.dart';

// Provider to hold the Isar instance (overridden in main)
@Riverpod(keepAlive: true)
Isar isar(Ref ref) => throw UnimplementedError();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open([NoteSchema], directory: dir.path);

  runApp(ProviderScope(
    overrides: [
      isarProvider.overrideWithValue(isar),
    ],
    child: const MainApp(),
  ));
}
```

**Pattern:** Open Isar in `main()`, inject it via provider override. This avoids async initialization problems.

---

### 5.2 CRUD Operations

```dart
// lib/providers/notes_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/note.dart';
import '../main.dart'; // for isarProvider

part 'notes_provider.g.dart';

@Riverpod(keepAlive: true)
class Notes extends _$Notes {
  Isar get _isar => ref.read(isarProvider);

  @override
  List<Note> build() {
    return _isar.notes.where().findAllSync();
  }

  Future<void> add(String title, String body) async {
    final note = Note()
      ..title = title
      ..body = body;

    await _isar.writeTxn(() => _isar.notes.put(note));
    state = _isar.notes.where().findAllSync();
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.notes.delete(id));
    state = _isar.notes.where().findAllSync();
  }

  Future<void> update(Note note) async {
    await _isar.writeTxn(() => _isar.notes.put(note));
    state = _isar.notes.where().findAllSync();
  }
}
```

**Key Isar rules:**
- All writes must be inside `writeTxn(() => ...)`
- `put` inserts or updates (upsert)
- `delete` takes an `Id`
- Read operations don't need a transaction

---

### 5.3 Queries & Filters

Isar generates type-safe filter methods from your schema fields:

```dart
// Find pinned notes
final pinned = await isar.notes.filter()
    .isPinnedEqualTo(true)
    .findAll();

// Search by title (case-insensitive contains)
final results = await isar.notes.filter()
    .titleContains('flutter', caseSensitive: false)
    .findAll();

// Combine filters
final recent = await isar.notes.filter()
    .createdAtGreaterThan(DateTime.now().subtract(Duration(days: 7)))
    .and()
    .isPinnedEqualTo(false)
    .sortByCreatedAtDesc()
    .findAll();

// Count
final count = await isar.notes.count();
```

Every field in your `@collection` class generates filter methods like `fieldEqualTo`, `fieldContains`, `fieldGreaterThan`, `fieldBetween`, etc.

#### Activity 9
Create an `Expense` collection with `description`, `amount` (double), `category` (String), `date` (DateTime). Write queries to:
1. Get all expenses over $50
2. Get expenses in a specific category
3. Get total spending (sum all amounts)
4. Get expenses from the last 30 days, sorted by amount descending

---

### 5.4 Watching Changes (Streams)

Isar can emit streams when data changes — perfect for stream providers:

```dart
@riverpod
Stream<List<Note>> notesStream(Ref ref) {
  final isar = ref.read(isarProvider);
  return isar.notes.where().watch(fireImmediately: true);
}
```

```dart
// In a widget
final notesAsync = ref.watch(notesStreamProvider);
notesAsync.when(
  loading: () => CircularProgressIndicator(),
  error: (e, _) => Text('Error: $e'),
  data: (notes) => ListView(
    children: notes.map((n) => ListTile(title: Text(n.title))).toList(),
  ),
);
```

Now your UI **automatically updates** when data changes in the database — no manual refresh needed.

#### Activity 10
Modify your expense tracker to use a `@riverpod` stream provider that watches the Isar collection. Add an expense via a form and verify the list updates without manually refreshing state.

---

## 6. Bringing It Together: Riverpod + Isar

Architecture overview for a real app:

```
┌──────────┐     watches     ┌──────────────┐     reads/writes     ┌───────┐
│  Widget   │ ◄──────────── │  @riverpod    │ ◄──────────────────  │  Isar │
│ (UI only) │  ref.watch()   │  (Notifier)   │     writeTxn()      │  (DB) │
└──────────┘                 └──────────────┘                      └───────┘
     │                              ▲
     │  ref.read().method()         │ state = newValue
     └──────────────────────────────┘
```

**Layering rules:**
1. **Widgets** never touch Isar directly — they only talk to providers
2. **Class-based providers** own the business logic and call Isar
3. **Functional providers** compute derived values (totals, filters, formatted data)
4. **Stream providers** bridge Isar's reactive streams into the widget tree

### Full pattern — Settings that persist:

```dart
// lib/models/settings.dart
import 'package:isar/isar.dart';

part 'settings.g.dart';

@collection
class AppSettings {
  Id id = 0; // singleton — always id 0

  @enumerated
  AppThemeMode themeMode = AppThemeMode.system;

  String accentColorHex = '0xFF2196F3';
}

enum AppThemeMode { light, dark, system }
```

```dart
// lib/providers/settings_provider.dart
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/settings.dart';
import '../main.dart';

part 'settings_provider.g.dart';

@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  Isar get _isar => ref.read(isarProvider);

  @override
  AppSettings build() {
    return _isar.appSettings.getSync(0) ?? AppSettings();
  }

  Future<void> setTheme(AppThemeMode mode) async {
    final settings = state..themeMode = mode;
    await _isar.writeTxn(() => _isar.appSettings.put(settings));
    state = _isar.appSettings.getSync(0)!;
  }

  Future<void> setAccentColor(Color color) async {
    final settings = state
      ..accentColorHex = '0x${color.value.toRadixString(16)}';
    await _isar.writeTxn(() => _isar.appSettings.put(settings));
    state = _isar.appSettings.getSync(0)!;
  }
}
```

Now your theme survives app restarts.

---

## 7. Capstone Project

### Budget Tracker App

Build an app with these features using everything you've learned:

**Data model (Isar):**
- `Transaction`: `id`, `title`, `amount`, `type` (income/expense), `category`, `date`
- `AppSettings`: `themeMode`, `accentColor`, `currency`

**Providers (Riverpod):**
- `@Riverpod(keepAlive: true) class Transactions` — Notifier backed by Isar
- `@riverpod Stream<List<Transaction>> transactionsStream` — watches Isar
- `@riverpod double balance` — derived: incomes - expenses
- `@riverpod Map<String, double> spendingByCategory` — derived
- `@Riverpod(keepAlive: true) class Settings` — Notifier backed by Isar
- `@riverpod ThemeMode themeMode` — derived from settings

**Screens:**
1. **Dashboard** — shows balance, recent transactions, spending by category
2. **Add Transaction** — form with title, amount, type toggle, category dropdown, date picker
3. **Transaction List** — filterable by type and category, sorted by date
4. **Settings** — theme toggle, accent color picker, currency selector

**Stretch goals:**
- Add a `monthly` filter to see spending per month
- Use a parameter provider `transactionsByCategory(Ref ref, String category)` 
- Add a search bar that filters transactions by title

---

## Quick Reference

### Provider types in Riverpod 3

| What you need | How to write it |
|---|---|
| Read-only value | `@riverpod String foo(Ref ref) => ...;` |
| Derived/computed value | `@riverpod double total(Ref ref) => ref.watch(...)...;` |
| Mutable state | `@riverpod class Foo extends _$Foo { ... }` |
| Async one-shot | `@riverpod Future<T> foo(Ref ref) async => ...;` |
| Async + mutable | `@riverpod class Foo extends _$Foo { Future<T> build() async => ...; }` |
| Stream | `@riverpod Stream<T> foo(Ref ref) => ...;` |
| With parameter | Add params: `foo(Ref ref, int id)` or `build(int id)` |
| Keep alive (no auto-dispose) | `@Riverpod(keepAlive: true)` |

### ref methods

| Method | Where | Purpose |
|---|---|---|
| `ref.watch()` | `build()` | Subscribe + rebuild |
| `ref.read()` | Callbacks, Notifiers | One-time read |
| `ref.listen()` | `build()` | Side effects (snackbar, navigation) |

### What's gone from Riverpod 2

| Removed | Replacement in Riverpod 3 |
|---|---|
| `StateProvider` | `@riverpod class` with simple state |
| `StateNotifierProvider` | `@riverpod class` (Notifier) |
| `ChangeNotifierProvider` | `@riverpod class` (Notifier) |
| `.family` modifier | Add parameters to function/build |
| `.autoDispose` modifier | Default behavior (use `keepAlive: true` to opt out) |
| Manual `NotifierProvider(MyNotifier.new)` | `@riverpod` codegen handles it |

---

## Suggested Order

1. Do Activities 1–6 (Riverpod basics) — each one builds on the last
2. Do Activity 7 (theming)
3. Do Activity 8 (cross-screen state)
4. Do Activities 9–10 (Isar basics)
5. Build the capstone

Each activity should take 15–45 minutes. Don't skip the derived provider pattern (Activity 3) — it's the most important Riverpod concept after basic providers.
