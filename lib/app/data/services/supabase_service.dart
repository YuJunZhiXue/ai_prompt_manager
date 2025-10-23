import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import '../../core/config/supabase_config.dart';
import '../../core/utils/logger_util.dart';

/// Supabase 服务类
/// 负责初始化 Supabase 客户端并提供全局访问
class SupabaseService extends GetxService {
  static SupabaseClient? _client;
  
  /// 初始化 Supabase
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        debug: true, // 开发环境启用调试模式
      );
      _client = Supabase.instance.client;
      LoggerUtil.info('Supabase initialized successfully', tag: 'SupabaseService');
    } catch (e) {
      LoggerUtil.error('Supabase initialization failed', tag: 'SupabaseService', error: e);
      rethrow;
    }
  }
  
  /// 获取 Supabase 客户端实例
  static SupabaseClient client() {
    if (_client == null) {
      throw Exception('Supabase 尚未初始化，请先调用 initialize() 方法');
    }
    return _client!;
  }
  
  /// 检查是否已初始化
  static bool isInitialized() => _client != null;
  
  /// 获取当前用户
  static User? currentUser() => _client?.auth.currentUser;
  
  /// 检查用户是否已登录
  static bool isLoggedIn() => currentUser() != null;
  
  /// 获取当前用户 ID
  static String? currentUserId() => currentUser()?.id;
  
  /// 监听认证状态变化
  static Stream<AuthState> authStateChanges() => 
      _client?.auth.onAuthStateChange ?? const Stream.empty();
}