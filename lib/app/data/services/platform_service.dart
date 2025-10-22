import 'dart:io';
import 'package:get/get.dart';
import '../../routes/app_pages.dart';
import 'logger_service.dart';

/// 平台服务 - Platform Service
///
/// 管理不同平台的启动流程和特定功能
/// Manages startup flow and platform-specific features for different platforms
class PlatformService extends GetxService {
  static PlatformService? _instance;
  
  /// 获取单例实例 - Get singleton instance
  static PlatformService get to {
    _instance ??= PlatformService._internal();
    return _instance!;
  }
  
  /// 私有构造函数 - Private constructor
  PlatformService._internal();
  
  /// 工厂构造函数 - Factory constructor
  factory PlatformService() => to;

  @override
  void onInit() {
    super.onInit();
    LoggerService.info('PlatformService 初始化完成 - PlatformService initialized');
  }

  /// 初始化平台特定流程 - Initialize platform-specific flow
  Future<void> initializePlatformFlow() async {
    try {
      LoggerService.info('开始初始化平台特定流程 - Starting platform-specific flow initialization');
      
      if (Platform.isAndroid) {
        // Android平台：显示权限授权页面 - Android: Show permission authorization page
        LoggerService.info('Android平台：跳转到权限页面 - Android platform: Navigate to permission page');
        Get.offAllNamed(Routes.permission);
      } else if (Platform.isWindows) {
        // Windows平台：直接进入闪屏页面 - Windows: Go directly to splash screen
        LoggerService.info('Windows平台：跳转到闪屏页面 - Windows platform: Navigate to splash screen');
        Get.offAllNamed(Routes.splash);
      } else {
        // 其他平台：直接进入主页 - Other platforms: Go directly to home
        LoggerService.info('其他平台：跳转到主页 - Other platforms: Navigate to home page');
        Get.offAllNamed(Routes.home);
      }
    } catch (e) {
      // 错误处理：默认进入主页 - Error handling: Default to home page
      LoggerService.error('平台流程初始化失败，跳转到主页 - Platform flow initialization failed, navigate to home: $e');
      Get.offAllNamed(Routes.home);
    }
  }

  /// 获取平台名称 - Get platform name
  String getPlatformName() {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    if (GetPlatform.isWeb) return 'Web';
    return 'Unknown';
  }

  /// 检查是否为Android平台 - Check if Android platform
  bool get isAndroid => Platform.isAndroid;

  /// 检查是否为Windows平台 - Check if Windows platform
  bool get isWindows => Platform.isWindows;

  /// 检查是否为iOS平台 - Check if iOS platform
  bool get isIOS => Platform.isIOS;

  /// 检查是否为macOS平台 - Check if macOS platform
  bool get isMacOS => Platform.isMacOS;

  /// 检查是否为Linux平台 - Check if Linux platform
  bool get isLinux => Platform.isLinux;

  /// 检查是否为Web平台 - Check if Web platform
  bool get isWeb => GetPlatform.isWeb;

  /// 检查是否为移动平台 - Check if mobile platform
  bool get isMobile => Platform.isAndroid || Platform.isIOS;

  /// 检查是否为桌面平台 - Check if desktop platform
  bool get isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  /// 获取平台特定的存储路径 - Get platform-specific storage path
  Future<String> getPlatformStoragePath() async {
    try {
      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'] ?? '';
        return '$userProfile\\Documents\\PromptManager';
      } else if (Platform.isMacOS || Platform.isLinux) {
        final home = Platform.environment['HOME'] ?? '';
        return '$home/Documents/PromptManager';
      } else if (Platform.isAndroid || Platform.isIOS) {
        // 移动平台使用应用文档目录
        return '/data/data/com.example.ai_prompt_manager/files';
      }
      return './PromptManager';
    } catch (e) {
      LoggerService.error('获取平台存储路径失败 - Failed to get platform storage path: $e');
      return './PromptManager';
    }
  }

  /// 检查平台是否支持文件系统操作 - Check if platform supports file system operations
  bool get supportsFileSystem => !GetPlatform.isWeb;

  /// 检查平台是否支持本地存储 - Check if platform supports local storage
  bool get supportsLocalStorage => true;

  /// 获取平台特定的配置 - Get platform-specific configuration
  Map<String, dynamic> getPlatformConfig() {
    return {
      'platform': getPlatformName(),
      'is_mobile': isMobile,
      'is_desktop': isDesktop,
      'is_web': isWeb,
      'supports_file_system': supportsFileSystem,
      'supports_local_storage': supportsLocalStorage,
    };
  }
}