import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lumnaire_app/auth/views/auth_screen.dart';
import 'package:lumnaire_app/bindings/auth_binding.dart';
import 'package:lumnaire_app/bindings/initial_binding.dart';
import 'package:lumnaire_app/router/get_pages.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/utils/snackbar_util.dart';
import 'package:lumnaire_app/views/home/bindings/bindings.dart';
import 'package:lumnaire_app/views/home/home_screen.dart';
import 'package:lumnaire_app/views/splash/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase (must complete before app starts)
  await SupabaseService.getInstance();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Lumnaire',
      initialBinding: InitialBinding(), // App-wide dependencies
      scaffoldMessengerKey: SnackbarUtil.messengerKey,
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
      home: const AuthWrapper(),
      // Named routes with bindings
      getPages: AppPages.pages,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Show splash while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Check if user is authenticated
        final session = snapshot.hasData ? snapshot.data!.session : null;

        if (session != null) {
          // User is signed in - initialize HomeBinding
          HomeBinding().dependencies();
          return const HomeScreen();
        } else {
          // User is not signed in - initialize AuthBinding
          AuthBinding().dependencies();
          return const AuthScreen();
        }
      },
    );
  }
}
