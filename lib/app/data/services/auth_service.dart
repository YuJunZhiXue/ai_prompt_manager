import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/profile_model.dart';
import '../../core/utils/logger_util.dart';

import 'package:get/get.dart';

/// 认证服务类
/// 负责用户注册、登录、登出等认证相关操作
class AuthService extends GetxService {
  static AuthService? _instance;
  static final SupabaseClient _client = SupabaseService.client();

  /// 获取单例实例 - Get singleton instance
  static AuthService get to {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  /// 私有构造函数 - Private constructor
  AuthService._internal();

  /// 工厂构造函数 - Factory constructor
  factory AuthService() => to;

  /// 用户注册
  /// [email] 邮箱地址
  /// [password] 密码
  /// [username] 用户名（可选）
  /// [fullName] 全名（可选）
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
    String? fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          if (username != null) 'username': username,
          if (fullName != null) 'full_name': fullName,
        },
      );

      // 如果注册成功且用户已确认，创建用户资料
      if (response.user != null) {
        await _createUserProfile(
          userId: response.user!.id,
          email: email,
          username: username,
          fullName: fullName,
        );
      }

      return response;
    } catch (e) {
      LoggerUtil.error('Registration failed', tag: 'AuthService', error: e);
      rethrow;
    }
  }

  /// 用户登录
  /// [email] 邮箱地址
  /// [password] 密码
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      LoggerUtil.error('Login failed', tag: 'AuthService', error: e);
      rethrow;
    }
  }

  /// 用户登出
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      LoggerUtil.error('Logout failed', tag: 'AuthService', error: e);
      rethrow;
    }
  }

  /// 检查用户是否已登录
  bool isLoggedIn() {
    return _client.auth.currentUser != null;
  }

  /// 获取当前用户ID
  String? getCurrentUserId() {
    return _client.auth.currentUser?.id;
  }

  /// 获取当前用户
  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  /// 获取用户资料
  Future<ProfileModel?> getUserProfile([String? userId]) async {
    try {
      final targetUserId = userId ?? getCurrentUserId();
      if (targetUserId == null) return null;

      final response = await _client
          .from('profiles')
          .select()
          .eq('id', targetUserId)
          .single();

      return ProfileModel.fromJson(response);
    } catch (e) {
      LoggerUtil.error('Failed to get user profile', tag: 'AuthService', error: e);
      return null;
    }
  }

  /// 更新用户资料
  Future<bool> updateUserProfile(ProfileModel profile) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null || userId != profile.id) {
        throw Exception('无权限更新此用户资料');
      }

      await _client
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to update user profile', tag: 'AuthService', error: e);
      return false;
    }
  }

  /// 删除用户账户
  Future<bool> deleteAccount() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      // 删除用户资料
      await _client
          .from('profiles')
          .delete()
          .eq('id', userId);

      // 删除用户相关的提示词
      await _client
          .from('prompts')
          .delete()
          .eq('user_id', userId);

      // 删除用户账户（这需要服务端支持）
      // 注意：Supabase 不直接支持删除用户，需要通过 RPC 或管理 API
      
      return true;
    } catch (e) {
      LoggerUtil.error('Failed to delete account', tag: 'AuthService', error: e);
      return false;
    }
  }

  /// 重置密码
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      LoggerUtil.error('Failed to reset password', tag: 'AuthService', error: e);
      rethrow;
    }
  }

  /// 创建用户资料（私有方法）
  Future<void> _createUserProfile({
    required String userId,
    required String email,
    String? username,
    String? fullName,
  }) async {
    try {
      final profile = ProfileModel(
        id: userId,
        email: email,
        username: username ?? email.split('@')[0],
        fullName: fullName ?? '',
        bio: '',
        location: '',
        websiteUrl: '',
        avatarUrl: '',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      await _client
          .from('profiles')
          .insert(profile.toJson());
    } catch (e) {
      LoggerUtil.error('Failed to create user profile', tag: 'AuthService', error: e);
    }
  }

  /// 监听认证状态变化
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}