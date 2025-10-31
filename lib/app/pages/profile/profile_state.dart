import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/profile_model.dart';

/// 用户资料页面状态管理
class ProfileState {
  // --- 数据模型 ---
  final Rx<ProfileModel?> profile = Rx<ProfileModel?>(null);

  // --- 表单控制器 ---
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  // --- UI 状态 ---
  final isLoading = false.obs;
  final isEditing = false.obs;
  final isGuest = true.obs; // 默认是游客，直到加载数据后确认
  final errorMessage = ''.obs;

  // --- 统计数据 ---
  final totalPrompts = 0.obs;
  final totalLikes = 0.obs;
  final totalViews = 0.obs;
  final totalFavorites = 0.obs;
}
