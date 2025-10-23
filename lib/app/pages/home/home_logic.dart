import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'home_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/models/tag_model.dart';
import '../../data/services/file_service.dart';
import '../../data/services/search_service.dart';
// 移除本地默认数据服务，完全使用云端模板
// import '../../data/services/default_data_service.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';
import '../../data/widgets/advanced_search_dialog.dart';
import '../../core/enums/app_enums.dart';
import '../../core/utils/logger_util.dart';
import '../../routes/app_pages.dart';

/// 主页逻辑控制器 - Home Logic Controller
/// 处理主页的所有业务逻辑
/// This class contains all business logic for the home page
/// 此类包含主页的所有业务逻辑，不定义状态变量
class HomeLogic extends GetxController {
  // 服务实例定义 - Service instances definition
  final FileService _fileService = FileService.to;
  final PromptService _promptService = PromptService.to;
  final AuthService _authService = AuthService.to;
  
  final HomeState state = HomeState();

  @override
  void onInit() {
    super.onInit();
    // 加载Prompt数据 - Load prompt data
    // This method loads all prompts when the controller is initialized
    // 当控制器初始化时加载所有Prompt数据
    loadPrompts();
  }

  @override
  void onClose() {
    // 释放资源 - Dispose resources
    // Clean up text controller to prevent memory leaks
    // 清理文本控制器以防止内存泄漏
    state.searchController.dispose();
    super.onClose();
  }

  /// 加载所有 Prompt - Load all prompts
  /// Fetches all prompts from Supabase and updates the UI
  /// 从Supabase获取所有Prompt并更新UI
  Future<void> loadPrompts() async {
    try {
      // 设置加载状态 - Set loading state
      state.isLoading = true;
      update();

      List<PromptModel> loadedPrompts = [];

      // 检查用户是否已登录 - Check if user is logged in
      if (AuthService.to.isLoggedIn()) {
        // 已登录用户：获取用户的提示词和公开提示词 - Logged in user: get user's prompts and public prompts
        final userId = AuthService.to.getCurrentUserId();
        final userPrompts = await PromptService.to.getUserPrompts(userId: userId!);
        final publicPrompts = await PromptService.to.getPublicPrompts(limit: 50);
        
        // 合并并去重 - Merge and deduplicate
        final allPrompts = <String, PromptModel>{};
        for (final prompt in userPrompts) {
          allPrompts[prompt.id] = prompt;
        }
        for (final prompt in publicPrompts) {
          allPrompts[prompt.id] = prompt;
        }
        loadedPrompts = allPrompts.values.toList();
      } else {
        // 未登录用户：仅获取公开提示词 - Not logged in: only get public prompts
        loadedPrompts = await PromptService.to.getPublicPrompts(limit: 100);
      }

      // 移除本地默认数据逻辑，完全使用云端模板
      // 如果云端没有数据，提示用户检查网络连接
      if (loadedPrompts.isEmpty) {
        Get.snackbar('提示', '暂无云端模板数据，请检查网络连接或联系管理员');
      }

      // 更新状态中的Prompt列表 - Update prompts list in state
      state.prompts = loadedPrompts;

      // 应用筛选条件 - Apply filters
      _applyFilters();
    } catch (e) {
      // 错误处理 - Error handling
      Get.snackbar('错误', '加载 Prompt 失败: $e');
      
      // 如果Supabase加载失败，尝试从本地文件加载 - If Supabase fails, try loading from local files
      try {
        final localPrompts = await _fileService.getAllPrompts();
        if (localPrompts.isNotEmpty) {
          state.prompts = localPrompts;
          _applyFilters();
          Get.snackbar('提示', '已从本地缓存加载数据');
        }
      } catch (localError) {
        LoggerUtil.error('Local loading also failed', tag: 'HomeLogic', error: localError);
      }
    } finally {
      // 清除加载状态 - Clear loading state
      state.isLoading = false;
      update();
    }
  }

  /// 搜索 Prompt - Search Prompts
  /// Performs search operation based on keyword input
  /// 基于关键词输入执行搜索操作
  void searchPrompts(String keyword) {
    // 更新搜索关键词状态 - Update search keyword state
    state.searchKeyword = keyword;

    // 如果关键词为空，显示所有筛选结果 - If keyword is empty, show all filtered results
    if (keyword.isEmpty) {
      _applyFilters();
      return;
    }

    // 执行搜索 - Perform search
    // SearchService.simpleSearch() is a utility method for text search
    // SearchService.simpleSearch()是用于文本搜索的工具方法
    final results = SearchService.simpleSearch(
      state.prompts, // Source list to search in - 要搜索的源列表
      keyword, // Search term - 搜索词
      caseSensitive: false, // Case insensitive search - 不区分大小写搜索
    );

    // 更新筛选结果 - Update filtered results
    state.filteredPrompts = results;
    update(); // Refresh UI with search results - 用搜索结果刷新UI
  }

