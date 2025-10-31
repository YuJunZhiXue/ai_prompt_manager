import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/prompt_model.dart';
import '../../core/enums/app_enums.dart';

/// 主页状态类 - Home State Class
///
/// 🎯 作用:
/// 使用 .obs 响应式变量管理主页的所有 UI 状态。
class HomeState {
  // --- 搜索与筛选 ---
  final TextEditingController searchController = TextEditingController();
  final searchKeyword = ''.obs;
  final selectedTags = <String>{}.obs; // 使用 Set 可以自动去重
  final selectedCategory = ''.obs;
  final showFavoritesOnly = false.obs;

  // --- 列表控制 ---
  final sortType = SortType.updatedDesc.obs;
  final viewMode = ViewMode.list.obs;
  final showSearchBar = false.obs;

  // --- 数据与加载状态 ---
  final isLoading = true.obs; // 初始为 true，因为一进入页面就要加载
  final errorMessage = ''.obs;
  final allPrompts = <PromptModel>[].obs; // 存储从服务器获取的原始列表
  final filteredPrompts = <PromptModel>[].obs; // 用于在 UI 上显示的列表

  // --- 多选模式 ---
  final isSelectionMode = false.obs;
  final selectedPromptIds = <String>{}.obs;

  // --- 底部导航 ---
  final tabIndex = 0.obs;
}
