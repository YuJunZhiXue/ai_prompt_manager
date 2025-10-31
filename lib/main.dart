import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import 'dart:io';
import 'app/routes/app_pages.dart';
import 'app/core/bindings/initial_binding.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/services/supabase_service.dart';

/// 应用程序入口
Future<void> main() async {
  // 1. 确保 Flutter 绑定已初始化
  // 这是调用原生代码前必须执行的第一步。
  WidgetsFlutterBinding.ensureInitialized();

  // 2. 桌面端窗口设置 (仅在支持的平台上执行)
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(1200, 800),
      minimumSize: Size(800, 600),
      center: true,
      backgroundColor: Colors.transparent,
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // 3. 初始化核心服务
  // 必须在 runApp 之前完成的关键异步操作。
  await SupabaseService.initialize();

  // 4. 注册所有全局依赖
  // InitialBinding 会将 AuthService, PromptService 等注册为永久实例。
  InitialBinding().dependencies();

  // 5. 设置首选屏幕方向 (主要针对移动设备)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 6. 运行应用
  runApp(const PromptManagerApp());
}

/// 应用根 Widget
class PromptManagerApp extends StatelessWidget {
  const PromptManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AI Prompt Manager',
      debugShowCheckedModeBanner: false,

      // 主题配置
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system, // 跟随系统主题

      // 路由配置
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,

      // 全局设置，防止字体大小随系统设置变化，保证 UI 统一
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child!,
        );
      },
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:window_manager/window_manager.dart';
// import 'dart:io';

// import 'app/routes/app_pages.dart';
// import 'app/core/bindings/initial_binding.dart';
// import 'app/data/services/storage_service.dart';
// import 'app/core/theme/app_theme.dart';
// import 'app/data/services/supabase_service.dart';

// /// 应用程序入口 - Application Entry Point
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized(); // 必须要添加这个进行初始化 否则下面会错误

//   // Windows 桌面窗口管理初始化 - Windows desktop window management initialization
//   if (Platform.isWindows) {
//     await windowManager.ensureInitialized();

//     WindowOptions windowOptions = const WindowOptions(
//       size: Size(1200, 800),
//       minimumSize: Size(800, 600),
//       center: true,
//       backgroundColor: Colors.transparent,
//       skipTaskbar: false,
//       titleBarStyle: TitleBarStyle.normal,
//       windowButtonVisibility: true,
//     );

//     windowManager.waitUntilReadyToShow(windowOptions, () async {
//       await windowManager.show();
//       await windowManager.focus();
//     });
//   }

//   // 初始化 Supabase 服务 - Initialize Supabase service
//   await SupabaseService.initialize();

//   // 初始化存储服务 - 必须使用异步方式 - Initialize storage service asynchronously
//   await Get.putAsync(
//       () => StorageService().onInit().then((_) => StorageService()));
//   // Get.put(StorageService(), permanent: true);
//   // 暂时注释API服务初始化 - 未连接后端 - Temporarily comment out API service initialization - Backend not connected
//   // 初始化 API 服务 - Initialize API service
//   // Get.put(ApiService(), permanent: true);

//   // 初始化 API 仓库 - 依赖于 ApiService - Initialize API repository depending on ApiService
//   // Get.put(ApiRepository(), permanent: true);

//   // 设置屏幕方向为竖屏 - Set screen orientation to portrait
//   SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
//       .then((_) {
//     runApp(const PromptManagerApp());
//   });
// }

// /// Prompt 管理应用 - Prompt Manager Application
// class PromptManagerApp extends StatelessWidget {
//   const PromptManagerApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       title: 'AI提示词管理',
//       debugShowCheckedModeBanner: false,

//       // 主题配置 - Theme Configuration
//       theme: AppTheme.lightTheme(),

//       // 暗色主题配置 - Dark Theme Configuration
//       darkTheme: AppTheme.darkTheme(),

//       // 主题模式 - Theme Mode
//       themeMode: ThemeMode.system,

//       // 路由配置 - Route Configuration
//       // V2版本：所有平台都从闪屏页开始，然后直接进入主页面（游客模式）
//       // V2 version: All platforms start from splash screen, then directly enter home page (guest mode)
//       initialRoute: Platform.isAndroid
//           ? Routes.permission  // Android需要权限检查
//           : Routes.splash,     // 其他平台直接从闪屏页开始
//       getPages: AppPages.routes,

//       // 初始绑定 - Initial Binding
//       initialBinding: InitialBinding(),

//       // 国际化配置 - Internationalization Configuration
//       // locale: const Locale('zh', 'CN'),
//       // fallbackLocale: const Locale('en', 'US'),

//       // 默认过渡动画 - Default Transition Animation
//       // defaultTransition: Transition.cupertino,
//       // transitionDuration: const Duration(milliseconds: 300),

//       // 文字大小不随系统设置改变 - Text scale factor fixed
//       builder: (context, widget) {
//         return MediaQuery(
//           ///设置文字大小不随系统设置改变 - Set text size not to change with system settings
//           data: MediaQuery.of(context)
//               .copyWith(textScaler: const TextScaler.linear(1.0)),
//           child: widget!,
//         );
//       },
//     );
//   }
// }
