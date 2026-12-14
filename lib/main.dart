import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'services/api_service.dart';
import 'state/auth_state.dart';
import 'state/theme_state.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/telemetry_screen.dart';
import 'screens/tools_screen.dart';

const _sentryDsn = String.fromEnvironment('SENTRY_DSN');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_sentryDsn.isNotEmpty) {
    await SentryFlutter.init((options) => options.dsn = _sentryDsn);
  }
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase is not configured: push stays disabled, the app still runs.
  }
  runApp(const SovereignApp());
}

class SovereignApp extends StatelessWidget {
  const SovereignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiService()),
        ChangeNotifierProvider(
          create: (ctx) => AuthState(ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(create: (_) => ThemeState()),
      ],
      child: Consumer<ThemeState>(
        builder: (ctx, theme, _) => MaterialApp(
          title: 'Sovereign OS',
          themeMode: theme.mode,
          theme: _theme(Brightness.light, theme.highContrast),
          darkTheme: _theme(Brightness.dark, theme.highContrast),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(theme.textScale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const _Root(),
        ),
      ),
    );
  }
}

ThemeData _theme(Brightness brightness, bool highContrast) {
  final scheme = highContrast
      ? (brightness == Brightness.dark
          ? const ColorScheme.highContrastDark()
          : const ColorScheme.highContrastLight())
      : ColorScheme.fromSeed(seedColor: Colors.teal, brightness: brightness);
  return ThemeData(colorScheme: scheme);
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  @override
  void initState() {
    super.initState();
    context.read<AuthState>().load();
    context.read<ThemeState>().load();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (auth.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isAuthenticated ? const _HomeShell() : const LoginScreen();
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  static const _pages = [
    DashboardScreen(),
    AlertsScreen(),
    DevicesScreen(),
    TelemetryScreen(),
    ToolsScreen(),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.warning_amber), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.devices), label: 'Devices'),
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Telemetry'),
          NavigationDestination(icon: Icon(Icons.apps), label: 'Tools'),
        ],
      ),
    );
  }
}
