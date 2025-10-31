import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/profile_model.dart';
import 'package:get/get.dart';

/// 专门负责所有用户认证相关的操作，如注册、登录、登出。
/// 它是与 Supabase Auth 后端直接交互的桥梁。
class AuthService extends GetxService {
  // 提供一个静态的 `to` getter，方便在应用中任何地方快速访问 AuthService 的单例实例。
  // 用法: `AuthService.to.signIn(...)`
  static AuthService get to => Get.find();

  // 获取 Supabase 客户端实例。
  final SupabaseClient _client = SupabaseService.client();

  /// 用户注册
  /// @param [email] 邮箱地址
  /// @param [password] 密码
  /// @param [username] 用户名 (可选)
  /// @param [fullName] 全名 (可选)
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
    String? fullName,
  }) async {
    // 💡 try-catch 使用说明:
    // 网络请求是不可预测的，可能会因为网络问题、服务器错误等失败。
    // 因此，所有与 Supabase 的交互都必须包裹在 try-catch 中。
    try {
      debugPrint("AuthService: 开始用户注册, email: $email");
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          // 使用 if-not-null 在 map 中添加可选数据
          if (username != null) 'username': username,
          if (fullName != null) 'full_name': fullName,
        },
      );

      // 如果注册成功且用户已存在 (Supabase 可能会直接返回已登录的用户)
      if (response.user != null) {
        debugPrint("AuthService: Supabase 注册成功，准备创建用户资料...");
        await _createUserProfile(
          userId: response.user!.id,
          email: email,
          username: username,
          fullName: fullName,
        );
      }
      debugPrint("AuthService: 注册流程完成");
      return response;
    } catch (e) {
      debugPrint("AuthService: 注册失败 - 错误: $e");
      // 关键操作！将异常重新抛出，让调用者（Logic层）知道操作失败了。
      // Logic 层可以根据这个异常来更新UI，告诉用户具体的错误信息。
      rethrow;
    }
  }

  /// 用户登录
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("AuthService: 开始用户登录, email: $email");
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      debugPrint("AuthService: 登录成功, user: ${response.user?.email}");
      return response;
    } catch (e) {
      debugPrint("AuthService: 登录失败 - 错误: $e");
      rethrow;
    }
  }

  /// 用户登出
  Future<void> signOut() async {
    try {
      debugPrint("AuthService: 开始用户登出...");
      await _client.auth.signOut();
      debugPrint("AuthService: 登出成功");
    } catch (e) {
      debugPrint("AuthService: 登出失败 - 错误: $e");
      rethrow;
    }
  }

  /// 检查用户是否已登录
  bool isLoggedIn() {
    final isLoggedIn = _client.auth.currentUser != null;
    debugPrint("AuthService: 检查登录状态: $isLoggedIn");
    return isLoggedIn;
  }

  /// 获取当前用户ID
  String? getCurrentUserId() {
    final userId = _client.auth.currentUser?.id;
    debugPrint("AuthService: 获取当前用户ID: $userId");
    return userId;
  }

  /// 获取当前用户
  User? getCurrentUser() {
    final user = _client.auth.currentUser;
    debugPrint("AuthService: 获取当前用户: ${user?.email ?? '未登录'}");
    return user;
  }

  /// 获取用户资料
  /// @param [userId] 可选，如果不提供，则获取当前登录用户的资料
  /// 💡 返回可空类型 `ProfileModel?`:
  /// 这是一个非关键的读取操作，如果获取失败（例如用户不存在），返回 null 是一个合理的处理方式，
  /// 这样调用者可以简单地通过判断 `if (profile == null)` 来处理UI。
  Future<ProfileModel?> getUserProfile([String? userId]) async {
    try {
      final targetUserId = userId ?? getCurrentUserId();
      if (targetUserId == null) {
        debugPrint("AuthService: 无法获取用户资料，因为用户未登录");
        return null;
      }
      debugPrint("AuthService: 开始获取用户资料, userId: $targetUserId");
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', targetUserId)
          .single(); // .single() 期望返回一行数据，如果不是，会抛出异常

      final profile = ProfileModel.fromJson(response);
      debugPrint("AuthService: 用户资料获取成功, username: ${profile.username}");
      return profile;
    } catch (e) {
      debugPrint("AuthService: 获取用户资料失败 - 错误: $e");
      // 在这种读取操作中，返回 null 是可以接受的，避免因为一个非核心数据的读取失败导致整个页面崩溃。
      return null;
    }
  }

  /// 更新用户资料
  Future<void> updateUserProfile(ProfileModel profile) async {
    final userId = getCurrentUserId();
    if (userId == null || userId != profile.id) {
      debugPrint("AuthService: 更新用户资料失败 - 无权限");
      throw Exception('无权限更新此用户资料');
    }
    try {
      debugPrint("AuthService: 开始更新用户资料, userId: ${profile.id}");
      await _client
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
      debugPrint("AuthService: 用户资料更新成功");
    } catch (e) {
      debugPrint("AuthService: 更新用户资料失败 - 错误: $e");
      rethrow;
    }
  }

  /// 删除用户账户
  /// 这是一个危险操作，需要谨慎处理
  Future<void> deleteAccount() async {
    final userId = getCurrentUserId();
    if (userId == null) {
      debugPrint("AuthService: 删除账户失败 - 用户未登录");
      throw Exception('用户未登录');
    }

    try {
      debugPrint("AuthService: 开始删除用户账户, userId: $userId");

      // Supabase 中通常会设置级联删除（CASCADE DELETE），
      // 当一个用户被删除时，与他相关的所有数据（如 profiles, prompts）都会被自动删除。
      // 但为了代码的明确性，我们也可以手动删除。
      // 注意：手动删除需要确保你有对应的 RLS 策略权限。

      // 1. 删除用户资料
      await _client.from('profiles').delete().eq('id', userId);
      debugPrint("AuthService: 已删除用户资料");

      // 2. 删除用户相关的提示词
      await _client.from('prompts').delete().eq('user_id', userId);
      debugPrint("AuthService: 已删除用户所有 prompts");

      // 3. (最关键) 从 Auth 中删除用户，这需要 service_role key，不能在客户端执行。
      // 通常的做法是调用一个 Edge Function 来完成这个操作。
      // 这里我们假设有一个名为 'delete-user' 的 RPC 函数。
      // await _client.rpc('delete-user');

      debugPrint("AuthService: 用户相关数据已删除。请注意：完全删除用户需要后端权限。");
    } catch (e) {
      debugPrint("AuthService: 删除账户失败 - 错误: $e");
      rethrow;
    }
  }

  /// 重置密码
  Future<void> resetPassword(String email) async {
    try {
      debugPrint("AuthService: 发送密码重置邮件, email: $email");
      await _client.auth.resetPasswordForEmail(email);
      debugPrint("AuthService: 密码重置邮件已发送");
    } catch (e) {
      debugPrint("AuthService: 发送密码重置邮件失败 - 错误: $e");
      rethrow;
    }
  }

  /// 创建用户资料 (私有方法)
  /// 注册成功后，在 `profiles` 表中创建一条对应的记录。
  Future<void> _createUserProfile({
    required String userId,
    required String email,
    String? username,
    String? fullName,
  }) async {
    // 💡 私有方法中的 try-catch:
    // 即使这个方法是私有的，它也执行网络请求，所以需要 try-catch。
    // 但因为它只在 `signUp` 内部被调用，`signUp` 已经有自己的 try-catch，
    // 所以这里的 catch 块可以只打印日志而不 `rethrow`，避免重复处理。
    try {
      debugPrint("AuthService: 内部方法 _createUserProfile, userId: $userId");
      final profile = ProfileModel(
        id: userId,
        email: email,
        username: username ?? email.split('@')[0], // 如果没有提供用户名，用邮箱前缀作为默认值
        fullName: fullName ?? '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _client.from('profiles').insert(profile.toJson());
      debugPrint("AuthService: 用户资料创建成功");
    } catch (e) {
      // 这里只打印错误，因为外层的 signUp 方法会捕获并处理最终的异常。
      debugPrint("AuthService: 创建用户资料失败 - 错误: $e");
    }
  }

  /// 监听认证状态变化
  /// 返回一个 Stream，可以监听登录、登出等事件。
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
