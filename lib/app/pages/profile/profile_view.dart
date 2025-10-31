import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_logic.dart';
import 'profile_state.dart';

/// 用户资料页面视图
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // 确保 ProfileLogic 存在，如果不存在则创建
    final logic = Get.put(ProfileLogic());
    final state = logic.state;

    return Obx(() {
      if (state.isLoading.value &&
          state.profile.value == null &&
          !state.isGuest.value) {
        return const Center(
            child: CircularProgressIndicator(color: Colors.white));
      }

      if (state.isGuest.value) {
        return _buildGuestView(logic);
      }

      return RefreshIndicator(
        onRefresh: logic.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildProfileHeader(logic, state),
              const SizedBox(height: 24),
              // _buildStatsSection(logic, state), // 统计部分可以后续添加
              _buildProfileForm(logic, state),
              const SizedBox(height: 32),
              _buildActionButtons(logic, state),
            ],
          ),
        ),
      );
    });
  }

  /// 构建游客模式界面
  Widget _buildGuestView(ProfileLogic logic) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.no_accounts, size: 80, color: Colors.white70),
          const SizedBox(height: 24),
          const Text('您还未登录',
              style: TextStyle(fontSize: 22, color: Colors.white)),
          const SizedBox(height: 12),
          const Text('登录后可同步您的数据',
              style: TextStyle(fontSize: 16, color: Colors.white70)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: logic.goToLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
            ),
            child: const Text('立即登录 / 注册', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  /// 构建玻璃拟态卡片
  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: child,
        ),
      ),
    );
  }

  /// 构建资料头部
  Widget _buildProfileHeader(ProfileLogic logic, ProfileState state) {
    final profile = state.profile.value;
    return _buildGlassCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white.withOpacity(0.8),
            child: Text(
              profile?.username.isNotEmpty == true
                  ? profile!.username[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                  fontSize: 40,
                  color: Colors.blue,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            profile?.fullName ?? profile?.username ?? '匿名用户',
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            profile?.email ?? '未设置邮箱',
            style:
                TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  // ... [其他 build 方法，如 _buildProfileForm, _buildActionButtons 等，都需要应用 _buildGlassCard 或类似的玻璃拟态样式] ...

  Widget _buildProfileForm(ProfileLogic logic, ProfileState state) {
    return Obx(
      () => AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: state.isEditing.value
            ? _buildGlassCard(
                child: Column(
                  children: [
                    // ... [表单输入框] ...
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: logic.toggleEditMode,
                            child: const Text('取消'),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: logic.saveProfile,
                            child: const Text('保存'),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildActionButtons(ProfileLogic logic, ProfileState state) {
    return Column(
      children: [
        if (!state.isEditing.value)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: logic.toggleEditMode,
              icon: const Icon(Icons.edit),
              label: const Text('编辑资料'),
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: logic.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('退出登录'),
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white54)),
          ),
        ),
      ],
    );
  }
}