  /// 清除搜索 - Clear search
  /// Resets search keyword and shows all filtered prompts
  /// 重置搜索关键词并显示所有筛选的Prompt
  void clearSearch() {
    state.searchKeyword = '';
    _applyFilters();
  }

  /// 清除筛选条件 - Clear Filters
  /// Resets all filter conditions to default state
  /// 将所有筛选条件重置为默认状态
  void clearFilters() {
    state.selectedTags.clear();
    state.selectedCategory = '';
    state.showFavoritesOnly = false;
    _applyFilters();
    update();
  }

  /// 设置分类筛选 - Set Category Filter
  /// Filters prompts by selected category
  /// 按选定分类筛选Prompt
  void setCategoryFilter(String category) {
    state.selectedCategory = category;
    _applyFilters();
    update();
  }

  /// 切换收藏筛选 - Toggle Favorite Filter
  /// Shows only favorited prompts when enabled
  /// 启用时仅显示收藏的Prompt
  void toggleFavoriteFilter() {
    state.showFavoritesOnly = !state.showFavoritesOnly;
    _applyFilters();
    update();
  }

  /// 设置标签筛选 - Set tag filter
  /// Filters prompts by selected tags
  /// 按选定标签筛选Prompt
  void setTagFilter(List<String> tags) {
    state.selectedTags = tags;
    _applyFilters();
  }

  /// 切换标签筛选 - Toggle tag filter
  /// Adds or removes a tag from the filter list
  /// 在筛选列表中添加或移除标签
  void toggleTagFilter(String tag) {
    if (state.selectedTags.contains(tag)) {
      state.selectedTags.remove(tag);
    } else {
      state.selectedTags.add(tag);
    }
    _applyFilters();
    update();
  }

  /// 设置排序类型 - Set Sort Type
  /// Changes the sorting method for prompt list
  /// 更改Prompt列表的排序方法
  void setSortType(SortType sortType) {
    state.sortType = sortType;
    _applyFilters();
    update();
  }

  /// 切换视图模式 - Toggle view mode
  /// Switches between list and grid view
  /// 在列表视图和网格视图之间切换
  void toggleViewMode() {
    state.viewMode =
        state.viewMode == ViewMode.list ? ViewMode.grid : ViewMode.list;
    update();
  }

  /// 切换搜索栏显示 - Toggle search bar visibility
  /// Shows or hides the search bar
  /// 显示或隐藏搜索栏
  void toggleSearchBar() {
    state.showSearchBar = !state.showSearchBar;
    if (!state.showSearchBar) {
      clearSearch();
    }
    update();
  }

  /// 应用筛选 - Apply filters
  /// Internal method to filter prompts based on current filter settings
  /// 内部方法，根据当前筛选设置筛选Prompt
  void _applyFilters() {
    // 从原始列表创建副本 - Create copy from original list
    var filtered = List<PromptModel>.from(state.prompts);

    // 应用收藏筛选 - Apply favorite filter
    // PromptModel.getIsFavorite() checks metadata for favorite status
    // PromptModel.getIsFavorite()检查元数据中的收藏状态
    if (state.showFavoritesOnly) {
      filtered = filtered.where((prompt) => prompt.getIsFavorite()).toList();
    }

    // 应用分类筛选 - Apply category filter
    // Filter by category if a specific category is selected
    // 如果选择了特定分类则按分类筛选
    if (state.selectedCategory.isNotEmpty && state.selectedCategory != '全部') {
      filtered = filtered
          .where((prompt) => prompt.category == state.selectedCategory)
          .toList();
    }

    // 应用标签筛选 - Apply tag filter
    // Filter prompts that contain all selected tags
    // 筛选包含所有选定标签的Prompt
    if (state.selectedTags.isNotEmpty) {
      filtered = filtered.where((prompt) {
        return state.selectedTags.every((tag) => prompt.tags.contains(tag));
      }).toList();
    }

    // 更新筛选结果 - Update filtered results
    state.filteredPrompts = filtered;

    // 应用排序 - Apply sorting
    _applySorting();
  }

