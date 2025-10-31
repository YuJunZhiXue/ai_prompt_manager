import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import '../../core/config/supabase_config.dart';

/// Supabase 服务类
///
/// 🎯 作用:
/// 这是一个全局服务，负责初始化 Supabase 客户端，并提供一个全局唯一的客户端实例。
/// 它是应用与 Supabase 后端通信的入口点。
class SupabaseService extends GetxService {
  // 静态私有变量，用于持有 SupabaseClient 的单例实例。
  static SupabaseClient? _client;

  /// 初始化 Supabase
  /// 这是一个异步的静态方法，必须在应用启动时（main函数中）首先调用。
  static Future<void> initialize() async {
    // 💡 try-catch: 初始化是一个关键的外部操作，可能会因为网络或配置错误而失败。
    try {
      debugPrint("SupabaseService: 正在初始化 Supabase...");
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        debug: true, // 在开发环境中启用调试模式，可以在控制台看到详细的 API 请求日志。
      );
      // 初始化成功后，获取客户端实例。
      _client = Supabase.instance.client;
      debugPrint("SupabaseService: Supabase 初始化成功！");
    } catch (e) {
      debugPrint("SupabaseService: Supabase 初始化失败 - 错误: $e");
      // 初始化失败是致命错误，应用无法继续运行，所以重新抛出异常。
      rethrow;
    }
  }

  /// 获取 Supabase 客户端实例
  /// 其他服务（如 AuthService, PromptService）通过这个方法来获取客户端实例进行数据库操作。
  static SupabaseClient client() {
    if (_client == null) {
      // 这是一个保护性检查，确保在使用客户端之前已经完成了初始化。
      debugPrint("SupabaseService: 错误！Supabase 尚未初始化。");
      throw Exception(
          'Supabase 尚未初始化，请先在 main.dart 中调用 SupabaseService.initialize()');
    }
    return _client!;
  }

  // --- 便捷的静态辅助方法 ---

  /// 检查 Supabase 是否已初始化
  static bool isInitialized() => _client != null;

  /// 获取当前登录的用户
  static User? currentUser() => _client?.auth.currentUser;

  /// 检查用户是否已登录
  static bool isLoggedIn() => currentUser() != null;

  /// 获取当前用户的 ID
  static String? currentUserId() => currentUser()?.id;

  /// 监听认证状态的变化 (例如登录、登出)
  static Stream<AuthState> authStateChanges() =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();
}
