import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_pages.dart';

/// 平台服务 - Platform Service
///
/// 🎯 作用:
/// 管理与平台（Android, iOS, Windows等）相关的特定功能和逻辑。
/// 例如，根据不同平台执行不同的启动流程，或者获取平台相关的信息。
class PlatformService extends GetxService {
  static PlatformService get to => Get.find();

  @override
  void onInit() {
    super.onInit();
    debugPrint("PlatformService: 初始化完成");
  }

  /// 初始化平台特定流程
  /// 根据当前运行的平台，决定应用的初始页面。
  Future<void> initializePlatformFlow() async {
    // 💡 try-catch: 平台相关的操作有时会因为环境问题出错，
    // 使用 try-catch 可以保证即使初始化流程失败，应用也能跳转到一个默认页面（主页），而不会卡死。
    try {
      debugPrint("PlatformService: 开始初始化平台流程...");

      if (Platform.isAndroid) {
        // Android平台：需要先进行权限检查
        debugPrint("PlatformService: 检测到 Android 平台，跳转到权限页面");
        Get.offAllNamed(Routes.permission);
      } else if (Platform.isWindows ||
          Platform.isIOS ||
          Platform.isMacOS ||
          Platform.isLinux) {
        // 桌面和iOS平台：直接进入闪屏页面
        debugPrint("PlatformService: 检测到桌面或iOS平台，跳转到闪屏页面");
        Get.offAllNamed(Routes.splash);
      } else {
        // 其他未知平台或Web：直接进入主页
        debugPrint("PlatformService: 检测到其他平台，跳转到主页");
        Get.offAllNamed(Routes.home);
      }
    } catch (e) {
      // 错误处理：如果上述流程出现任何异常，默认进入主页，保证应用可用。
      debugPrint("PlatformService: 平台流程初始化失败，强制跳转到主页 - 错误: $e");
      Get.offAllNamed(Routes.home);
    }
  }

  /// 获取平台名称
  String getPlatformName() {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    if (GetPlatform.isWeb) return 'Web';
    return 'Unknown';
  }

  // --- 平台判断的便捷方法 ---
  bool get isAndroid => Platform.isAndroid;
  bool get isWindows => Platform.isWindows;
  bool get isIOS => Platform.isIOS;
  bool get isMacOS => Platform.isMacOS;
  bool get isLinux => Platform.isLinux;
  bool get isWeb => GetPlatform.isWeb;
  bool get isMobile => Platform.isAndroid || Platform.isIOS;
  bool get isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;
}
