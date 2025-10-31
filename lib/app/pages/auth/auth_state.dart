import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 认证页面状态管理 - 纯数据类
///
/// 🎯 作用:
/// 使用 GetX 的响应式变量 (.obs) 来管理所有 UI 状态。
/// 当这些变量的值发生变化时，UI 会自动更新，无需手动调用 `update()`。
class AuthState {
  // --- 表单控制器 ---
  // TextEditingController 本身就是可监听的，所以不需要 .obs
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();

  // --- UI 状态 ---
  // 使用 .obs 将这些变量变为响应式

  /// 是否为登录模式 (true: 登录, false: 注册)
  final isLoginMode = true.obs;

  /// 是否正在加载 (例如，点击登录/注册后等待服务器响应)
  final isLoading = false.obs;

  /// 密码是否可见
  final isPasswordVisible = false.obs;

  /// 确认密码是否可见
  final isConfirmPasswordVisible = false.obs;

  /// 用于在 UI 上显示的错误信息
  final errorMessage = ''.obs;
}
