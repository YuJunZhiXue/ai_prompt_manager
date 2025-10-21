# Prompt 管理应用技术架构文档

## 1. 架构设计

```mermaid
graph TD
    A[用户界面层] --> B[Flutter App - GetX架构]
    B --> C[本地文件系统]
    B --> D[云端服务层]
    
    subgraph "Flutter 应用层"
        B1[View Layer - UI组件]
        B2[Logic Layer - 业务逻辑]
        B3[State Layer - 状态管理]
        B4[Model Layer - 数据模型]
    end
    
    subgraph "本地文件系统"
        C1[Prompt Files - md/txt/doc/pdf]
        C2[Version Control - 版本文件夹]
        C3[Metadata - JSON配置文件]
        C4[SharedPreferences - 应用配置]
    end
    
    subgraph "云端服务层 (可选)"
        D1[Supabase - 后端服务]
        D2[Authentication - 用户认证]
        D3[File Storage - 云端文件存储]
        D4[Sync Service - 同步服务]
    end
    
    B --> B1
    B --> B2
    B --> B3
    B --> B4
    
    C --> C1
    C --> C2
    C --> C3
    C --> C4
    
    D --> D1
    D --> D2
    D --> D3
    D --> D4
```

## 2. 技术描述

### 核心技术栈

* **前端框架**: Flutter 3.19 + GetX 4.6.6

* **状态管理**: GetX (GetxController → Logic)

* **本地存储**: 文件系统 (Path Provider + File I/O)

* **文件格式**: Markdown (.md)、文本 (.txt)、Word (.doc)、PDF (.pdf)

* **版本控制**: 基于文件系统的版本管理

* **云端服务**: Supabase (可选，用户可选择纯本地模式)

* **UI 组件**: Material Design 3 + 自定义组件

* **富文本编辑**: flutter\_quill + markdown

* **代码高亮**: flutter\_highlight

* **文件操作**: file\_picker + share\_plus + path\_provider

* **文档处理**: syncfusion\_flutter\_pdf + docx\_to\_text

### 依赖包选择说明

**本地存储对比与推荐**：

| 方案       | 优点               | 缺点            | 适用场景    |
| -------- | ---------------- | ------------- | ------- |
| 文件系统存储   | 直观易懂、跨平台兼容、支持多格式 | 查询性能较低、需要索引管理 | 本地主存储 ✅ |
| SQLite   | 性能优秀、结构化查询       | 格式限制、迁移复杂     | 不适用     |
| Hive     | 轻量快速、类型安全        | 功能有限、格式单一     | 配置存储    |
| Supabase | 实时同步、认证集成、云端备份   | 需网络、成本考虑      | 云端同步 ✅  |

**最终推荐方案**：文件系统 + Supabase 混合架构

* **本地优先**：所有 Prompt 以文件形式存储（md/txt/doc/pdf），保证离线可用

* **版本管理**：通过文件夹结构实现版本控制，游客用户也支持完整版本管理

* **云端可选**：用户可选择启用 Supabase 文件同步，实现跨设备数据共享

* **冲突处理**：基于文件修改时间的冲突解决策略

## 3. 路由定义

| 路由           | 页面用途                  |
| ------------ | --------------------- |
| /            | 主页面，显示 Prompt 列表和搜索功能 |
| /edit/:id?   | 编辑页面，新建或编辑指定 Prompt   |
| /detail/:id  | 详情页面，查看 Prompt 详细内容   |
| /version/:id | 版本管理页面，查看历史版本和对比      |
| /team        | 团队空间页面，团队协作和共享管理      |
| /settings    | 设置页面，应用配置和用户偏好        |
| /login       | 登录页面，用户认证和注册          |
| /search      | 搜索页面，高级搜索和筛选          |

## 4. 文件系统设计

### 4.1 本地文件结构

```
应用数据目录/
├── prompts/                    # Prompt 文件主目录
│   ├── {prompt_id}/           # 单个 Prompt 目录
│   │   ├── current.md         # 当前版本文件
│   │   ├── metadata.json      # 元数据信息
│   │   └── versions/          # 版本历史目录
│   │       ├── v1.md         # 版本 1
│   │       ├── v2.md         # 版本 2
│   │       └── version_log.json # 版本变更日志
│   └── index.json             # Prompt 索引文件
├── tags/                      # 标签配置
│   └── tags.json             # 标签定义文件
├── templates/                 # 模板文件
│   └── default_templates.json
├── exports/                   # 导出文件目录
└── config/                    # 应用配置
    ├── app_settings.json     # 应用设置
    └── user_preferences.json # 用户偏好
```

### 4.2 数据模型定义

**Prompt 元数据模型 (metadata.json)**

