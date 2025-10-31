import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/prompt_version_model.dart';

/// 版本管理页面状态
class VersionState {
  // --- 核心数据 ---
  /// 当前正在查看的 Prompt 的 ID
  final promptId = ''.obs;

  /// 该 Prompt 的所有版本历史记录
  final versions = <PromptVersionModel>[].obs;

  /// 用于 UI 显示的、经过筛选和排序的版本列表
  final filteredVersions = <PromptVersionModel>[].obs;

  /// 用户勾选的、用于对比的版本 ID 集合
  final selectedVersions = <String>{}.obs;

  // --- UI 状态 ---
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final isSearchVisible = false.obs;
  final searchQuery = ''.obs;

  /// 排序方式: 'time_desc', 'time_asc', 'version_desc', 'version_asc'
  final sortOrder = 'time_desc'.obs;

  // --- 控制器 ---
  final TextEditingController searchController = TextEditingController();

  /// 释放资源
  void dispose() {
    searchController.dispose();
  }
}
