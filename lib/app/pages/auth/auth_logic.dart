
import 'package:get/get.dart';
import 'auth_state.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_pages.dart';

/// 认证页面逻辑控制器
class AuthLogic extends GetxController {
  final AuthState state = AuthState();

  @override
  void onClose() {
    state.emailController.dispose();
    state.passwordController.dispose();
    state.confirmPasswordController.dispose();
    state.usernameController.dispose();
    state.fullNameController.dispose();
    super.onClose();
  }

  /// 切换登录/注册模式
  void toggleAuthMode() {
    state.isLoginMode = !state.isLoginMode;
    state.errorMessage = '';
    _clearControllers();
    update();
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    state.isPasswordVisible = !state.isPasswordVisible;
    update();
  }

  /// 切换确认密码可见性
  void toggleConfirmPasswordVisibility() {
    state.isConfirmPasswordVisible = !state.isConfirmPasswordVisible;
    update();
  }

  /// 用户登录
  Future<void> signIn() async {
    if (!_validateLoginForm()) return;

    try {
      state.isLoading = true;
      state.errorMessage = '';
      update();

      final response = await AuthService.to.signIn(
        email: state.emailController.text.trim(),
        password: state.passwordController.text,
      );

      if (response.user != null) {
        Get.snackbar('成功', '登录成功');
        Get.offAllNamed(Routes.home);
      } else {
        state.errorMessage = '登录失败，请检查邮箱和密码';
      }
    } catch (e) {
      state.errorMessage = _getErrorMessage(e.toString());
    } finally {
      state.isLoading = false;
      update();
    }
  }

  /// 用户注册
  Future<void> signUp() async {
    if (!_validateRegisterForm()) return;

    try {
      state.isLoading = true;
      state.errorMessage = '';
      update();

      final response = await AuthService.to.signUp(
        email: state.emailController.text.trim(),
        password: state.passwordController.text,
        username: state.usernameController.text.trim().isEmpty 
            ? null 
            : state.usernameController.text.trim(),
        fullName: state.fullNameController.text.trim().isEmpty 
            ? null 
            : state.fullNameController.text.trim(),
      );

      if (response.user != null) {
        Get.snackbar('成功', '注册成功，请查看邮箱验证链接');
        // 注册成功后切换到登录模式
        state.isLoginMode = true;
        _clearControllers();
        update();
      } else {
        state.errorMessage = '注册失败，请重试';
      }
    } catch (e) {
      state.errorMessage = _getErrorMessage(e.toString());
    } finally {
      state.isLoading = false;
      update();
    }
  }

  /// 忘记密码
  Future<void> forgotPassword() async {
    if (state.emailController.text.trim().isEmpty) {
      state.errorMessage = '请输入邮箱地址';
      update();
      return;
    }

    try {
      state.isLoading = true;
      state.errorMessage = '';
      update();

      await AuthService.to.resetPassword(state.emailController.text.trim());
      Get.snackbar('成功', '密码重置邮件已发送，请查看邮箱');
    } catch (e) {
      state.errorMessage = _getErrorMessage(e.toString());
    } finally {
      state.isLoading = false;
      update();
    }
  }

  /// 跳过登录（游客模式）
  void skipLogin() {
    Get.offAllNamed(Routes.home);
  }

  /// 验证登录表单
  bool _validateLoginForm() {
    if (state.emailController.text.trim().isEmpty) {
      state.errorMessage = '请输入邮箱地址';
      update();
      return false;
    }

    if (!GetUtils.isEmail(state.emailController.text.trim())) {
      state.errorMessage = '请输入有效的邮箱地址';
      update();
      return false;
    }

    if (state.passwordController.text.isEmpty) {
      state.errorMessage = '请输入密码';
      update();
      return false;
    }

    if (state.passwordController.text.length < 6) {
      state.errorMessage = '密码长度至少6位';
      update();
      return false;
    }

    return true;
  }

  /// 验证注册表单
  bool _validateRegisterForm() {
    if (!_validateLoginForm()) return false;

    if (state.passwordController.text != state.confirmPasswordController.text) {
      state.errorMessage = '两次输入的密码不一致';
      update();
      return false;
    }

    return true;
  }

  /// 清空输入框
  void _clearControllers() {
    state.emailController.clear();
    state.passwordController.clear();
    state.confirmPasswordController.clear();
    state.usernameController.clear();
    state.fullNameController.clear();
  }

  /// 获取错误信息
  String _getErrorMessage(String error) {
    if (error.contains('Invalid login credentials')) {
      return '邮箱或密码错误';
    } else if (error.contains('User already registered')) {
      return '该邮箱已被注册';
    } else if (error.contains('Password should be at least 6 characters')) {
      return '密码长度至少6位';
    } else if (error.contains('Unable to validate email address')) {
      return '邮箱格式不正确';
    } else if (error.contains('Email not confirmed')) {
      return '请先验证邮箱';
    } else if (error.contains('Too many requests')) {
      return '请求过于频繁，请稍后再试';
    } else {
      return '操作失败，请重试';
    }
  }
}