```json
{
  "id": "prompt_uuid",
  "title": "Prompt 标题",
  "description": "Prompt 描述",
  "category": "分类名称",
  "tags": ["标签1", "标签2"],
  "file_format": "md", // md, txt, doc, pdf
  "visibility": "private", // private, team, public
  "user_id": "用户ID（可选）",
  "team_id": "团队ID（可选）",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "version_count": 3,
  "current_version": 3,
  "is_favorite": false,
  "is_archived": false,
  "file_size": 1024,
  "word_count": 256,
  "references": [
    {
      "target_id": "other_prompt_id",
      "type": "snippet",
      "position": 100
    }
  ]
}
```

**版本日志模型 (version\_log.json)**

```json
{
  "versions": [
    {
      "version": 1,
      "file_name": "v1.md",
      "created_at": "2024-01-01T00:00:00Z",
      "created_by": "guest", // guest 或 user_id
      "change_description": "初始版本",
      "file_size": 512,
      "word_count": 128,
      "checksum": "md5_hash"
    },
    {
      "version": 2,
      "file_name": "v2.md", 
      "created_at": "2024-01-02T00:00:00Z",
      "created_by": "guest",
      "change_description": "添加示例代码",
      "file_size": 768,
      "word_count": 192,
      "checksum": "md5_hash"
    }
  ]
}
```

**全局索引模型 (index.json)**

```json
{
  "prompts": [
    {
      "id": "prompt_uuid",
      "title": "Prompt 标题",
      "category": "分类",
      "tags": ["标签1"],
      "file_format": "md",
      "created_at": "2024-01-01T00:00:00Z",
      "updated_at": "2024-01-01T00:00:00Z",
      "is_favorite": false,
      "word_count": 256
    }
  ],
  "last_updated": "2024-01-01T00:00:00Z",
  "total_count": 1
}
```

**标签配置模型 (tags.json)**

```json
{
  "tags": [
    {
      "id": "tag_uuid",
      "name": "AI助手",
      "color": "#3B82F6",
      "usage_count": 5,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### 4.3 版本管理机制

**游客用户版本管理**：

* 游客用户（免登录）享有完整的版本管理功能

* 所有版本数据保存在本地文件系统中

* 支持版本创建、查看、对比、回滚等操作

**版本控制流程**：

1. **自动版本创建**：

   ```dart
   // 每次保存时自动创建新版本
   Future<void> savePromptVersion(String promptId, String content) async {
     final metadata = await loadMetadata(promptId);
     final newVersion = metadata.versionCount + 1;
     
     // 保存新版本文件
     await saveVersionFile(promptId, newVersion, content);
     
     // 更新版本日志
     await updateVersionLog(promptId, newVersion, changeDescription);
     
     // 更新元数据
     await updateMetadata(promptId, newVersion);
   }
   ```

2. **版本文件命名规则**：

   * 当前版本：`current.md`

   * 历史版本：`v1.md`, `v2.md`, `v3.md`...

   * 版本日志：`version_log.json`

3. **版本差异对比**：

   ```dart
   // 使用 diff 算法对比版本差异
   Future<List<DiffResult>> compareVersions(
     String promptId, 
     int version1, 
     int version2
   ) async {
     final content1 = await loadVersionContent(promptId, version1);
     final content2 = await loadVersionContent(promptId, version2);
     return DiffUtil.compare(content1, content2);
   }
   ```

### 4.4 文件操作服务

**文件管理服务**：

```dart
class FileManagerService {
  /// 创建新的 Prompt 文件
  Future<String> createPrompt({
    required String title,
    required String content,
    required String format, // md, txt, doc, pdf
    String? category,
    List<String>? tags,
  }) async {
    final promptId = generateUUID();
    final promptDir = await createPromptDirectory(promptId);
    
    // 保存内容文件
    await saveContentFile(promptDir, content, format);
    
    // 创建元数据
    await createMetadata(promptDir, {
      'id': promptId,
      'title': title,
      'file_format': format,
      'category': category ?? 'general',
      'tags': tags ?? [],
      'created_at': DateTime.now().toIso8601String(),
      'version_count': 1,
      'current_version': 1,
    });
    
    // 创建初始版本
    await createInitialVersion(promptDir, content, format);
    
    // 更新全局索引
    await updateGlobalIndex(promptId, title, category, tags);
    
    return promptId;
  }
  
  /// 支持的文件格式处理
  Future<String> readFileContent(String filePath, String format) async {
    switch (format) {
      case 'md':
      case 'txt':
        return await File(filePath).readAsString();
      case 'doc':
        return await DocxReader.readContent(filePath);
      case 'pdf':
        return await PdfReader.extractText(filePath);
      default:
        throw UnsupportedError('不支持的文件格式: $format');
    }
  }
  
