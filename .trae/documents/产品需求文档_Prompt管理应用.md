# Prompt 管理应用产品需求文档 (修订版 V2.0)

## 1. 产品概述

一款**以游客模式为核心**的跨平台智能 Prompt 管理工具，支持 Windows 桌面和 Android 移动端。V2 版本专注于为用户提供**无门槛**的 Prompt 创建、编辑、**云端版本管理**和智能模板功能，同时支持可选的用户登录体验。

* **核心解决**：解决 AI 时代用户对 Prompt 模板的即时使用、云端同步、版本管理和模板共享的核心需求，消除注册登录的使用门槛。

* **V2 目标用户**：所有 AI 用户，包括新手、专业用户、内容创作者、开发者等，**优先服务游客用户**。

* **市场价值**：打造一个零门槛、高效率的 AI 工作流生产力工具，让用户即开即用，数据云端安全存储，支持跨设备无缝体验。

## 2. 核心功能

### 2.1 V2 版本用户角色

| 角色              | 核心描述                                                                 | 核心权限                                                        |
| :-------------- | :------------------------------------------------------------------- | :---------------------------------------------------------- |
| **游客用户 (主要用户)** | **默认身份**，无需注册，直接使用。所有数据自动保存至 Supabase 云端，支持跨设备访问。应用启动后直接进入主界面，不强制登录。 | 云端 Prompt 创建、编辑、保存、**完整版本管理**、浏览云端默认模板、自定义标签、导入/导出、跨设备数据同步。 |
| **注册用户 (可选)**   | 可选择在"我的"页面登录注册，获得个人账户体验。登录后数据与游客数据合并，支持个人资料管理。                       | 游客权限 + 个人资料管理、数据备份恢复、高级设置、使用统计、收藏管理。                        |
| ~~团队管理员~~       | (未来版本)                                                               | ~~团队空间管理、权限分配~~                                             |

### 2.2 功能模块

1. **主页面**：Prompt 列表展示、快速搜索、分类与标签筛选、操作工具栏、云端默认模板展示。
2. **编辑页面**：富文本编辑器、模板变量管理、实时预览、版本保存、云端同步。
3. **详情页面**：Prompt 内容展示、版本历史、分享（导出）选项。
4. **版本管理页面**：历史版本列表、差异对比、回滚操作。
5. **设置页面**：主题切换、云端同步设置、快捷键设置。
6. **个人资料页面**：可选登录入口、用户信息展示、数据统计。
7. **闪屏页面**：应用启动页，直接进入主页面，不显示登录页。

### 2.3 页面详情 (V2 范围)

| 页面名称   | 模块名称      | 功能描述                                                                                                                       |
| :----- | :-------- | :------------------------------------------------------------------------------------------------------------------------- |
| 闪屏页面   | 启动页       | 显示应用logo，初始化数据，直接进入主页面，不显示登录页。                                                                                             |
| 主页面    | Prompt 列表 | 展示所有 Prompt，支持网格/列表视图切换，拖拽排序，批量操作。默认展示云端默认模板和用户创建的内容。                                                                      |
| 主页面    | 搜索筛选栏     | 全文搜索、**系统分类筛选**、**自定义标签筛选**、收藏筛选、时间排序。                                                                                     |
| 主页面    | 快速操作栏     | 新建 Prompt、导入/导出、视图切换。                                                                                                      |
| 主页面    | 分类与标签     | **系统预设分类 (不可修改)**：浏览器自动化, 搜索工具, 交流协作工具, 开发者工具, 娱乐与多媒体, 文件系统, 金融, 知识管理与记忆, 位置服务, 文化与艺术, 学术研究, 日程管理, 其他。**用户自定义标签 (可增删改查)**。 |
| 编辑页面   | 富文本编辑器    | 支持 Markdown 语法、代码高亮、模板变量插入、引用片段。                                                                                           |
| 编辑页面   | 属性面板      | 标题、描述、**标签**、**分类**、适用场景。                                                                                                  |
| 编辑页面   | 变量管理器     | 模板变量定义、默认值设置、类型约束、批量替换。                                                                                                    |
| 编辑页面   | 保存功能      | 保存至Supabase数据库，自动创建新版本，保存后立即返回并展示刚保存的数据。                                                                                   |
| 详情页面   | 内容展示区     | Markdown 渲染、代码块高亮、变量高亮显示。                                                                                                  |
| 详情页面   | 操作工具栏     | 复制、编辑、分享 (导出为文件)、收藏、删除、版本切换。                                                                                               |
| 详情页面   | 版本信息      | 创建时间、修改历史、版本号、变更说明。                                                                                                        |
| 版本管理页面 | 版本列表      | **版本历史的时间线展示**、版本对比、回滚操作、变更统计。                                                                                             |
| 版本管理页面 | 差异对比      | 并排对比、高亮变更、行级差异、统计信息。                                                                                                       |
| 个人资料页面 | 登录入口      | 可选登录/注册入口，不强制用户登录。                                                                                                         |
| 个人资料页面 | 用户信息      | 显示用户头像、用户名、邮箱等信息，支持编辑个人资料。                                                                                                 |
| 个人资料页面 | 数据统计      | 显示用户创建的Prompt数量、收藏数、浏览量等统计信息。                                                                                              |
| 设置页面   | 云端同步设置    | 配置Supabase云端同步选项、数据备份恢复。                                                                                                   |
| 设置页面   | 主题设置      | 浅色/深色主题、自定义配色、字体大小。                                                                                                        |
| 设置页面   | 快捷键       | 自定义快捷键、操作绑定、平台适配。                                                                                                          |

