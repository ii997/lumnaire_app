import 'package:get/get.dart';
import 'package:lumnaire_app/services/auth_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';

/// Global dependencies available throughout the app lifecycle
/// These services are initialized once and persist for the entire app session
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core services - permanent singletons
    // SupabaseService is already initialized in main.dart before app starts
    Get.put<SupabaseService>(SupabaseService.instance, permanent: true);

    // AuthService - handles all authentication operations
    Get.put<AuthService>(AuthService(), permanent: true);
  }
}
