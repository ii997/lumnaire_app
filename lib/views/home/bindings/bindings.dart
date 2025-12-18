import 'package:get/get.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/developer_database_service.dart';
import 'package:lumnaire_app/services/review_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/views/home/controller/home_controller.dart';

/// Dependencies for the home screen
/// Lazily initialized when home screen is accessed
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Database services - lazy loaded when needed
    Get.lazyPut<ClientDatabaseService>(
      () => ClientDatabaseService(Get.find<SupabaseService>()),
    );

    Get.lazyPut<DeveloperDatabaseService>(
      () => DeveloperDatabaseService(Get.find<SupabaseService>()),
    );

    Get.lazyPut<ReviewService>(() => ReviewService());

    // Home controller with injected dependencies
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<DeveloperDatabaseService>(),
        Get.find<ClientDatabaseService>(),
      ),
    );
  }
}
