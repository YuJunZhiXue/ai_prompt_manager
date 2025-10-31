import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_logic.dart';
import 'auth_state.dart';

/// 认证页面视图
class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    // 使用 Get.put() 来创建和注册 AuthLogic 实例
    final logic = Get.put(AuthLogic());
    final state = logic.state;

    return Scaffold(
      // 设置背景为透明，让底层的渐变背景可见
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 玻璃拟态的渐变背景
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A82FB), Color(0xFFFC5C7D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // 主要内容
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildGlassCard(context, logic, state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建玻璃拟态卡片
  Widget _buildGlassCard(
      BuildContext context, AuthLogic logic, AuthState state) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border:
                Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(logic, state),
              const SizedBox(height: 32),
              _buildForm(logic, state),
              const SizedBox(height: 24),
              _buildActionButton(logic, state),
              const SizedBox(height: 16),
              _buildSecondaryActions(logic, state),
              const SizedBox(height: 16),
              _buildSkipButton(logic),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建头部
  Widget _buildHeader(AuthLogic logic, AuthState state) {
    return Obx(() => Column(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.white, size: 48),
            const SizedBox(height: 16),
            Text(
              state.isLoginMode.value ? '欢迎回来' : '创建新账户',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ));
  }

  /// 构建表单
  Widget _buildForm(AuthLogic logic, AuthState state) {
    return Obx(() => Column(
          children: [
            // 错误信息
            if (state.errorMessage.value.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  state.errorMessage.value,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),

            // 邮箱输入框
            _buildTextField(
              controller: state.emailController,
              hint: '邮箱',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 16),

            // 注册模式下的额外字段
            if (!state.isLoginMode.value) ...[
              _buildTextField(
                controller: state.usernameController,
                hint: '用户名 (可选)',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
            ],

            // 密码输入框
            _buildTextField(
              controller: state.passwordController,
              hint: '密码',
              obscureText: !state.isPasswordVisible.value,
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  state.isPasswordVisible.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.white70,
                ),
                onPressed: logic.togglePasswordVisibility,
              ),
            ),

            // 确认密码
            if (!state.isLoginMode.value) ...[
              const SizedBox(height: 16),
              _buildTextField(
                controller: state.confirmPasswordController,
                hint: '确认密码',
                obscureText: !state.isConfirmPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    state.isConfirmPasswordVisible.value
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: logic.toggleConfirmPasswordVisibility,
                ),
              ),
            ],
          ],
        ));
  }

  /// 构建输入框 (玻璃拟态样式)
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(prefixIcon, color: Colors.white70),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Colors.white.withOpacity(0.5), width: 1.5),
        ),
      ),
    );
  }

  /// 构建主要操作按钮
  Widget _buildActionButton(AuthLogic logic, AuthState state) {
    return Obx(() => SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: state.isLoading.value
                ? null
                : (state.isLoginMode.value ? logic.signIn : logic.signUp),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFFC5C7D),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: state.isLoading.value
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    state.isLoginMode.value ? '登 录' : '注 册',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ));
  }

  /// 构建次要操作
  Widget _buildSecondaryActions(AuthLogic logic, AuthState state) {
    return Obx(() => Column(
          children: [
            if (state.isLoginMode.value)
              TextButton(
                onPressed: state.isLoading.value ? null : logic.forgotPassword,
                child: const Text('忘记密码?',
                    style: TextStyle(color: Colors.white70)),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.isLoginMode.value ? '还没有账户？' : '已有账户？',
                  style: const TextStyle(color: Colors.white70),
                ),
                TextButton(
                  onPressed:
                      state.isLoading.value ? null : logic.toggleAuthMode,
                  child: Text(
                    state.isLoginMode.value ? '立即注册' : '立即登录',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  /// 构建跳过按钮
  Widget _buildSkipButton(AuthLogic logic) {
    return TextButton(
      onPressed: logic.skipLogin,
      child: const Text(
        '以游客身份使用',
        style: TextStyle(
            color: Colors.white54, decoration: TextDecoration.underline),
      ),
    );
  }
}
