import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/ai_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/plant_provider.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'services/auth_manager.dart';
import 'services/google_calendar_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await NotificationService.instance.init();
  runApp(const RawatKebunApp());
}

class RawatKebunApp extends StatefulWidget {
  const RawatKebunApp({super.key});

  @override
  State<RawatKebunApp> createState() => _RawatKebunAppState();
}

class _RawatKebunAppState extends State<RawatKebunApp> {
  late final AuthManager _authManager;
  late final ApiService _apiService;
  late final GoogleCalendarService _calendarService;
  late final AuthProvider _authProvider;
  late final PlantProvider _plantProvider;
  late final AIProvider _aiProvider;

  @override
  void initState() {
    super.initState();
    _authManager = AuthManager();
    _apiService = ApiService(authManager: _authManager);
    _calendarService = GoogleCalendarService(authManager: _authManager);
    _authProvider = AuthProvider(
      apiService: _apiService,
      authManager: _authManager,
      calendarService: _calendarService,
    );
    _plantProvider = PlantProvider(
      apiService: _apiService,
      authManager: _authManager,
    );
    _aiProvider = AIProvider(apiService: _apiService);

    _authProvider.onSessionCleared = () {
      _plantProvider.clearState();
      _aiProvider.clearChat();
    };
    _apiService.setUnauthorizedHandler(() {
      _authProvider.handleUnauthorized();
    });

    _authProvider.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthManager>.value(value: _authManager),
        Provider<ApiService>.value(value: _apiService),
        Provider<GoogleCalendarService>.value(value: _calendarService),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<PlantProvider>.value(value: _plantProvider),
        ChangeNotifierProvider<AIProvider>.value(value: _aiProvider),
      ],
      child: MaterialApp(
        title: 'RawatKebun',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F5F0),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2F6649),
            surface: const Color(0xFFF7F5F0),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF7F5F0),
            foregroundColor: Color(0xFF1E2822),
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isCheckingSession) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 48, color: Color(0xFF2F6649)),
              SizedBox(height: 16),
              CircularProgressIndicator(color: Color(0xFF2F6649)),
            ],
          ),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: auth.isAuthenticated
          ? const HomeShell(key: ValueKey('home'))
          : const LoginScreen(key: ValueKey('login')),
    );
  }
}
