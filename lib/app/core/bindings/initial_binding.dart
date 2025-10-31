import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/file_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/preferences_service.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';

/// Bindings 是 GetX 框架中用于依赖注入的类。
/// InitialBinding 会在应用启动时运行，将我们需要在整个应用中使用的服务（Service）或控制器（Controller）注册到内存中。
/// 这样，在任何地方我们都可以通过 `Get.find<ServiceName>()` 来获取到同一个实例。
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // `dependencies` 方法是 Bindings 的核心，所有需要注册的依赖都在这里定义。
    debugPrint("--- 初始绑定开始：注册全局服务 ---");

    // `Get.put()` 是注册依赖的方法。
    // `permanent: true` 参数告诉 GetX，这个服务在整个应用的生命周期中都存在，不会被自动销毁。
    // 这对于像认证、存储这类需要一直存活的服务非常重要。

    // 注册偏好设置服务 - 用于读写应用设置，如主题、语言等
    debugPrint("正在注册：PreferencesService...");
    Get.put<PreferencesService>(PreferencesService(), permanent: true);

    // 注册文件服务 - 用于处理本地文件系统的操作（旧版逻辑，可能用于兼容）
    debugPrint("正在注册：FileService...");
    Get.put<FileService>(FileService(), permanent: true);

    // 注册存储服务 - 用于管理本地数据存储
    debugPrint("正在注册：StorageService...");
    Get.put<StorageService>(StorageService(), permanent: true);

    // 注册认证服务 - 用于处理用户登录、注册、登出等
    debugPrint("正在注册：AuthService...");
    Get.put<AuthService>(AuthService(), permanent: true);

    // 注册提示词服务 - 用于和 Supabase 后端交互，处理 Prompt 数据
    debugPrint("正在注册：PromptService...");
    Get.put<PromptService>(PromptService(), permanent: true);

    debugPrint("--- 所有全局服务注册完成！ ---");
  }
}
