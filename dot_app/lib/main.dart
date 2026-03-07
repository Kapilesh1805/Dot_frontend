import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/core/constants/app_constants.dart';
import 'package:dot_app/core/utils/logger.dart';
import 'package:dot_app/shared/services/api_service.dart';
import 'package:dot_app/features/auth/presentation/pages/login_page.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_child_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/child_activity_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/dashboard_navigation_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/dashboard_summary_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/alert_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/report_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_submissions_provider.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_layout.dart';
import 'package:dot_app/features/dashboard/presentation/pages/colors_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/shapes_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/flashcards_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/adl_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/coloring_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/matching_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/puzzles_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/star_games_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/identifying_game_screen.dart';
import 'package:dot_app/features/dashboard/presentation/pages/game_routes.dart';
import 'package:dot_app/features/cognitive_games/alphabets/presentation/alphabet_game_screen.dart';
import 'package:dot_app/features/cognitive_games/numbers/presentation/number_game_screen.dart';
import 'package:dot_app/features/cognitive_games/body_parts/presentation/body_parts_game_screen.dart';

void main() {
  AppLogger.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    Widget? page;
    switch (settings.name) {
      case GameRoutes.alphabets:
        page = const AlphabetGameScreen();
        break;
      case GameRoutes.numbers:
        page = const NumberGameScreen();
        break;
      case GameRoutes.bodyParts:
        page = const BodyPartsGameScreen();
        break;
      case GameRoutes.colors:
        page = const ColorsGameScreen();
        break;
      case GameRoutes.shapes:
        page = const ShapesGameScreen();
        break;
      case GameRoutes.flashCards:
        page = const FlashcardsGameScreen();
        break;
      case GameRoutes.adl:
        page = const AdlGameScreen();
        break;
      case GameRoutes.coloring:
        page = const ColoringGameScreen();
        break;
      case GameRoutes.matching:
        page = const MatchingGameScreen();
        break;
      case GameRoutes.puzzles:
        page = const PuzzlesGameScreen();
        break;
      case GameRoutes.starGames:
        page = const StarGamesScreen();
        break;
      case GameRoutes.identifying:
        page = const IdentifyingGameScreen();
        break;
      default:
        return null;
    }

    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => page!,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final slide = Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => ApiService()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TherapistChildProvider()),
        ChangeNotifierProvider(create: (_) => ChildActivityProvider()),
        ChangeNotifierProvider(create: (_) => DashboardNavigationProvider()),
        ChangeNotifierProvider(create: (_) => DashboardSummaryProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => TherapistSubmissionsProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        onGenerateRoute: _onGenerateRoute,
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            // Show DashboardLayout if authenticated, otherwise show LoginPage
            if (authProvider.isAuthenticated && authProvider.userRole != null) {
              return const DashboardLayout();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
