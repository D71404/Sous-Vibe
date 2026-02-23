import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sousvibe/screens/login_page.dart';
import 'package:sousvibe/screens/sous_vibe_home.dart';
import 'package:sousvibe/supabase/supabase_config.dart';
import 'theme.dart';

/// Main entry point for the application
///
/// This sets up:
/// - Supabase initialization
/// - Provider state management (ThemeProvider, CounterProvider)
/// - go_router navigation
/// - Material 3 theming with light/dark modes
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  // Initialize the app
  runApp(const MyApp());
}

/// Determine initial screen based on auth state
Widget _getInitialScreen() {
  final session = SupabaseConfig.client.auth.currentSession;
  return session != null ? const SousVibeHome() : const LoginPage();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider wraps the app to provide state to all widgets
    // When adding new providers, include them in the providers list below
    return MultiProvider(
      providers: [
        // Counter provider for managing counter state
        ChangeNotifierProvider(
          create: (_) => CounterProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Sous-Vibe',
        debugShowCheckedModeBanner: false,

        // Theme configuration
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.light,
        home: _getInitialScreen(),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final counterProvider = Provider.of<CounterProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppBarTheme.of(context).backgroundColor,
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '${counterProvider.counter}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: counterProvider.increment,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CounterProvider extends ChangeNotifier {
  int _counter = 0;

  /// Current counter value
  int get counter => _counter;

  /// Increment the counter and notify listeners
  void increment() {
    _counter++;
    notifyListeners();
  }

  /// Reset the counter to zero
  void reset() {
    if (_counter != 0) {
      _counter = 0;
      notifyListeners();
    }
  }
}
