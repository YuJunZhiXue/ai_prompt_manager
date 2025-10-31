import 'package:get/get.dart';
import '../pages/permission/permission_view.dart';
import '../pages/permission/permission_logic.dart';
import '../pages/splash/splash_view.dart';
import '../pages/splash/splash_logic.dart';
import '../pages/auth/auth_view.dart';
import '../pages/auth/auth_logic.dart';
import '../pages/home/home_view.dart';
import '../pages/home/home_logic.dart';
import '../pages/edit/edit_view.dart';
import '../pages/edit/edit_logic.dart';
import '../pages/profile/profile_logic.dart';
import '../pages/version/version_view.dart';
import '../pages/version/version_logic.dart';
import '../pages/detail/detail_view.dart';
import '../pages/detail/detail_logic.dart';

part 'app_routes.dart';

/// 应用页面配置
class AppPages {
  AppPages._();

  static const initial = Routes.permission;

  static final routes = [
    GetPage(
      name: _Paths.permission,
      page: () => const PermissionView(),
      binding: BindingsBuilder(
          () => Get.lazyPut<PermissionLogic>(() => PermissionLogic())),
    ),
    GetPage(
      name: _Paths.splash,
      page: () => const SplashView(),
      binding:
          BindingsBuilder(() => Get.lazyPut<SplashLogic>(() => SplashLogic())),
    ),
    GetPage(
      name: _Paths.auth,
      page: () => const AuthView(),
      binding: BindingsBuilder(() => Get.lazyPut<AuthLogic>(() => AuthLogic())),
    ),
    GetPage(
      name: _Paths.home,
      page: () => const HomeView(),
      bindings: [
        BindingsBuilder(() => Get.lazyPut<HomeLogic>(() => HomeLogic())),
        BindingsBuilder(() => Get.lazyPut<ProfileLogic>(() => ProfileLogic())),
      ],
    ),
    GetPage(
      // ✨ FIX: 将 EditPage 修改为 EditView
      name: '${_Paths.edit}/:id?',
      page: () => const EditView(),
      binding: BindingsBuilder(() => Get.lazyPut<EditLogic>(() => EditLogic())),
    ),
    GetPage(
      name: '${_Paths.detail}/:id',
      page: () => const DetailView(),
      binding:
          BindingsBuilder(() => Get.lazyPut<DetailLogic>(() => DetailLogic())),
    ),
    GetPage(
      name: '${_Paths.version}/:id',
      page: () => const VersionView(),
      binding: BindingsBuilder(
          () => Get.lazyPut<VersionLogic>(() => VersionLogic())),
    ),
  ];
}
