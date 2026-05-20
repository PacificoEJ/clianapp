import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/it_dashboard_screen.dart';
import 'screens/edit_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const CliansApp());
}

class CliansApp extends StatelessWidget {
  const CliansApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'C-LIAN',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/login',
      routes: {
        '/login':         (context) => const LoginScreen(),
        '/register':      (context) => const RegisterScreen(),
        '/dashboard':     (context) => const DashboardScreen(),
        '/it_dashboard':  (context) => const ItDashboardScreen(),
        '/edit_profile':  (context) => const EditProfileScreen(),
      },
    );
  }
}
