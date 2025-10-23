import 'package:flutter/material.dart';
import '../../data/models/profile_model.dart';

/// 用户资料页面状态管理
class ProfileState {
  // 用户资料数据
  ProfileModel? profile;
  
  // 表单控制器
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  
  // 页面状态
  bool isLoading = false;
  bool isEditing = false;
  bool isGuest = false; // 游客模式标识
  String errorMessage = '';
  
  // 统计数据
  int totalPrompts = 0;
  int totalLikes = 0;
  int totalViews = 0;
  int totalFavorites = 0;
}