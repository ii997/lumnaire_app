import 'package:get/get.dart';
import 'package:lumnaire_app/auth/controller/auth_controller.dart';
import 'package:lumnaire_app/services/auth_service.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';

/// Dependencies for the authentication screen
/// Lazily initialized when auth screen is accessed
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Client database service - needed for syncing user data
    Get.lazyPut<ClientDatabaseService>(
      () => ClientDatabaseService(Get.find<SupabaseService>()),
    );

    // Auth controller with injected dependencies
    Get.lazyPut<AuthController>(
      () => AuthController(
        Get.find<AuthService>(),
        Get.find<ClientDatabaseService>(),
      ),
    );
  }
}
