import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth/register_page.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/forgot_password_page.dart';
import 'screens/home/home_page.dart';
import 'screens/onboarding/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/settings/settings_page.dart';
import 'scanner/scanner_page.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/favorites_service.dart';
import 'utils/constants.dart';
import 'screens/plant/plant_library_page.dart';
import 'screens/main_scaffold.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Initialiser Firebase
  await Firebase.initializeApp();

  // Initialiser Hive
  await Hive.initFlutter();
  await Hive.openBox('users');
  await Hive.openBox('session');

  // Initialiser les notifications
  await NotificationService().init();
  
  // Initialiser les favoris
  await FavoritesService().init();

  // Initialiser le formatage de date
  await initializeDateFormatting('fr_FR', null);

  runApp(const PlantCareApp());
}

class PlantCareApp extends StatelessWidget {
  const PlantCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
          ),
          useMaterial3: true,
        ),
        // Route initiale : SplashScreen vérifie l'onboarding puis redirige
        home: const SplashScreen(),
        routes: {
          '/register': (context) => const RegisterPage(),
          '/login': (context) => const LoginPage(),
          '/home': (context) => const MainScaffold(),
          '/forgot-password': (context) => const ForgotPasswordPage(),
          '/scanner': (context) => const ScannerPage(),
          '/plant-library': (context) => const PlantLibraryPage(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/settings': (context) => const SettingsPage(),
        },
      ),
    );
  }
}
