import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'src/logic/providers.dart';
import 'src/logic/wam_provider.dart';
import 'src/skills/wam_coach_client.dart';
import 'src/ui/auth/auth_screen.dart';
import 'src/ui/scorecard/scorecard_screen.dart';
import 'src/ui/wam/wam_screen.dart';
import 'src/ui/setup/setup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env file
  await dotenv.load(fileName: '.env');

  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    anonKey: dotenv.get('SUPABASE_ANON_KEY'),
  );

  // Initialize Claude AI Client
  ClaudeAIClient.initialize(
    apiKey: dotenv.get('ANTHROPIC_API_KEY'),
    baseUrl: dotenv.get('ANTHROPIC_BASE_URL', fallback: 'https://api.anthropic.com'),
  );

  runApp(const TwelveWeekYearApp());
}

class TwelveWeekYearApp extends StatelessWidget {
  const TwelveWeekYearApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => WamProvider()),
      ],
      child: MaterialApp(
        title: '12 Week Year OS',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A1A1A),
            surface: const Color(0xFF0D0D0D),
          ),
          textTheme: GoogleFonts.interTextTheme(),
        ),
        home: const AppRouter(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

/// Main app router - determines which screen to show based on auth state
class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  final _supabase = Supabase.instance.client;
  Widget? _currentScreen;

  @override
  void initState() {
    super.initState();
    _determineInitialScreen();
    _supabase.auth.onAuthStateChange.listen((event) {
      if (mounted) {
        setState(() {
          _determineInitialScreen();
        });
      }
    });
  }

  void _determineInitialScreen() {
    final session = _supabase.auth.currentSession;
    if (session == null) {
      if (mounted) {
        setState(() {
          _currentScreen = const AuthScreen();
        });
      }
    } else {
      // User is authenticated, load data and determine destination
      _loadUserDataAndNavigate();
    }
  }

  Future<void> _loadUserDataAndNavigate() async {
    if (!mounted) return;

    final goalProvider = context.read<GoalProvider>();
    final wamProvider = context.read<WamProvider>();

    try {
      // Load user's goals from database
      await goalProvider.loadGoalsFromDatabase();

      if (!mounted) return;

      // Determine navigation:
      // 1. No goals -> SetupScreen
      // 2. WAM not completed for current week -> WamScreen
      // 3. Default -> ScorecardScreen

      final currentWeek = goalProvider.currentWeekNumber;
      final wamCompleted = await wamProvider.checkWamCompleted(currentWeek);

      if (!mounted) return;

      Widget destination;
      if (goalProvider.goals.isEmpty) {
        destination = const SetupScreen();
      } else if (!wamCompleted) {
        destination = const WamScreen();
      } else {
        destination = const ScorecardScreen();
      }

      setState(() {
        _currentScreen = destination;
      });
    } catch (e) {
      // If error loading data, show setup screen for new users
      if (mounted) {
        setState(() {
          _currentScreen = const SetupScreen();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _currentScreen ?? const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
