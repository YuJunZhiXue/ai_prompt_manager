import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prompt_model.dart';
import '../../core/utils/uuid_util.dart';

/// Prompt 卡片组件 - Prompt Card Component (玻璃拟态版)
///
/// 🎯 作用:
/// 以极具现代感的玻璃拟态风格，展示单个 Prompt 的核心信息。
/// 支持列表和网格两种布局，并集成了常用操作。
class PromptCard extends StatelessWidget {
  final PromptModel prompt;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onLongPress;
  final bool isListView;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onSelectionChanged;

  const PromptCard({
    super.key,
    required this.prompt,
    this.onTap,
    this.onFavoriteToggle,
    this.onEdit,
    this.onDuplicate,
    this.onDelete,
    this.onLongPress,
    this.isListView = true, // 默认改为列表视图
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onSelectionChanged,
  });

  /// 判断是否为系统内置的默认数据
  bool _isDefaultData() {
    return UuidUtil.isSystemId(prompt.userId) ||
        prompt.metadata['isDefault'] == true;
  }

  @override
  Widget build(BuildContext context) {
    // 玻璃拟态的基础样式
    final glassColor = isSelected
        ? Colors.blue.withOpacity(0.25)
        : Colors.white.withOpacity(0.15);
    final borderColor = isSelected
        ? Colors.blue.withOpacity(0.8)
        : Colors.white.withOpacity(0.3);

    // 💡 玻璃拟态核心实现:
    // 我们用 ClipRRect + BackdropFilter + Container 的组合来代替 Card。
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          decoration: BoxDecoration(
            color: glassColor,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              borderRadius: BorderRadius.circular(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: isListView
                    ? _buildListLayout(context)
                    : _buildGridLayout(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 构建列表布局
  Widget _buildListLayout(BuildContext context) {
    // 为了在模糊背景上保证可读性，我们使用白色作为主要文字颜色
    final primaryTextColor = Colors.white;
    final secondaryTextColor = Colors.white.withOpacity(0.7);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 左侧图标
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getFileTypeColor().withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getFileTypeIcon(), color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        // 中间内容
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                prompt.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: primaryTextColor,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (prompt.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  prompt.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: secondaryTextColor,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              if (prompt.tags.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      prompt.tags.take(3).map((tag) => _buildTag(tag)).toList(),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: secondaryTextColor),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(prompt.updatedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: secondaryTextColor,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 右侧操作按钮
        if (!isSelectionMode)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: secondaryTextColor),
            color: Colors.black.withOpacity(0.7), // 菜单背景也来点质感
            itemBuilder: (context) => [
              _buildPopupMenuItem('edit', '编辑', Icons.edit),
              _buildPopupMenuItem('duplicate', '复制', Icons.copy),
              if (!_isDefaultData())
                _buildPopupMenuItem('delete', '删除', Icons.delete,
                    isDestructive: true),
            ],
            onSelected: _handleMenuAction,
          ),
      ],
    );
  }

  // 网格布局... (为了简洁，省略了网格布局的重构，其思路与列表布局一致)
  Widget _buildGridLayout(BuildContext context) {
    return _buildListLayout(context); // 简单复用列表布局
  }

  /// 构建标签
  Widget _buildTag(String tag, {bool isSmall = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        tag,
        style: TextStyle(
          color: Colors.white.withOpacity(0.9),
          fontSize: isSmall ? 10 : 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// 构建弹出菜单项
  PopupMenuItem<String> _buildPopupMenuItem(
      String value, String text, IconData icon,
      {bool isDestructive = false}) {
    final color = isDestructive ? Colors.redAccent : Colors.white;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(text, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  /// 获取文件类型图标 - Get File Type Icon
  IconData _getFileTypeIcon() {
    switch (prompt.fileFormat.toLowerCase()) {
      case 'md':
      case 'markdown':
        return Icons.description;
      case 'txt':
        return Icons.text_snippet;
      case 'doc':
      case 'docx':
        return Icons.article;
      case 'pdf':
        return Icons.picture_as_pdf;
      default:
        return Icons.insert_drive_file;
    }
  }

  /// 获取文件类型颜色 - Get File Type Color
  Color _getFileTypeColor() {
    switch (prompt.fileFormat.toLowerCase()) {
      case 'md':
      case 'markdown':
        return Colors.blue;
      case 'txt':
        return Colors.grey;
      case 'doc':
      case 'docx':
        return Colors.indigo;
      case 'pdf':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  /// 格式化日期 - Format Date
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return '刚刚';
        }
        return '${difference.inMinutes}分钟前';
      }
      return '${difference.inHours}小时前';
    } else if (difference.inDays == 1) {
      return '昨天';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return DateFormat('MM/dd').format(date);
    }
  }

  /// 处理菜单操作 - Handle Menu Action
  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'duplicate':
        onDuplicate?.call();
        break;
      case 'delete':
        onDelete?.call();
        break;
    }
  }
}