  /// 保存文件内容
  Future<void> saveFileContent(
    String filePath, 
    String content, 
    String format
  ) async {
    switch (format) {
      case 'md':
      case 'txt':
        await File(filePath).writeAsString(content);
        break;
      case 'doc':
        await DocxWriter.writeContent(filePath, content);
        break;
      case 'pdf':
        await PdfWriter.createFromText(filePath, content);
        break;
      default:
        throw UnsupportedError('不支持的文件格式: $format');
    }
  }
}
```

### 4.5 搜索和索引机制

**本地搜索实现**：

```dart
class SearchService {
  /// 全文搜索
  Future<List<SearchResult>> searchPrompts(String query) async {
    final index = await loadGlobalIndex();
    final results = <SearchResult>[];
    
    for (final prompt in index.prompts) {
      // 搜索标题和描述
      if (prompt.title.contains(query) || 
          prompt.description?.contains(query) == true) {
        results.add(SearchResult.fromPrompt(prompt, 'metadata'));
      }
      
      // 搜索文件内容
      final content = await loadPromptContent(prompt.id);
      if (content.contains(query)) {
        results.add(SearchResult.fromPrompt(prompt, 'content'));
      }
    }
    
    return results;
  }
  
  /// 按标签筛选
  Future<List<PromptInfo>> filterByTags(List<String> tags) async {
    final index = await loadGlobalIndex();
    return index.prompts.where((prompt) {
      return tags.every((tag) => prompt.tags.contains(tag));
    }).toList();
  }
}
```

## 5. 架构分层设计

### 5.1 GetX 架构分层

```dart
// 项目结构示例
lib/
├── app/
│   ├── data/
│   │   ├── models/          // 数据模型层
│   │   ├── providers/       // 数据提供者（API/DB）
│   │   └── repositories/    // 数据仓库层
│   ├── pages/
│   │   └── home/
│   │       ├── views/       // UI 视图层
│   │       ├── logic/       // 业务逻辑层 (Controller)
│   │       └── state/       // 状态管理层
│   ├── routes/              // 路由配置
│   ├── services/            // 全局服务
│   └── core/
│       ├── theme/           // 主题配置
│       ├── utils/           // 工具类
│       └── constants/       // 常量定义
```



### 5.2 文件结构调整规范
- 将所有主题和颜色配置文件迁移至 `data/themes` 目录下
- 将工具类文件统一整理到 `app/utils` 目录中

### 5.3 关键架构组件

**数据流架构**：

```mermaid
graph LR
    A[View] --> B[Logic]
    B --> C[Repository]
    C --> D[File System Provider]
    C --> E[Cloud Provider]
    D --> F[Local Files]
    E --> G[Supabase Storage]
    
    B --> H[State]
    H --> A
```

**文件同步策略**：

1. **本地优先**：所有操作首先在本地文件系统完成
2. **文件版本管理**：游客用户享有完整的本地版本控制功能
3. **后台同步**：定期或手动触发云端文件同步
4. **冲突解决**：基于文件修改时间的最后写入获胜策略
5. **离线支持**：完整的离线功能，包括版本管理，网络恢复后自动同步文件

## 6. 跨平台适配方案

### 6.1 Windows 桌面端适配

**窗口管理**：

* 使用 `window_manager` 包实现窗口尺寸记忆

* 最小窗口尺寸：1024x768px

* 支持最大化、最小化、关闭到系统托盘

* 窗口状态持久化存储

**文件系统权限**：

* 使用 `path_provider` 获取应用数据目录

* 实现文件导入导出功能

* 支持拖拽文件到应用窗口

**快捷键支持**：

```dart
// 快捷键配置示例
Map<String, VoidCallback> shortcuts = {
  'Ctrl+N': () => createNewPrompt(),
  'Ctrl+S': () => saveCurrentPrompt(),
  'Ctrl+F': () => openSearch(),
  'Ctrl+D': () => duplicatePrompt(),
  'F11': () => toggleFullscreen(),
};
```

### 6.2 Android 端适配

**软键盘处理**：

* 使用 `Scaffold.resizeToAvoidBottomInset: true`

* 编辑器页面使用 `SingleChildScrollView` 包装

* 实现智能滚动到输入焦点

**权限管理**：

```dart
// 权限申请示例
final permissions = [
  Permission.storage,        // 文件读写
  Permission.camera,         // 头像拍摄
  Permission.notification,   // 推送通知
];
```

**分享机制**：

* 使用 `share_plus` 实现 Prompt 分享

* 支持分享文本、文件、链接

* 集成系统分享面板

### 6.3 响应式布局实现

**断点设计**：

```dart
class ScreenBreakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}

// 响应式布局组件
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;
  
  // 根据屏幕尺寸选择布局
}
```

**自适应导航**：

* 桌面端：左侧固定导航栏

* 平板端：可折叠侧边栏

* 手机端：底部导航栏 + 抽屉菜单

这个技术架构文档提供了完整的技术选型、数据库设计、架构分层和跨平台适配方案。开发者可以基于这个架构直接开始编码实现。
