import 'package:get/get.dart';
import 'package:lumnaire_app/auth/views/auth_screen.dart';
import 'package:lumnaire_app/bindings/auth_binding.dart';
import 'package:lumnaire_app/views/home/bindings/bindings.dart';
import 'package:lumnaire_app/views/home/home_screen.dart';

class AppPages {
  static List<GetPage> pages = [
    GetPage(
      name: '/auth',
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: '/home',
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
  ];
}
