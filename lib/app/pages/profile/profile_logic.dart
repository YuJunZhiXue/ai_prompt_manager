import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_state.dart';
import '../../data/models/profile_model.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_pages.dart';

/// 用户资料页面逻辑控制器
class ProfileLogic extends GetxController {
  final ProfileState state = ProfileState();
  StreamSubscription? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    debugPrint("ProfileLogic: 初始化");
    // 监听认证状态变化
    _authSubscription = AuthService.to.authStateChanges.listen((_) {
      debugPrint("ProfileLogic: 监听到认证状态变化，刷新数据");
      refreshData();
    });
    // 首次进入页面时加载数据
    refreshData();
  }

  @override
  void onClose() {
    debugPrint("ProfileLogic: 销毁");
    _authSubscription?.cancel();
    // 释放控制器
    state.usernameController.dispose();
    state.fullNameController.dispose();
    state.bioController.dispose();
    state.websiteController.dispose();
    state.locationController.dispose();
    super.onClose();
  }

  /// 刷新数据（核心加载方法）
  Future<void> refreshData() async {
    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      debugPrint("ProfileLogic: 开始刷新用户数据...");

      if (!AuthService.to.isLoggedIn()) {
        state.isGuest.value = true;
        state.profile.value = null;
        debugPrint("ProfileLogic: 用户未登录，进入游客模式");
      } else {
        state.isGuest.value = false;
        final profileData = await AuthService.to.getUserProfile();
        if (profileData != null) {
          state.profile.value = profileData;
          _fillControllersFromProfile();
          // await _loadUserStats(); // 加载统计数据
          debugPrint("ProfileLogic: 用户资料加载成功: ${profileData.username}");
        } else {
          // 已登录但获取资料失败，可能是网络问题或新用户资料尚未完全创建
          state.errorMessage.value = "无法加载用户资料，请稍后重试";
        }
      }
    } catch (e) {
      debugPrint("ProfileLogic: 刷新数据失败 - 错误: $e");
      state.errorMessage.value = "加载失败，请检查网络连接。";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 从 state.profile 填充表单控制器
  void _fillControllersFromProfile() {
    final p = state.profile.value;
    if (p != null) {
      state.usernameController.text = p.username;
      state.fullNameController.text = p.fullName;
      state.bioController.text = p.bio;
      state.websiteController.text = p.websiteUrl;
      state.locationController.text = p.location;
    }
  }

  /// 切换编辑模式
  void toggleEditMode() {
    state.isEditing.value = !state.isEditing.value;
    // 如果退出编辑模式，则恢复原始数据
    if (!state.isEditing.value) {
      _fillControllersFromProfile();
    }
    state.errorMessage.value = '';
  }

  /// 保存用户资料
  Future<void> saveProfile() async {
    // ... [表单验证逻辑] ...

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      debugPrint("ProfileLogic: 保存用户资料...");

      final p = state.profile.value;
      if (p == null) throw Exception("无法保存，用户资料为空");

      // 💡 移除 copyWith: 手动创建新实例
      final updatedProfile = ProfileModel(
        id: p.id,
        email: p.email,
        username: state.usernameController.text.trim(),
        fullName: state.fullNameController.text.trim(),
        bio: state.bioController.text.trim(),
        websiteUrl: state.websiteController.text.trim(),
        location: state.locationController.text.trim(),
        avatarUrl: p.avatarUrl,
        createdAt: p.createdAt,
        updatedAt: DateTime.now(),
      );

      await AuthService.to.updateUserProfile(updatedProfile);

      state.profile.value = updatedProfile;
      state.isEditing.value = false;
      Get.snackbar('成功', '资料更新成功',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      state.errorMessage.value = "更新失败: $e";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 跳转到登录页面
  void goToLogin() {
    Get.toNamed(Routes.auth);
  }

  /// 退出登录
  Future<void> signOut() async {
    try {
      await AuthService.to.signOut();
      // 登出后，authStateChanges 监听会自动触发 refreshData，UI 会自动更新为游客模式
      Get.snackbar('成功', '已退出登录');
    } catch (e) {
      Get.snackbar('错误', '退出登录失败: $e');
    }
  }
}