  /// 应用排序 - Apply sorting
  /// Internal method to sort filtered prompts
  /// 内部方法对筛选后的Prompt进行排序
  void _applySorting() {
    switch (state.sortType) {
      case SortType.name:
      case SortType.titleAsc:
        // 按标题升序排序 - Sort by title ascending
        state.filteredPrompts.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortType.titleDesc:
        // 按标题降序排序 - Sort by title descending
        state.filteredPrompts.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SortType.dateCreated:
      case SortType.createdDesc:
        // 按创建时间降序排序 - Sort by creation time descending
        state.filteredPrompts
            .sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortType.createdAsc:
        // 按创建时间升序排序 - Sort by creation time ascending
        state.filteredPrompts
            .sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortType.lastUsed:
      case SortType.updatedDesc:
        // 按最后修改时间降序排序 - Sort by last modified time descending
        state.filteredPrompts
            .sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case SortType.updatedAsc:
        // 按最后修改时间升序排序 - Sort by last modified time ascending
        state.filteredPrompts
            .sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case SortType.sizeDesc:
        // 按内容长度降序排序 - Sort by content length descending
        state.filteredPrompts
            .sort((a, b) => b.content.length.compareTo(a.content.length));
        break;
    }
    update(); // Update UI after sorting - 排序后更新UI
  }

  /// 获取所有标签 - Get all tags
  /// Extracts unique tags from all prompts
  /// 从所有Prompt中提取唯一标签
  List<String> getAllTags() {
    final allTags = <String>{};
    for (final prompt in state.prompts) {
      allTags.addAll(prompt.tags);
    }
    return allTags.toList()..sort();
  }

  /// 获取所有分类 - Get all categories
  /// Extracts unique categories from all prompts
  /// 从所有Prompt中提取唯一分类
  List<String> getAllCategories() {
    final allCategories = <String>{};
    for (final prompt in state.prompts) {
      if (prompt.category.isNotEmpty) {
        allCategories.add(prompt.category);
      }
    }
    return allCategories.toList()..sort();
  }

  /// Extracts unique formats from all prompts
  /// 从所有Prompt中提取唯一格式
  List<String> getAllFormats() {
    final allFormats = <String>{};
    for (final prompt in state.prompts) {
      if (prompt.getFormat().isNotEmpty) {
        allFormats.add(prompt.getFormat());
      }
    }
    return allFormats.toList()..sort();
  }

  /// 切换 Prompt 收藏状态 - Toggle prompt favorite status
  /// Updates the favorite status of a specific prompt
  /// 更新特定Prompt的收藏状态
  Future<void> togglePromptFavorite(String promptId) async {
    try {
      // 查找Prompt索引 - Find prompt index
      final promptIndex = state.prompts.indexWhere((p) => p.id == promptId);
      if (promptIndex == -1) return;

      // 获取当前Prompt - Get current prompt
      final prompt = state.prompts[promptIndex];

      // 创建新的元数据副本 - Create new metadata copy
      final newMetadata = Map<String, dynamic>.from(prompt.metadata);
      newMetadata['isFavorite'] = !(prompt.metadata['isFavorite'] ?? false);

      // 创建更新后的Prompt实例 - Create updated prompt instance
      // Using constructor instead of copyWith for better compatibility
      // 使用构造函数而不是copyWith以获得更好的兼容性
      final updatedPrompt = PromptModel(
        id: prompt.id,
        userId: prompt.userId,
        title: prompt.title,
        content: prompt.content,
        tags: prompt.tags,
        category: prompt.category,
        description: prompt.description,
        createdAt: prompt.createdAt,
        updatedAt: DateTime.now(),
        versionNumber: prompt.versionNumber,
        filePath: prompt.filePath,
        fileFormat: prompt.fileFormat,
        metadata: newMetadata,
        usageCount: prompt.usageCount,
        templateVariables: prompt.templateVariables,
      );

      // 更新状态中的Prompt - Update prompt in state
      state.prompts[promptIndex] = updatedPrompt;
      _applyFilters();
      update();
    } catch (e) {
      Get.snackbar('错误', '更新收藏状态失败: $e');
    }
  }

