/// 应用程序枚举定义文件
///
/// 🎯 作用:
/// 使用枚举（enum）可以让我们用有意义的名字来代替数字或字符串，
/// 使得代码更具可读性，同时避免因硬编码字符串或数字而导致的拼写错误。

/// 设备类型枚举 (用于响应式布局)
enum DeviceType {
  /// 手机设备
  mobile,

  /// 平板设备
  tablet,

  /// 桌面设备
  desktop,
}

/// 排序类型枚举 (定义Prompt列表的各种排序方式)
enum SortType {
  /// 按名称排序
  name,

  /// 按创建日期排序
  dateCreated,

  /// 按最后使用日期排序
  lastUsed,

  /// 按更新时间降序（最新的在前）
  updatedDesc,

  /// 按更新时间升序（最旧的在前）
  updatedAsc,

  /// 按创建时间降序（最新的在前）
  createdDesc,

  /// 按创建时间升序（最旧的在前）
  createdAsc,

  /// 按标题升序 (A-Z)
  titleAsc,

  /// 按标题降序 (Z-A)
  titleDesc,

  /// 按文件大小降序
  sizeDesc,
}

/// 视图模式枚举 (定义Prompt列表的显示模式)
enum ViewMode {
  /// 列表模式
  list,

  /// 网格模式
  grid,
}

/// 主页菜单枚举 (定义主页的各种菜单选项)
enum HomeMenu {
  /// 提示词管理
  prompts,

  /// 快速测试
  quickTest,

  /// 测试任务
  testTasks,

  /// 分类管理
  categories,

  /// 标签管理
  tags,

  /// 大语言模型管理
  llms,

  /// 使用情况统计
  usage,

  /// 公司信息
  company,

  /// 团队管理
  team,

  /// 社区
  community,
}
