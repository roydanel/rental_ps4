import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core & Theme
import 'core/api_client.dart';
import 'core/theme.dart';

// Services
import 'services/auth_service.dart';
import 'services/playstation_service.dart';
import 'services/game_service.dart';
import 'services/rental_service.dart';
import 'services/report_service.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/playstation_provider.dart';
import 'providers/game_provider.dart';
import 'providers/rental_provider.dart';
import 'providers/report_provider.dart';

// Screens
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Instantiate network client
  final apiClient = ApiClient();

  // Instantiate services
  final authService = AuthService(apiClient);
  final playstationService = PlaystationService(apiClient);
  final gameService = GameService(apiClient);
  final rentalService = RentalService(apiClient);
  final reportService = ReportService(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => PlaystationProvider(playstationService)),
        ChangeNotifierProvider(create: (_) => GameProvider(gameService)),
        ChangeNotifierProvider(create: (_) => RentalProvider(rentalService)),
        ChangeNotifierProvider(create: (_) => ReportProvider(reportService)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PS4 Rental App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