  /// 删除 Prompt - Delete prompt
  /// Removes a prompt from storage and updates the list
  /// 从存储中删除Prompt并更新列表
  Future<void> deletePrompt(String promptId) async {
    try {
      // 调用文件服务API删除Prompt - Call file service API to delete prompt
      await _fileService.deletePrompt(promptId);

      // 从状态列表中移除 - Remove from state list
      state.prompts.removeWhere((p) => p.id == promptId);
      _applyFilters();
      Get.snackbar('成功', 'Prompt 已删除');
    } catch (e) {
      Get.snackbar('错误', '删除 Prompt 失败: $e');
    }
  }

  /// 复制 Prompt - Duplicate prompt
  /// Creates a copy of an existing prompt
  /// 创建现有Prompt的副本
  Future<void> duplicatePrompt(String promptId) async {
    try {
      // 查找原始Prompt - Find original prompt
      final originalPrompt = state.prompts.firstWhere((p) => p.id == promptId);

      // 创建新的 PromptModel 实例 - Create new PromptModel instance
      // Generate unique ID using timestamp - 使用时间戳生成唯一ID
      final duplicatedPrompt = PromptModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: originalPrompt.userId,
        title: '${originalPrompt.title} (副本)',
        content: originalPrompt.content,
        tags: originalPrompt.tags,
        category: originalPrompt.category,
        description: originalPrompt.description,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        versionNumber: 1,
        filePath: originalPrompt.filePath,
        fileFormat: originalPrompt.fileFormat,
        metadata: originalPrompt.metadata,
        usageCount: 0,
        templateVariables: originalPrompt.templateVariables,
      );

      // 调用文件服务API创建新Prompt - Call file service API to create new prompt
      await _fileService.createPrompt(
        title: duplicatedPrompt.title,
        content: duplicatedPrompt.content,
        tags: duplicatedPrompt.tags,
        category: duplicatedPrompt.category,
        description: duplicatedPrompt.description,
        fileFormat: duplicatedPrompt.fileFormat,
        metadata: duplicatedPrompt.metadata,
      );

      // 添加到状态列表 - Add to state list
      state.prompts.add(duplicatedPrompt);
      _applyFilters();
      Get.snackbar('成功', 'Prompt 已复制');
    } catch (e) {
      Get.snackbar('错误', '复制 Prompt 失败: $e');
    }
  }

  /// 进入选择模式 - Enter selection mode
  /// Enables multi-selection mode for batch operations
  /// 启用多选模式进行批量操作
  void enterSelectionMode() {
    state.isSelectionMode = true;
    state.selectedPromptIds.clear();
    update();
  }

  /// 退出选择模式 - Exit selection mode
  /// Disables multi-selection mode
  /// 禁用多选模式
  void exitSelectionMode() {
    state.isSelectionMode = false;
    state.selectedPromptIds.clear();
    update();
  }

  /// 切换Prompt选择状态 - Toggle prompt selection
  /// Adds or removes prompt from selection list
  /// 在选择列表中添加或移除Prompt
  void togglePromptSelection(String promptId) {
    if (state.selectedPromptIds.contains(promptId)) {
      state.selectedPromptIds.remove(promptId);
    } else {
      state.selectedPromptIds.add(promptId);
    }
    update();
  }

  /// 全选/取消全选 - Select all / Deselect all
  /// Selects or deselects all visible prompts
  /// 选择或取消选择所有可见的Prompt
  void toggleSelectAll() {
    if (state.selectedPromptIds.length == state.filteredPrompts.length) {
      // 如果已全选，则取消全选 - If all selected, deselect all
      state.selectedPromptIds.clear();
    } else {
      // 否则全选 - Otherwise select all
      state.selectedPromptIds = state.filteredPrompts.map((p) => p.id).toList();
    }
    update();
  }

  /// 批量删除选中的Prompt - Batch delete selected prompts
  /// Deletes all selected prompts
  /// 删除所有选中的Prompt
  Future<void> deleteSelectedPrompts() async {
    try {
      for (final promptId in state.selectedPromptIds) {
        await _fileService.deletePrompt(promptId);
        state.prompts.removeWhere((p) => p.id == promptId);
      }
      exitSelectionMode();
      _applyFilters();
      Get.snackbar('成功', '已删除 ${state.selectedPromptIds.length} 个 Prompt');
    } catch (e) {
      Get.snackbar('错误', '批量删除失败: $e');
    }
  }

  /// 显示高级搜索对话框 - Show advanced search dialog
  /// Opens advanced search dialog with more filter options
  /// 打开具有更多筛选选项的高级搜索对话框
  void showAdvancedSearch() {
    Get.dialog(
      AdvancedSearchDialog(
        availableCategories: getAllCategories(),
        availableFormats: getAllFormats(),
        availableTags: getAllTags()
            .map((tag) =>
                TagModel(name: tag, id: tag, createdAt: DateTime.now()))
            .toList(),
      ),
    ).then((filters) {
      if (filters != null) {
        // 应用高级搜索筛选 - Apply advanced search filters
        // This callback receives filter parameters from the dialog
        // 此回调从对话框接收筛选参数
        _applyAdvancedFilters(filters);
      }
    });
  }

  /// 应用高级筛选 - Apply advanced filters
  /// Internal method to apply complex filter combinations
  /// 内部方法应用复杂的筛选组合
  void _applyAdvancedFilters(Map<String, dynamic> filters) {
    // Implementation for advanced filtering logic
    // 高级筛选逻辑的实现
    // This would include date ranges, content length, etc.
    // 这将包括日期范围、内容长度等
    _applyFilters();
    update();
  }

  /// 新建Prompt - Create new prompt
  /// Navigates to prompt creation page
  /// 导航到Prompt创建页面
  void createPrompt() async {
    // 导航到编辑页面创建新的Prompt - Navigate to edit page to create new prompt
    final result = await Get.toNamed(Routes.edit);
    
    // 如果创建页面返回了新的Prompt，立即刷新列表并显示成功提示
    if (result != null && result is PromptModel) {
      await refreshData(); // 立即刷新数据列表
      
      // 显示创建成功提示 - Show creation success notification
      Get.snackbar(
        '创建成功', 
        '新 Prompt "${result.title}" 已创建并添加到列表中',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// 创建新Prompt的简化方法 - Simplified method for creating new prompt
  /// 为了保持与UI的兼容性，提供一个简化的方法名
  /// This method provides a simplified name for UI compatibility
  void createNewPrompt() async {
    try {
      // 导航到编辑页面创建新的Prompt
      final result = await Get.toNamed(Routes.edit, arguments: {
        'promptId': null,
        'prompt': null, // 新建时不传递Prompt对象
      });
      
      // 如果创建页面返回了新的Prompt，立即刷新列表并显示成功提示
      if (result != null && result is PromptModel) {
        await refreshData(); // 立即刷新数据列表
        
        // 显示创建成功提示 - Show creation success notification
        Get.snackbar(
          '创建成功', 
          'Prompt "${result.title}" 已创建',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // 添加错误处理和友好提示 - Add error handling and friendly notification
      Get.snackbar(
        '创建失败',
        '无法创建新的Prompt：${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// 编辑Prompt - Edit prompt
  /// Navigates to prompt editing page
  /// 导航到Prompt编辑页面
  void editPrompt(String promptId) async {
    try {
      // 查找要编辑的Prompt对象 - Find the prompt object to edit
      final promptToEdit = state.prompts.firstWhere(
        (prompt) => prompt.id == promptId,
        orElse: () => throw Exception('未找到指定的Prompt'),
      );
      
      // 使用GetX路由导航到编辑页面，传递完整的Prompt对象 - Navigate to edit page with complete prompt object
      final result = await Get.toNamed(Routes.edit, arguments: {
        'promptId': promptId,
        'prompt': promptToEdit, // 传递完整的Prompt对象确保数据完整性
      });
      
      // 如果编辑页面返回了更新的Prompt，立即刷新列表并显示成功提示
      if (result != null && result is PromptModel) {
        await refreshData(); // 立即刷新数据列表
        
        // 显示更新成功提示 - Show update success notification
        Get.snackbar(
          '更新成功', 
          'Prompt "${result.title}" 已更新',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // 添加错误处理和友好提示 - Add error handling and friendly notification
      Get.snackbar(
        '编辑失败',
        '无法编辑该Prompt：${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// 查看Prompt详情 - View prompt details
  /// Navigates to prompt detail page
  /// 导航到Prompt详情页面
  void viewPromptDetail(String promptId) {
    // 导航到专门的详情页面 - Navigate to dedicated detail page
    Get.toNamed(Routes.detail, parameters: {'id': promptId});
  }

  /// 刷新数据 - Refresh data
  /// Reloads all prompts from storage
  /// 从存储重新加载所有Prompt
  Future<void> refreshData() async {
    await loadPrompts();
  }

  /// 设置底部导航索引 - Set bottom navigation index
  /// Updates the current tab index
  /// 更新当前标签索引
  void setTabIndex(int index) {
    state.tabIndex = index;
    update();
  }
}
