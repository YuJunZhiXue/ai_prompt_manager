# Prompt 管理应用产品需求文档 (修订版 V1.0)

## 1. 产品概述

一款**以本地存储为核心**的跨平台智能 Prompt 管理工具，支持 Windows 桌面和 Android 移动端。V1 版本专注于为用户提供专业的、**离线的** Prompt 创建、编辑、**类 Git 模式的版本管理**和个人知识库构建功能。

* **核心解决**：解决 AI 时代用户在**本地环境**下对 Prompt 模板的高效管理、精细版本控制和便捷检索的核心需求。

* **V1 目标用户**：AI 从业者、内容创作者、开发者等**个人用户**。

* **市场价值**：打造一个安全、可靠、高效的 AI 工作流生产力工具，所有数据由用户自己掌控，消除云端隐私顾虑。

## 2. 核心功能

### 2.1 V1 版本用户角色

| 角色              | 核心描述                                                   | 核心权限                                                          |
| :-------------- | :----------------------------------------------------- | :------------------------------------------------------------ |
| **游客用户 (核心用户)** | 无需注册，直接使用。**所有数据和版本历史均以文件形式存储在用户本地设备文件夹中**，实现持久化和高可靠性。 | 本地 Prompt 创建、编辑、保存、**完整的类 Git 版本管理**、浏览和使用系统预设分类、自定义标签、导入/导出。 |
| ~~注册用户~~        | (未来版本)                                                 | ~~云端同步、团队协作、分享管理~~                                            |
| ~~团队管理员~~       | (未来版本)                                                 | ~~团队空间管理、权限分配~~                                               |

### 2.2 功能模块

1. **主页面**：Prompt 列表展示、快速搜索、分类与标签筛选、操作工具栏。
2. **编辑页面**：富文本编辑器、模板变量管理、实时预览、版本保存。
3. **详情页面**：Prompt 内容展示、版本历史、分享（导出）选项。
4. **版本管理页面**：历史版本列表、差异对比、回滚操作。
5. **设置页面**：主题切换、**本地数据存储路径设置**、快捷键设置。
6. ~~登录注册页面~~：(未来版本)。
7. ~~团队空间页面~~：(未来版本)。

### 2.3 页面详情 (V1 范围)

| 页面名称   | 模块名称      | 功能描述                                                                                                                       |
| :----- | :-------- | :------------------------------------------------------------------------------------------------------------------------- |
| 主页面    | Prompt 列表 | 展示所有 Prompt，支持网格/列表视图切换，拖拽排序，批量操作。                                                                                         |
| 主页面    | 搜索筛选栏     | 全文搜索、**系统分类筛选**、**自定义标签筛选**、收藏筛选、时间排序。                                                                                     |
| 主页面    | 快速操作栏     | 新建 Prompt、导入/导出、视图切换。                                                                                                      |
| 主页面    | 分类与标签     | **系统预设分类 (不可修改)**：浏览器自动化, 搜索工具, 交流协作工具, 开发者工具, 娱乐与多媒体, 文件系统, 金融, 知识管理与记忆, 位置服务, 文化与艺术, 学术研究, 日程管理, 其他。**用户自定义标签 (可增删改查)**。 |
| 编辑页面   | 富文本编辑器    | 支持 Markdown 语法、代码高亮、模板变量插入、引用片段。                                                                                           |
| 编辑页面   | 属性面板      | 标题、描述、**标签**、**分类**、适用场景。                                                                                                  |
| 编辑页面   | 变量管理器     | 模板变量定义、默认值设置、类型约束、批量替换。                                                                                                    |
| 详情页面   | 内容展示区     | Markdown 渲染、代码块高亮、变量高亮显示。                                                                                                  |
| 详情页面   | 操作工具栏     | 复制、编辑、分享 (导出为文件)、收藏、删除、版本切换。                                                                                               |
| 详情页面   | 版本信息      | 创建时间、修改历史、版本号、变更说明。                                                                                                        |
| 版本管理页面 | 版本列表      | **类 Git 提交历史的时间线展示**、版本对比、回滚操作、变更统计。                                                                                       |
| 版本管理页面 | 差异对比      | 并排对比、高亮变更、行级差异、统计信息。                                                                                                       |
| 设置页面   | 数据设置      | **设置本地数据存储的文件夹路径**、查看存储状态。                                                                                                 |
| 设置页面   | 主题设置      | 浅色/深色主题、自定义配色、字体大小。                                                                                                        |
| 设置页面   | 快捷键       | 自定义快捷键、操作绑定、平台适配。                                                                                                          |

## 3. 核心流程

### V1 核心用户流程 (本地模式)

用户启动应用 → 直接进入主页面，加载本地文件夹数据 → 新建 Prompt → 在编辑器中编写内容和变量 → 保存（创建新版本） → 在版本管理页面查看历史和对比差异 → 通过分类和标签在主页面进行搜索和筛选 → 将 Prompt 导出为文件分享。

```mermaid
graph TD
    A[启动应用] --> E[主页面-加载本地文件数据]
    E --> G[新建/编辑 Prompt]
    G --> H[富文本编辑器]
    H --> I[保存新版本]
    I --> J[版本管理]
    J --> P[版本对比]
    P --> Q[回滚操作]
    I --> M[写入本地文件系统]
    E --> M
    G --> R[导出为文件]

```

