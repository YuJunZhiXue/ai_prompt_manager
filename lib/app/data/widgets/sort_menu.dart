import 'package:flutter/material.dart';
import '../../core/enums/app_enums.dart';

/// 排序菜单组件 - Sort Menu Widget
///
/// 🎯 作用:
/// 提供一个弹出菜单，用于选择列表的排序方式。
/// 这是一个纯粹的 UI 组件，具体的排序逻辑由 `HomeLogic` 处理。
class SortMenu extends StatelessWidget {
  final SortType currentSortType;
  final Function(SortType) onSortChanged;

  const SortMenu({
    super.key,
    required this.currentSortType,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<SortType>(
      icon: const Icon(Icons.sort),
      tooltip: '排序',
      onSelected: onSortChanged,
      // 菜单项的构建
      itemBuilder: (context) => [
        _buildMenuItem(
          context,
          SortType.updatedDesc,
          '最近更新',
          Icons.update,
        ),
        _buildMenuItem(
          context,
          SortType.createdDesc,
          '最近创建',
          Icons.add,
        ),
        _buildMenuItem(
          context,
          SortType.titleAsc,
          '标题 A-Z',
          Icons.sort_by_alpha,
        ),
        _buildMenuItem(
          context,
          SortType.titleDesc,
          '标题 Z-A',
          Icons.sort_by_alpha,
        ),
        // 你可以根据需要添加更多的排序选项
      ],
    );
  }

  /// 构建单个菜单项
  PopupMenuItem<SortType> _buildMenuItem(
    BuildContext context,
    SortType sortType,
    String title,
    IconData icon,
  ) {
    final isSelected = currentSortType == sortType;
    return PopupMenuItem<SortType>(
      value: sortType,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color:
                isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Theme.of(context).primaryColor : null,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check, size: 18, color: Theme.of(context).primaryColor),
          ]
        ],
      ),
    );
  }
}

/// 排序类型扩展 - Sort Type Extension
///
/// 🎯 作用:
/// 为 `SortType` 枚举添加一些辅助方法，方便在 UI 中获取其显示名称、图标等信息。
/// 这是一种很好的实践，让枚举本身携带更多的“元数据”，而不是在 UI 代码中写大量的 `if/else` 或 `switch`。
extension SortTypeExtension on SortType {
  /// 获取排序类型的显示名称
  String getDisplayName() {
    switch (this) {
      case SortType.updatedDesc:
        return '最近更新';
      case SortType.updatedAsc:
        return '最早更新';
      case SortType.createdDesc:
        return '最近创建';
      case SortType.createdAsc:
        return '最早创建';
      case SortType.titleAsc:
        return '标题 A-Z';
      case SortType.titleDesc:
        return '标题 Z-A';
      default:
        return '默认排序';
    }
  }
}
