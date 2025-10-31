import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prompt_manager/app/core/utils/Utils.dart';
import 'auth_state.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_pages.dart';
import '../home/home_logic.dart';
import '../profile/profile_logic.dart';

/// 认证页面逻辑控制器
///
/// 🎯 作用:
/// 处理所有与认证相关的用户交互和业务逻辑。
/// 它作为 View 和 Service 之间的桥梁。
class AuthLogic extends GetxController {
  final AuthState state = AuthState();

  @override
  void onClose() {
    // 页面销毁时，释放所有 TextEditingController，防止内存泄漏。
    debugPrint("AuthLogic: 销毁并释放控制器");
    state.emailController.dispose();
    state.passwordController.dispose();
    state.confirmPasswordController.dispose();
    state.usernameController.dispose();
    state.fullNameController.dispose();
    super.onClose();
  }

  /// 切换登录/注册模式
  void toggleAuthMode() {
    debugPrint("AuthLogic: 切换认证模式");
    state.isLoginMode.value = !state.isLoginMode.value;
    state.errorMessage.value = ''; // 切换模式时清空错误信息
    _clearControllers();
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    state.isPasswordVisible.value = !state.isPasswordVisible.value;
  }

  /// 切换确认密码可见性
  void toggleConfirmPasswordVisibility() {
    state.isConfirmPasswordVisible.value =
        !state.isConfirmPasswordVisible.value;
  }

  /// 用户登录
  Future<void> signIn() async {
    if (!_validateLoginForm()) return;

    // 💡 规范的异步操作流程
    try {
      state.isLoading.value = true; // 1. 开始加载
      state.errorMessage.value = ''; // 2. 清空旧错误

      debugPrint(
          "AuthLogic: 开始登录, email: ${state.emailController.text.trim()}");

      await AuthService.to.signIn(
        email: state.emailController.text.trim(),
        password: state.passwordController.text,
      );

      debugPrint("AuthLogic: 登录成功，准备跳转到主页");
      Get.offAllNamed(Routes.home);

      // 延迟执行以确保 HomeLogic 和 ProfileLogic 已经初始化
      Future.delayed(const Duration(milliseconds: 500), () {
        if (Get.isRegistered<HomeLogic>()) {
          Get.find<HomeLogic>().setTabIndex(3); // 切换到"我的"页面
        }
        if (Get.isRegistered<ProfileLogic>()) {
          Get.find<ProfileLogic>().refreshData(); // 强制刷新用户数据
        }
      });
    } catch (e) {
      // 3. 捕获 Service 抛出的异常
      debugPrint("AuthLogic: 登录失败 - 错误: $e");
      state.errorMessage.value =
          Utils.getErrorMessage(e.toString()); // 4. 设置错误信息以在UI上显示
    } finally {
      state.isLoading.value = false; // 5. 结束加载
    }
  }

  /// 用户注册
  Future<void> signUp() async {
    if (!_validateRegisterForm()) return;

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';

      debugPrint(
          "AuthLogic: 开始注册, email: ${state.emailController.text.trim()}");

      await AuthService.to.signUp(
        email: state.emailController.text.trim(),
        password: state.passwordController.text,
        username: state.usernameController.text.trim(),
        fullName: state.fullNameController.text.trim(),
      );

      Get.snackbar(
        '注册成功',
        '请检查您的邮箱以完成验证，然后登录。',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // 注册成功后自动切换到登录模式
      toggleAuthMode();
    } catch (e) {
      debugPrint("AuthLogic: 注册失败 - 错误: $e");
      state.errorMessage.value = Utils.getErrorMessage(e.toString());
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 忘记密码
  Future<void> forgotPassword() async {
    if (state.emailController.text.trim().isEmpty) {
      state.errorMessage.value = '请输入邮箱地址';
      return;
    }

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';

      await AuthService.to.resetPassword(state.emailController.text.trim());

      Get.snackbar(
        '邮件已发送',
        '密码重置链接已发送到您的邮箱，请查收。',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      state.errorMessage.value = Utils.getErrorMessage(e.toString());
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 跳过登录（游客模式）
  void skipLogin() {
    debugPrint("AuthLogic: 跳过登录，以游客身份进入");
    Get.offAllNamed(Routes.home);
  }

  /// 验证登录表单
  bool _validateLoginForm() {
    state.errorMessage.value = '';
    if (state.emailController.text.trim().isEmpty ||
        !GetUtils.isEmail(state.emailController.text.trim())) {
      state.errorMessage.value = '请输入有效的邮箱地址';
      return false;
    }
    if (state.passwordController.text.length < 6) {
      state.errorMessage.value = '密码长度至少为6位';
      return false;
    }
    return true;
  }

  /// 验证注册表单
  bool _validateRegisterForm() {
    if (!_validateLoginForm()) return false;
    if (state.passwordController.text != state.confirmPasswordController.text) {
      state.errorMessage.value = '两次输入的密码不一致';
      return false;
    }
    return true;
  }

  /// 清空所有输入框
  void _clearControllers() {
    state.emailController.clear();
    state.passwordController.clear();
    state.confirmPasswordController.clear();
    state.usernameController.clear();
    state.fullNameController.clear();
  }
}
