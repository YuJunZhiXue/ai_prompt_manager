import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'permission_state.dart';
import '../../routes/app_pages.dart';
import '../../data/services/preferences_service.dart';

/// 权限授权逻辑控制器
class PermissionLogic extends GetxController {
  final PermissionState state = PermissionState();

  static const String _permissionGrantedKey = 'permission_granted';

  @override
  void onInit() {
    super.onInit();
    _checkInitialStatus();
  }

  /// 检查初始状态，决定是显示权限页还是直接跳转
  Future<void> _checkInitialStatus() async {
    // 非 Android 平台直接跳过
    if (!Platform.isAndroid) {
      _navigateToNext();
      return;
    }

    final prefs = PreferencesService.to;
    final hasGranted =
        prefs.getBool(_permissionGrantedKey, defaultValue: false);

    if (hasGranted) {
      _navigateToNext();
    }
    // 如果未授权，则停留在当前页面等待用户操作
  }

  /// 用户点击同意
  void onAgree() async {
    try {
      state.isLoading.value = true;

      // 👨‍🏫 导师讲解: Android 权限请求
      // 对于 Android 13 (API 33) 及以上，不再需要宽泛的 `storage` 权限，
      // 而是针对媒体类型（照片、视频、音频）进行请求。
      // `permission_handler` 插件会自动处理这些平台差异。
      // 我们请求 `storage`，在高版本上它会自动映射到新的媒体权限。
      final status = await Permission.storage.request();

      if (status.isGranted) {
        await PreferencesService.to.setBool(_permissionGrantedKey, true);
        _navigateToNext();
      } else if (status.isPermanentlyDenied) {
        // 如果用户永久拒绝，需要引导他们去设置中开启
        await openAppSettings();
      } else {
        Get.snackbar('权限被拒绝', '存储权限是应用正常运行所必需的');
      }
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 用户点击不同意
  void onDisagree() {
    // 退出应用
    SystemNavigator.pop();
  }

  /// 导航到下一个页面
  void _navigateToNext() {
    Get.offAllNamed(Routes.splash);
  }
}
