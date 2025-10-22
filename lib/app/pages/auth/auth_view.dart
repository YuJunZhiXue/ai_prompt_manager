import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_logic.dart';

/// 认证页面视图
class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthLogic>(
      init: AuthLogic(),
      builder: (logic) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  _buildHeader(logic),
                  const SizedBox(height: 40),
                  _buildForm(logic),
                  const SizedBox(height: 24),
                  _buildActionButton(logic),
                  const SizedBox(height: 16),
                  _buildSecondaryActions(logic),
                  const SizedBox(height: 24),
                  _buildSkipButton(logic),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 构建页面头部
  Widget _buildHeader(AuthLogic logic) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.blue[600],
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.auto_awesome,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'AI 提示词管理器',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          logic.state.isLoginMode ? '欢迎回来' : '创建新账户',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  /// 构建表单
  Widget _buildForm(AuthLogic logic) {
    return Column(
      children: [
        // 错误信息显示
        if (logic.state.errorMessage.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Text(
              logic.state.errorMessage,
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 14,
              ),
            ),
          ),

        // 邮箱输入框
        _buildTextField(
          controller: logic.state.emailController,
          label: '邮箱',
          hint: '请输入邮箱地址',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
        ),
        const SizedBox(height: 16),

        // 注册模式下的额外字段
        if (!logic.state.isLoginMode) ...[
          _buildTextField(
            controller: logic.state.usernameController,
            label: '用户名（可选）',
            hint: '请输入用户名',
            prefixIcon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: logic.state.fullNameController,
            label: '姓名（可选）',
            hint: '请输入姓名',
            prefixIcon: Icons.badge_outlined,
          ),
          const SizedBox(height: 16),
        ],

        // 密码输入框
        _buildTextField(
          controller: logic.state.passwordController,
          label: '密码',
          hint: '请输入密码',
          obscureText: !logic.state.isPasswordVisible,
          prefixIcon: Icons.lock_outline,
          suffixIcon: IconButton(
            icon: Icon(
              logic.state.isPasswordVisible
                  ? Icons.visibility_off
                  : Icons.visibility,
            ),
            onPressed: logic.togglePasswordVisibility,
          ),
        ),

        // 注册模式下的确认密码
        if (!logic.state.isLoginMode) ...[
          const SizedBox(height: 16),
          _buildTextField(
            controller: logic.state.confirmPasswordController,
            label: '确认密码',
            hint: '请再次输入密码',
            obscureText: !logic.state.isConfirmPasswordVisible,
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                logic.state.isConfirmPasswordVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: logic.toggleConfirmPasswordVisibility,
            ),
          ),
        ],
      ],
    );
  }

  /// 构建输入框
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon, color: Colors.grey[500]),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[600]!),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  /// 构建主要操作按钮
  Widget _buildActionButton(AuthLogic logic) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: logic.state.isLoading
            ? null
            : (logic.state.isLoginMode ? logic.signIn : logic.signUp),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: logic.state.isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                logic.state.isLoginMode ? '登录' : '注册',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  /// 构建次要操作
  Widget _buildSecondaryActions(AuthLogic logic) {
    return Column(
      children: [
        // 忘记密码（仅登录模式显示）
        if (logic.state.isLoginMode)
          TextButton(
            onPressed: logic.state.isLoading ? null : logic.forgotPassword,
            child: Text(
              '忘记密码？',
              style: TextStyle(
                color: Colors.blue[600],
                fontSize: 14,
              ),
            ),
          ),

        // 切换登录/注册模式
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              logic.state.isLoginMode ? '还没有账户？' : '已有账户？',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: logic.state.isLoading ? null : logic.toggleAuthMode,
              child: Text(
                logic.state.isLoginMode ? '立即注册' : '立即登录',
                style: TextStyle(
                  color: Colors.blue[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 构建跳过按钮
  Widget _buildSkipButton(AuthLogic logic) {
    return TextButton(
      onPressed: logic.state.isLoading ? null : logic.skipLogin,
      child: Text(
        '跳过登录，以游客身份使用',
        style: TextStyle(
          color: Colors.grey[500],
          fontSize: 14,
        ),
      ),
    );
  }
}