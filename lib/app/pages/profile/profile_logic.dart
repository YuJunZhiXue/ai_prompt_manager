import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/profile_model.dart';
import 'profile_state.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/prompt_service.dart';
import '../../core/utils/logger_util.dart';
import '../../routes/app_pages.dart';

/// 用户资料页面逻辑控制器
class ProfileLogic extends GetxController {
  final ProfileState state = ProfileState();

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
  }

  @override
  void onClose() {
    state.usernameController.dispose();
    state.fullNameController.dispose();
    state.bioController.dispose();
    state.websiteController.dispose();
    state.locationController.dispose();
    super.onClose();
  }

  /// 加载用户资料
  Future<void> _loadUserProfile() async {
    try {
      state.isLoading = true;
      state.errorMessage = '';
      update();

      // 检查用户是否登录 - 如果未登录，显示游客模式界面
      if (!AuthService.to.isLoggedIn()) {
        state.isGuest = true;
        state.isLoading = false;
        update();
        return;
      }

      // 获取用户资料
      state.isGuest = false;
      final profile = await AuthService.to.getUserProfile();
      if (profile != null) {
        state.profile = profile;
        _fillControllers();
        await _loadUserStats();
      }
    } catch (e) {
      state.errorMessage = '加载用户资料失败：${e.toString()}';
    } finally {
      state.isLoading = false;
      update();
    }
  }

  /// 填充表单控制器
  void _fillControllers() {
    if (state.profile != null) {
      state.usernameController.text = state.profile!.username;
      state.fullNameController.text = state.profile!.fullName;
      state.bioController.text = state.profile!.bio;
      state.websiteController.text = state.profile!.websiteUrl;
      state.locationController.text = state.profile!.location;
    }
  }

  /// 加载用户统计数据
  Future<void> _loadUserStats() async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId != null) {
        final userPrompts = await PromptService.to.getUserPrompts(userId: userId);
        state.totalPrompts = userPrompts.length;
        
        // 计算总点赞数、浏览数、收藏数
        state.totalLikes = userPrompts.fold(0, (sum, prompt) => sum + prompt.likeCount);
        state.totalViews = userPrompts.fold(0, (sum, prompt) => sum + prompt.viewCount);
        state.totalFavorites = userPrompts.fold(0, (sum, prompt) => sum + prompt.favoriteCount);
      }
    } catch (e) {
      LoggerUtil.error('Failed to load user statistics', tag: 'ProfileLogic', error: e);
    }
  }

  /// 切换编辑模式
  void toggleEditMode() {
    state.isEditing = !state.isEditing;
    if (!state.isEditing) {
      // 取消编辑时恢复原始数据
      _fillControllers();
    }
    state.errorMessage = '';
    update();
  }

  /// 保存用户资料
  Future<void> saveProfile() async {
    if (!_validateForm()) return;

    try {
      state.isLoading = true;
      state.errorMessage = '';
      update();

      final updatedProfile = _buildUpdatedProfile();
      final result = await AuthService.to.updateUserProfile(updatedProfile);
      
      if (result) {
        state.profile = updatedProfile;
        state.isEditing = false;
        Get.snackbar('成功', '资料更新成功');
      } else {
        state.errorMessage = '更新失败，请重试';
      }
    } catch (e) {
      state.errorMessage = '更新失败：${e.toString()}';
    } finally {
      state.isLoading = false;
      update();
    }
  }

  /// 验证表单
  bool _validateForm() {
    final username = state.usernameController.text.trim();
    
    if (username.isNotEmpty && username.length < 3) {
      state.errorMessage = '用户名长度至少3位';
      update();
      return false;
    }

    if (username.isNotEmpty && !RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      state.errorMessage = '用户名只能包含字母、数字和下划线';
      update();
      return false;
    }

    final website = state.websiteController.text.trim();
    if (website.isNotEmpty && !GetUtils.isURL(website)) {
      state.errorMessage = '请输入有效的网站地址';
      update();
      return false;
    }

    return true;
  }

  /// 跳转到登录页面
  void goToLogin() {
    Get.toNamed(Routes.auth);
  }

  /// 退出登录
  Future<void> signOut() async {
    try {
      await AuthService.to.signOut();
      state.isGuest = true;
      state.profile = null;
      update();
      Get.snackbar('成功', '已退出登录');
    } catch (e) {
      Get.snackbar('错误', '退出登录失败：${e.toString()}');
    }
  }

  /// 删除账户
  Future<void> deleteAccount() async {
    // 显示确认对话框
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('删除账户'),
        content: const Text('确定要删除账户吗？此操作不可撤销，所有数据将被永久删除。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        state.isLoading = true;
        update();

        await AuthService.to.deleteAccount();
        Get.offAllNamed(Routes.auth);
        Get.snackbar('成功', '账户已删除');
      } catch (e) {
        state.errorMessage = '删除账户失败：${e.toString()}';
        Get.snackbar('错误', '删除账户失败：${e.toString()}');
      } finally {
        state.isLoading = false;
        update();
      }
    }
  }

  /// 构建更新后的用户资料对象
  ProfileModel _buildUpdatedProfile() {
    return ProfileModel(
      id: state.profile!.id,
      email: state.profile!.email,
      username: _getUpdatedValue(state.usernameController.text, state.profile!.username),
      fullName: _getUpdatedValue(state.fullNameController.text, state.profile!.fullName),
      bio: _getUpdatedValue(state.bioController.text, state.profile!.bio),
      websiteUrl: _getUpdatedValue(state.websiteController.text, state.profile!.websiteUrl),
      location: _getUpdatedValue(state.locationController.text, state.profile!.location),
      avatarUrl: state.profile!.avatarUrl,
      createdAt: state.profile!.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  /// 获取更新后的值，如果新值为空则使用原值
  String _getUpdatedValue(String newValue, String? originalValue) {
    final trimmedValue = newValue.trim();
    return trimmedValue.isEmpty ? (originalValue ?? '') : trimmedValue;
  }

  /// 刷新页面数据
  Future<void> refreshData() async {
    await _loadUserProfile();
  }

  /// 选择头像图片
  Future<void> pickImage() async {
    // TODO: 实现图片选择功能
    Get.snackbar('提示', '图片上传功能暂未实现');
  }
}