## 3. 核心流程

### V2 核心用户流程 (游客模式)

用户启动应用 → 闪屏页结束后直接进入主页面，以游客身份加载云端数据 → 浏览云端默认模板或新建 Prompt → 在编辑器中编写内容和变量 → 保存至Supabase（自动创建新版本） → 立即返回并展示刚保存的数据 → 在版本管理页面查看历史和对比差异 → 通过分类和标签在主页面进行搜索和筛选 → 可选择在"我的"页面登录获取更多功能。

```mermaid
graph TD
    A[启动应用] --> B[闪屏页]
    B --> E[主页面-以游客身份加载云端数据]
    E --> F[浏览云端默认模板]
    E --> G[新建/编辑 Prompt]
    G --> H[富文本编辑器]
    H --> I[保存至Supabase]
    I --> J[版本管理]
    J --> P[版本对比]
    P --> Q[回滚操作]
    I --> K[立即返回并展示保存的数据]
    E --> L[可选择在"我的"页面登录]
    L --> M[个人资料管理]
    G --> R[导出为文件]

```

### 导航错误修复流程

解决"我的"页面导航错误的处理流程：

1. 检查导航器锁定状态，确保导航操作不被锁定
2. 优化路由处理逻辑，避免断言失败
3. 添加异常处理机制，防止未处理异常导致应用崩溃
4. 确保页面切换时状态正确管理

### 数据输入与保存流程

完整的数据输入流程：

1. 用户在编辑页面输入Prompt内容
2. 点击保存按钮触发保存操作
3. 数据自动保存至Supabase数据库
4. 系统自动创建新版本记录
5. 保存成功后立即返回主页面
6. 主页面展示刚保存的数据
7. 用户可在版本管理页面查看所有历史版本

## 4. 用户界面设计

### 4.1 设计风格

* 主色调：深蓝色 (#1E3A8A) 和亮蓝色 (#3B82F6)，传达专业和科技感

* 辅助色：灰色系 (#F3F4F6, #6B7280) 用于背景和次要信息

* 字体：系统默认字体，代码区域使用等宽字体 (Consolas/Monaco)

* 布局风格：卡片式设计，左侧导航 + 主内容区域（桌面端），底部导航（移动端）

### 4.2 响应式设计

* 桌面优先设计：主要针对 Windows 桌面端优化，最小窗口尺寸 1024x768px

* 移动端适配：Android 端采用底部导航 + 抽屉式侧边栏，支持手势操作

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

## 7. 云端默认模板管理

### 7.1 模板存储策略

* 所有默认提示词模板存储在Supabase数据库中

* 模板数据不可被用户删除，确保系统稳定性

* 页面展示云端模板而非本地模板

* 完全移除代码中的本地默认模板实现

### 7.2 模板数据结构

* 模板按照系统预设分类进行组织

* 每个模板包含：标题、描述、内容、分类、标签、创建时间

* 支持模板的搜索、筛选和收藏功能

* 用户可以基于默认模板创建自己的版本

## 8. 代码规范

### 8.1 基本规范

* 严禁在任何文件中使用Getters转换为方法 - Convert Getters to Methods

* 确保代码结构清晰、注释完整

* 使新手开发者能够轻松理解代码逻辑

* 按照需求文档中的代码规范进行全面优化

### 8.2 Supabase集成规范

* 确保所有API接口与前端功能需求完全匹配

* 实现完整的错误处理和异常管理

* 支持离线模式和网络重连机制

* 数据同步策略要考虑冲突解决

