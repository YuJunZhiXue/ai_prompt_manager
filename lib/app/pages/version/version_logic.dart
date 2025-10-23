import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'version_state.dart';
import '../../data/services/prompt_service.dart';
import '../../core/utils/logger_util.dart';

/// 版本管理逻辑控制器 - Version Management Logic Controller
/// 处理版本历史的业务逻辑，包括版本对比、回滚、导出等功能
class VersionLogic extends GetxController {
  // 服务实例定义 - Service instances definition
  final PromptService _promptService = PromptService.to;
  
  final VersionState state = VersionState();

  @override
  void onInit() {
    super.onInit();
    state.promptId = Get.parameters['id'];
    _initializeData();
  }

  /// 初始化数据 - Initialize Data
  void _initializeData() {
    if (state.promptId != null) {
      loadVersionHistory();
    }
  }

  /// 加载版本历史 - Load Version History
  Future<void> loadVersionHistory() async {
    if (state.promptId == null) return;
    
    try {
      state.isLoading = true;
      
      // 从Supabase获取版本历史数据
      final versions = await _getVersionsFromSupabase(state.promptId!);
      state.versions = versions;
      state.filteredVersions = List.from(versions);
      
      // 更新今日版本数量 - Update today's version count
      final today = DateTime.now();
      final todayCount = versions.where((v) => 
        v.createdAt.year == today.year &&
        v.createdAt.month == today.month &&
        v.createdAt.day == today.day
      ).length;
      state.todayVersionCount = todayCount;
      
    } catch (e) {
      Get.snackbar(
        '错误',
        '加载版本历史失败: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      state.isLoading = false;
    }
  }

  /// 从Supabase获取版本数据 - Get versions from Supabase
  Future<List<VersionInfo>> _getVersionsFromSupabase(String promptId) async {
    try {
      final response = await _promptService.getPromptVersions(promptId);

      return response.map<VersionInfo>((json) {
        return VersionInfo(
          id: json['id'].toString(),
          version: 'v${json['version_number']}',
          createdAt: DateTime.parse(json['created_at']),
          contentLength: (json['content'] as String?)?.length ?? 0,
          notes: json['change_summary'] ?? '无备注',
          contentPreview: _getContentPreview(json['content'] ?? ''),
          isAutoSave: false, // 从数据库的版本都是手动保存的
          title: json['title'] ?? '',
          content: json['content'] ?? '',
          description: json['description'] ?? '',
          versionNumber: json['version_number'] ?? 1,
        );
      }).toList();
    } catch (e) {
      LoggerUtil.error('Failed to get versions from Supabase', tag: 'VersionLogic', error: e);
      return [];
    }
  }

  /// 获取内容预览 - Get content preview
  String _getContentPreview(String content) {
    if (content.isEmpty) return '无内容';
    return content.length > 100 ? '${content.substring(0, 100)}...' : content;
  }

  /// 搜索版本 - Search Versions
  void searchVersions(String query) {
    state.searchQuery = query;
    _filterVersions();
  }

  /// 筛选版本 - Filter Versions
  void _filterVersions() {
    final query = state.searchQuery.toLowerCase();
    if (query.isEmpty) {
      state.filteredVersions = List.from(state.versions);
    } else {
      final filtered = state.versions.where((version) {
        return version.notes.toLowerCase().contains(query) ||
               version.getContentPreview().toLowerCase().contains(query) ||
               version.version.toLowerCase().contains(query);
      }).toList();
      state.filteredVersions = filtered;
    }
    _sortVersions();
  }

  /// 排序版本 - Sort Versions
  void _sortVersions() {
    final sortOrder = state.sortOrder;
    state.filteredVersions.sort((a, b) {
      switch (sortOrder) {
        case 'time_desc':
          return b.createdAt.compareTo(a.createdAt);
        case 'time_asc':
          return a.createdAt.compareTo(b.createdAt);
        case 'version_desc':
          return b.version.compareTo(a.version);
        case 'version_asc':
          return a.version.compareTo(b.version);
        default:
          return b.createdAt.compareTo(a.createdAt);
      }
    });
  }

  /// 切换搜索可见性 - Toggle Search Visibility
  void toggleSearch() {
    state.isSearchVisible = !state.isSearchVisible;
    if (!state.isSearchVisible) {
      state.searchController.clear();
      searchVersions('');
    }
  }

  /// 改变排序方式 - Change Sort Order
  void changeSortOrder(String order) {
    state.sortOrder = order;
    _sortVersions();
    
    String orderText = '';
    switch (order) {
      case 'time_desc':
        orderText = '按时间降序';
        break;
      case 'time_asc':
        orderText = '按时间升序';
        break;
      case 'version_desc':
        orderText = '按版本号降序';
        break;
      case 'version_asc':
        orderText = '按版本号升序';
        break;
    }
    
    Get.snackbar(
      '排序已更改',
      orderText,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  /// 切换版本选择 - Toggle Version Selection
  void toggleVersionSelection(String versionId) {
    if (state.selectedVersions.contains(versionId)) {
      state.selectedVersions.remove(versionId);
    } else {
      // 限制最多选择3个版本进行对比 - Limit to maximum 3 versions for comparison
      if (state.selectedVersions.length >= 3) {
        Get.snackbar(
          '提示',
          '最多只能选择3个版本进行对比',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange[100],
          colorText: Colors.orange[800],
        );
        return;
      }
      state.selectedVersions.add(versionId);
    }
  }

  /// 对比选中的版本 - Compare Selected Versions
  void compareSelectedVersions() {
    if (state.selectedVersions.length < 2) {
      Get.snackbar(
        '提示',
        '请至少选择2个版本进行对比',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange[100],
        colorText: Colors.orange[800],
      );
      return;
    }

    // 获取选中的版本 - Get selected versions
    final selectedVersions = state.versions
        .where((v) => state.selectedVersions.contains(v.id))
        .toList();

    // 按版本号排序 - Sort by version number
    selectedVersions.sort((a, b) => b.version.compareTo(a.version));

    // 显示对比对话框 - Show comparison dialog
    _showComparisonDialog(selectedVersions);
  }

  /// 显示版本对比对话框 - Show Version Comparison Dialog
  void _showComparisonDialog(List<VersionInfo> versions) {
    Get.dialog(
      Dialog(
        child: Container(
          width: Get.width * 0.9,
          height: Get.height * 0.8,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 对话框标题 - Dialog Title
              Row(
                children: [
                  const Icon(Icons.compare_arrows, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    '版本对比',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              
              const Divider(),
              
              // 版本信息 - Version Information
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: versions.length,
                  itemBuilder: (context, index) {
                    final version = versions[index];
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'v${version.version}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            formatDateTime(version.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 对比内容 - Comparison Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: versions.map((version) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'v${version.version}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(${version.getContentLength()} 字符)',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (version.notes.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                '备注: ${version.notes}',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Text(
                              version.getContentPreview(),
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              
              // 操作按钮 - Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('关闭'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      _exportComparisonResult(versions);
                    },
                    child: const Text('导出对比结果'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 查看版本详情 - View Version Detail
  void viewVersionDetail(String versionId) {
    final version = state.versions.firstWhere((v) => v.id == versionId);
    
    Get.dialog(
      Dialog(
        child: Container(
          width: Get.width * 0.8,
          height: Get.height * 0.7,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题 - Title
              Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '版本详情 - v${version.version}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              
              const Divider(),
              
              // 版本信息 - Version Information
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('创建时间: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        Text(formatDateTime(version.createdAt)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('内容长度: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        Text('${version.getContentLength()} 字符'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('保存类型: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        Text(version.isAutoSave ? '自动保存' : '手动保存'),
                      ],
                    ),
                    if (version.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('备注: ', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(version.notes),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 内容预览 - Content Preview
              const Text(
                '内容预览:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      version.getContentPreview(),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              
              // 操作按钮 - Action Buttons
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('关闭'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      restoreVersion(versionId);
                    },
                    child: const Text('恢复此版本'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 恢复版本 - Restore Version
  void restoreVersion(String versionId) {
    Get.dialog(
      AlertDialog(
        title: const Text('确认恢复'),
        content: const Text('确定要恢复到此版本吗？当前未保存的更改将会丢失。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _performRestore(versionId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('确认恢复'),
          ),
        ],
      ),
    );
  }

  /// 执行恢复操作 - Perform Restore Operation
  void _performRestore(String versionId) {
    try {
      // 模拟恢复操作 - Simulate restore operation
      final version = state.versions.firstWhere((v) => v.id == versionId);
      
      Get.snackbar(
        '恢复成功',
        '已恢复到版本 v${version.version}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
      
      // 清除选择 - Clear selection
      state.selectedVersions.clear();
      
      // 返回编辑页面 - Return to edit page
      Get.back();
      
    } catch (e) {
      Get.snackbar(
        '恢复失败',
        '恢复版本时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 导出版本 - Export Version
  void exportVersion(String versionId) {
    _showExportDialog([versionId]);
  }

  /// 导出所有版本 - Export All Versions
  void exportAllVersions() {
    final allVersionIds = state.versions.map((v) => v.id).toList();
    _showExportDialog(allVersionIds);
  }

  /// 显示导出对话框 - Show Export Dialog
  void _showExportDialog(List<String> versionIds) {
    String selectedFormat = 'json';
    
    Get.dialog(
      AlertDialog(
        title: const Text('导出版本'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('将导出 ${versionIds.length} 个版本'),
            const SizedBox(height: 16),
            const Text('选择导出格式:'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedFormat,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'json', child: Text('JSON 格式')),
                DropdownMenuItem(value: 'txt', child: Text('文本格式')),
                DropdownMenuItem(value: 'md', child: Text('Markdown 格式')),
              ],
              onChanged: (value) {
                if (value != null) selectedFormat = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _performExport(versionIds, selectedFormat);
            },
            child: const Text('导出'),
          ),
        ],
      ),
    );
  }

  /// 执行导出操作 - Perform Export Operation
  void _performExport(List<String> versionIds, String format) {
    try {
      // 模拟导出操作 - Simulate export operation
      Get.snackbar(
        '导出成功',
        '已导出 ${versionIds.length} 个版本为 $format 格式',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
    } catch (e) {
      Get.snackbar(
        '导出失败',
        '导出版本时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 导出对比结果 - Export Comparison Result
  void _exportComparisonResult(List<VersionInfo> versions) {
    try {
      // 模拟导出对比结果 - Simulate export comparison result
      Get.snackbar(
        '导出成功',
        '已导出 ${versions.length} 个版本的对比结果',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
    } catch (e) {
      Get.snackbar(
        '导出失败',
        '导出对比结果时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 删除版本 - Delete Version
  void deleteVersion(String versionId) {
    final version = state.versions.firstWhere((v) => v.id == versionId);
    
    Get.dialog(
      AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除版本 v${version.version} 吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _performDelete(versionId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  /// 执行删除操作 - Perform Delete Operation
  void _performDelete(String versionId) {
    try {
      state.versions.removeWhere((v) => v.id == versionId);
      state.filteredVersions.removeWhere((v) => v.id == versionId);
      state.selectedVersions.remove(versionId);
      
      Get.snackbar(
        '删除成功',
        '版本已删除',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
    } catch (e) {
      Get.snackbar(
        '删除失败',
        '删除版本时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 复制版本 - Duplicate Version
  void duplicateVersion(String versionId) {
    try {
      final originalVersion = state.versions.firstWhere((v) => v.id == versionId);
      
      // 创建新版本 - Create new version
      final newVersion = VersionInfo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        version: '${originalVersion.version}-copy',
        createdAt: DateTime.now(),
        contentLength: originalVersion.getContentLength(),
        notes: '复制自版本 v${originalVersion.version}',
        contentPreview: originalVersion.getContentPreview(),
        isAutoSave: false,
        title: originalVersion.title,
        content: originalVersion.content,
        description: originalVersion.description,
        versionNumber: originalVersion.versionNumber,
      );
      
      state.versions.insert(0, newVersion);
      state.filteredVersions.insert(0, newVersion);
      
      Get.snackbar(
        '复制成功',
        '已创建版本副本',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
    } catch (e) {
      Get.snackbar(
        '复制失败',
        '复制版本时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 清理旧版本 - Clear Old Versions
  void clearOldVersions() {
    Get.dialog(
      AlertDialog(
        title: const Text('清理旧版本'),
        content: const Text('将删除30天前的自动保存版本，手动保存的版本不会被删除。确定继续吗？'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _performClearOldVersions();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('确认清理'),
          ),
        ],
      ),
    );
  }

  /// 执行清理旧版本操作 - Perform Clear Old Versions Operation
  void _performClearOldVersions() {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final versionsToRemove = state.versions.where((v) => 
        v.isAutoSave && v.createdAt.isBefore(thirtyDaysAgo)
      ).toList();
      
      for (final version in versionsToRemove) {
        state.versions.removeWhere((v) => v.id == version.id);
        state.filteredVersions.removeWhere((v) => v.id == version.id);
        state.selectedVersions.remove(version.id);
      }
      
      Get.snackbar(
        '清理完成',
        '已清理 ${versionsToRemove.length} 个旧版本',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
      );
    } catch (e) {
      Get.snackbar(
        '清理失败',
        '清理旧版本时发生错误: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// 格式化日期时间 - Format DateTime
  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  /// 回滚到指定版本 - Rollback to Specific Version
  Future<void> rollbackToVersion(String versionId) async {
    try {
      if (state.promptId == null) return;
      
      final version = state.versions.firstWhere((v) => v.id == versionId);
      
      // 显示确认对话框
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('确认回滚'),
          content: Text('确定要回滚到版本 ${version.version} 吗？\n\n这将创建一个新版本，包含该版本的内容。'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('确认回滚'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      // 执行回滚操作
      final success = await _promptService.rollbackToVersion(state.promptId!, version.versionNumber);
      
      if (success) {
        Get.snackbar(
          '成功',
          '已回滚到版本 ${version.version}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
        
        // 重新加载版本历史
        await loadVersionHistory();
        
        // 返回上一页并刷新数据
        Get.back(result: true);
      } else {
        Get.snackbar(
          '错误',
          '回滚失败，请重试',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      Get.snackbar(
        '错误',
        '回滚失败: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }
}