团队协作流程 (未来版本)
未来版本将引入团队空间，其协作模式定义为异步共享：团队成员将 Prompt 上传/共享到团队空间后，其他有权限的成员可以查看或编辑该 Prompt。编辑操作会创建一个新的版本或副本，而非实时共同编辑。 4. 用户界面设计
4.1 设计风格
主色调：深蓝色 (#1E3A8A) 和亮蓝色 (#3B82F6)，传达专业和科技感
辅助色：灰色系 (#F3F4F6, #6B7280) 用于背景和次要信息
字体：系统默认字体，代码区域使用等宽字体 (Consolas/Monaco)
布局风格：卡片式设计，左侧导航 + 主内容区域（桌面端），底部导航（移动端）
4.2 响应式设计
桌面优先设计：主要针对 Windows 桌面端优化，最小窗口尺寸 1024x768px
移动端适配：Android 端采用底部导航 + 抽屉式侧边栏，支持手势操作

# 5. State 层规范

### 5.1 State 层约束

**严格限制：**

* State 中只能存在变量，不允许添加任何方法

* 禁止在 State 中添加：`fromJson`、`toJson`、`initialize`、`get`、`toString`、`void`、`clearError` 、`copyWith`·等任何方法

* State 层只负责数据存储，不包含任何业务逻辑

### 状态管理两种方式

#### 方式一：响应式状态管理（实时更新）

**使用场景：** 需要实时响应数据变化的 UI 组件

**定义方式：** 使用 RxBool、RxString、RxInt、RxDouble 等响应式变量

```dart
import 'package:get/get.dart';

class HomeState {
  /// 是否正在加载 - Whether loading (响应式)
  RxBool isLoading = false.obs;

  /// 错误信息 - Error message (响应式)
  RxString errorMessage = "".obs;

  /// 当前页面索引 - Current page index (响应式)
  RxInt currentIndex = 0.obs;
}
```

**调用方式：**

* Logic 中调用：`state.isLoading.value = true`

* View 中调用：`controller.state.isLoading.value`

**View 中使用：**

```dart
Obx(() {
  if (controller.state.isLoading.value) {
    return CircularProgressIndicator();
  }
  return Text('${controller.state.currentIndex.value}');
})
```

#### 方式二：普通状态管理（手动更新）**【推荐优先使用】**

**使用场景：** 不需要实时更新，手动控制刷新时机的场景

**定义方式：** 使用普通变量：bool、String、int、double 等

```dart
class SplashState {
  /// 是否正在加载 - Whether loading
  bool isLoading = false;

  /// 错误信息 - Error message
  String? errorMessage;

  /// 当前页面索引 - Current page index
  int currentIndex = 0;
}
```

**调用方式：**

* Logic 中调用：`state.isLoading = true`

* View 中调用：`controller.state.currentIndex`

**View 中使用：**
GetBuilder 必须包裹在最外层，也就是 Widget build(BuildContext context) {}的 return 就是 GetBuilder

```dart
GetBuilder<HomeLogic>(
  init: HomeLogic(),
  builder: (controller) {
    if (controller.state.isLoading) {
      return CircularProgressIndicator();
    }
    return Text('${controller.state.currentIndex}');
  }
)
```

**刷新页面：** 需要手动调用 `update()` 方法

```dart
// 在Logic中更新状态后调用
state.isLoading = false;
update(); // 刷新UI
```

### 选择原则

* **优先使用方式二**（普通变量+手动更新）

* 只有在需要实时响应变化时才使用方式一（响应式变量+Obx）

* State 层严格只存储变量，所有方法都在 Logic 层实现

## 6. Model 类重构规范

### 6.1 Model 类约束

* 移除所有 copyWith 和 toString 方法

* 每个 Model 类必须包含：

  * 变量声明（带文档注释）

  * 必需参数的构造函数

  * fromJson 方法

  * toJson 方法

### 6.2 标准格式示例

```dart
class Model {
  /// 描述
  String desc = "";
  /// ID
  int id = 0;
  /// 图片路径
  String imagePath = "";
  /// 是否显示
  int isVisible = 0;
  int order = 0;
  /// 标题
  String title = '';
  /// 类型
  int type = 0;
  /// 对应链接
  String url = "";
  /// 是否为本地图片
  bool isAssets = false;

  Model({
    required this.imagePath,
    required this.isAssets,
  });

  Model.fromJson(Map<dynamic, dynamic> json) {
    desc = json["desc"];
    id = json["id"];
    imagePath = json["imagePath"];
    isVisible = json["isVisible"];
    order = json["order"];
    title = json["title"];
    type = json["type"];
    url = json["url"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["desc"] = desc;
    data["id"] = id;
    data["imagePath"] = imagePath;
    data["isVisible"] = isVisible;
    data["order"] = order;
    data["title"] = title;
    data["type"] = type;
    data["url"] = url;
    return data;
  }
}
```

## 7.代码规范

严禁在任何文件中使用Getters 转换为方法 - Convert Getters to Methods，因为我不会使用，我不知道是什么用处，所以严禁所有文件中出现这get
