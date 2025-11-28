import 'package:get/get.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/developer_database_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/views/home/controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClientDatabaseService(SupabaseService.instance));
    Get.lazyPut(() => DeveloperDatabaseService(SupabaseService.instance));
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<DeveloperDatabaseService>(),
        Get.find<ClientDatabaseService>(),
      ),
    );
  }
}
