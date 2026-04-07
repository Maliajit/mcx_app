import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/kyc_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/buy/buy_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/orders/success_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/splash/splash_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MCX Gold & Silver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const AuthScreen(),
        '/home': (_) => const HomeScreen(),
        '/buy': (_) => const BuyScreen(),
        '/success': (_) => const SuccessScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/kyc': (_) => const KycScreen(),
      },
    );
  }
}
