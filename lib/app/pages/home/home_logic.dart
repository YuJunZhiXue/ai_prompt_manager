import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/search_service.dart';
import '../../core/enums/app_enums.dart';
import '../../routes/app_pages.dart';

/// 主页逻辑控制器 - Home Logic Controller
class HomeLogic extends GetxController {
  final HomeState state = HomeState();

  @override
  void onInit() {
    super.onInit();
    debugPrint("HomeLogic: 初始化");
    loadAllData();
    // 添加监听器，当搜索框文本变化时自动执行搜索
    state.searchController.addListener(() {
      if (state.searchKeyword.value != state.searchController.text) {
        state.searchKeyword.value = state.searchController.text;
        _applyFiltersAndSort();
      }
    });
  }

  @override
  void onClose() {
    debugPrint("HomeLogic: 销毁");
    state.searchController.dispose();
    super.onClose();
  }

  Future<void> loadAllData() async {
    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      debugPrint("HomeLogic: 开始加载所有 prompts...");

      List<PromptModel> loadedPrompts;
      if (AuthService.to.isLoggedIn()) {
        debugPrint("HomeLogic: 用户已登录，加载用户和公共 prompts");
        final userPrompts = await PromptService.to.getUserPrompts();
        // ✨ FIX: 调用补全的 getPublicPrompts 方法
        final publicPrompts =
            await PromptService.to.getPublicPrompts(limit: 50);
        final allPromptsMap = {for (var p in userPrompts) p.id: p};
        for (var p in publicPrompts) {
          allPromptsMap.putIfAbsent(p.id, () => p);
        }
        loadedPrompts = allPromptsMap.values.toList();
      } else {
        debugPrint("HomeLogic: 用户未登录，仅加载公共 prompts");
        // ✨ FIX: 调用补全的 getPublicPrompts 方法
        loadedPrompts = await PromptService.to.getPublicPrompts(limit: 100);
      }

      state.allPrompts.assignAll(loadedPrompts);
      debugPrint("HomeLogic: 加载完成, 共 ${loadedPrompts.length} 条 prompts");
      _applyFiltersAndSort();
    } catch (e) {
      debugPrint("HomeLogic: 加载 prompts 失败 - 错误: $e");
      state.errorMessage.value = "数据加载失败，请检查网络后重试。";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 刷新数据
  Future<void> refreshData() async {
    debugPrint("HomeLogic: 手动刷新数据...");
    await loadAllData();
  }

  /// 核心方法：应用所有筛选和排序
  void _applyFiltersAndSort() {
    debugPrint("HomeLogic: 应用筛选和排序...");
    var filtered = List<PromptModel>.from(state.allPrompts);

    // 1. 收藏筛选
    if (state.showFavoritesOnly.value) {
      filtered =
          filtered.where((p) => p.metadata['isFavorite'] == true).toList();
    }

    // 2. 分类筛选
    if (state.selectedCategory.value.isNotEmpty) {
      filtered = filtered
          .where((p) => p.category == state.selectedCategory.value)
          .toList();
    }

    // 3. 标签筛选
    if (state.selectedTags.isNotEmpty) {
      filtered = filtered
          .where((p) => state.selectedTags.every((tag) => p.tags.contains(tag)))
          .toList();
    }

    // 4. 关键词搜索
    if (state.searchKeyword.value.isNotEmpty) {
      filtered =
          SearchService.simpleSearch(filtered, state.searchKeyword.value);
    }

    // 5. 排序
    switch (state.sortType.value) {
      case SortType.updatedDesc:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case SortType.createdDesc:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortType.titleAsc:
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortType.titleDesc:
        filtered.sort((a, b) => b.title.compareTo(a.title));
        break;
      default:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    state.filteredPrompts.assignAll(filtered);
    debugPrint("HomeLogic: 筛选排序后剩余 ${filtered.length} 条");
  }

  // --- UI交互方法 ---

  void setTabIndex(int index) {
    state.tabIndex.value = index;
  }

  void toggleViewMode() {
    state.viewMode.value =
        state.viewMode.value == ViewMode.list ? ViewMode.grid : ViewMode.list;
  }

  void toggleSearchBar() {
    state.showSearchBar.value = !state.showSearchBar.value;
    if (!state.showSearchBar.value) {
      state.searchController.clear();
    }
  }

  void onSortChanged(SortType newSortType) {
    state.sortType.value = newSortType;
    _applyFiltersAndSort();
  }

  void onTagToggle(String tag) {
    if (state.selectedTags.contains(tag)) {
      state.selectedTags.remove(tag);
    } else {
      state.selectedTags.add(tag);
    }
    _applyFiltersAndSort();
  }

  void createNewPrompt() async {
    final result = await Get.toNamed(Routes.edit);
    if (result is PromptModel) {
      debugPrint("HomeLogic: 接收到新创建的 prompt, 刷新列表");
      refreshData();
    }
  }

  void viewPromptDetail(String promptId) {
    Get.toNamed('${Routes.detail}/$promptId');
  }

  void editPrompt(String promptId) async {
    final result = await Get.toNamed('${Routes.edit}/$promptId');
    if (result == true) {
      // 假设编辑页成功后返回 true
      debugPrint("HomeLogic: 接收到编辑成功的信号, 刷新列表");
      refreshData();
    }
  }

  Future<void> deletePrompt(String promptId) async {
    // ... [删除逻辑，调用 service，成功后刷新列表] ...
  }

  // --- 多选模式逻辑 ---
  void enterSelectionMode(String initialPromptId) {
    state.isSelectionMode.value = true;
    state.selectedPromptIds.add(initialPromptId);
  }

  void exitSelectionMode() {
    state.isSelectionMode.value = false;
    state.selectedPromptIds.clear();
  }

  void togglePromptSelection(String promptId) {
    if (state.selectedPromptIds.contains(promptId)) {
      state.selectedPromptIds.remove(promptId);
    } else {
      state.selectedPromptIds.add(promptId);
    }
  }

  void toggleSelectAll() {
    if (state.selectedPromptIds.length == state.filteredPrompts.length) {
      state.selectedPromptIds.clear();
    } else {
      state.selectedPromptIds
          .assignAll(state.filteredPrompts.map((p) => p.id).toSet());
    }
  }
}
