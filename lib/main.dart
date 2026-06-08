import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'splash_screen.dart';
import 'reset_password_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'history_screen.dart';
import 'volunteer_screen.dart';
import 'emergency_support_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://thwgnanskpupcefsodgm.supabase.co',
    anonKey: 'sb_publishable_Zs4XdTAfJz7zH6agmqIZaQ_ZR8XgaFU',
  );

  // Initialize Deep Link listener
  final appLinks = AppLinks();
  
  // Handle links when app is running
  appLinks.uriLinkStream.listen((uri) {
    _handleDeepLink(uri);
  });

  // Handle the initial link that opened the app
  appLinks.getInitialLink().then((uri) {
    if (uri != null) {
      _handleDeepLink(uri);
    }
  });

  Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.passwordRecovery) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
      );
    }
  });

  runApp(const HelpNetApp());
}

void _handleDeepLink(Uri uri) {
  debugPrint('Received Deep Link: $uri');
  
  // helpnet://screen_name or https://.../screen_name
  String path = uri.path.replaceAll('/', '');
  if (path.isEmpty && uri.host.isNotEmpty && uri.host != 'delightful-daifuku-4537eb.netlify.app') {
    path = uri.host;
  }

  Widget? targetScreen;

  switch (path) {
    case 'home':
      targetScreen = const HomeScreen();
      break;
    case 'profile':
      targetScreen = const ProfileScreen();
      break;
    case 'admin':
      targetScreen = const AdminScreen();
      break;
    case 'history':
      targetScreen = const HistoryScreen();
      break;
    case 'volunteer':
      targetScreen = const VolunteerScreen();
      break;
    case 'emergency':
      targetScreen = const EmergencySupportScreen();
      break;
    case 'login':
      targetScreen = const LoginScreen();
      break;
    case 'register':
      targetScreen = const RegisterScreen();
      break;
    default:
      // If no specific screen matches, we can handle it or do nothing
      break;
  }

  if (targetScreen != null) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => targetScreen!),
    );
  }
}

class HelpNetApp extends StatelessWidget {
  const HelpNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Help Net',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF14916A)),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF14916A), width: 1.2),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
