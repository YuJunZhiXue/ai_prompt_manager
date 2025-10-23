# Prompt 管理应用技术架构文档 (修订版 V2.0)

## 1. 架构设计

```mermaid
graph TD
    A[用户界面层] --> B[Flutter App - GetX架构]
    B --> D[Supabase云端服务]
    B --> C[本地缓存存储]
    
    subgraph "Flutter 应用层"
        B1[View Layer - UI组件]
        B2[Logic Layer - 业务逻辑]
        B3[State Layer - 状态管理]
        B4[Model Layer - 数据模型]
        B5[Service Layer - 服务层]
    end
    
    subgraph "本地缓存存储"
        C1[SharedPreferences - 应用配置]
        C2[临时缓存 - 离线数据]
        C3[用户偏好设置]
    end
    
    subgraph "Supabase云端服务"
        D1[PostgreSQL数据库]
        D2[Authentication - 用户认证]
        D3[实时订阅 - 数据同步]
        D4[云端默认模板]
        D5[版本管理系统]
    end
    
    B --> B1
    B --> B2
    B --> B3
    B --> B4
    B --> B5
    
    C --> C1
    C --> C2
    C --> C3
    
    D --> D1
    D --> D2
    D --> D3
    D --> D4
    D --> D5
```

## 2. 技术描述

### 核心技术栈

* **前端框架**: Flutter 3.19 + GetX 4.6.6

* **状态管理**: GetX (GetxController → Logic)

* **本地缓存**: SharedPreferences + 临时文件缓存

* **数据格式**: JSON + Markdown

* **版本控制**: 基于Supabase的版本管理系统

* **云端服务**: Supabase (默认启用，支持游客模式)

* **UI 组件**: Material Design 3 + 自定义组件

* **富文本编辑**: flutter\_quill + markdown

* **代码高亮**: flutter\_highlight

* **文件操作**: file\_picker + share\_plus + path\_provider

* **文档处理**: syncfusion\_flutter\_pdf + docx\_to\_text

### 依赖包选择说明

**存储方案对比与推荐**：

| 方案       | 优点               | 缺点            | 适用场景    |
| -------- | ---------------- | ------------- | ------- |
| Supabase | 实时同步、认证集成、云端备份、版本管理   | 需网络连接      | 主要存储 ✅  |
| 本地缓存   | 快速访问、离线可用        | 存储容量有限、不适合长期存储     | 临时缓存 ✅    |
| SQLite   | 性能优秀、结构化查询       | 格式限制、迁移复杂     | 不适用     |
| Hive     | 轻量快速、类型安全        | 功能有限、格式单一     | 配置存储    |

**最终推荐方案**：Supabase + 本地缓存混合架构

* **云端优先**：所有 Prompt 数据默认存储在 Supabase 云端，支持游客模式和注册用户

* **版本管理**：通过 Supabase 数据库表结构实现完整版本管理系统

* **本地缓存**：使用临时缓存确保离线可用和快速访问

* **数据同步**：实现自动同步机制，确保数据一致性

## 3. 路由定义

| 路由           | 页面用途                  | 访问方式 |
| ------------ | --------------------- | ------ |
| /            | 主页面，显示 Prompt 列表和搜索功能 | 默认页面，应用启动后直接进入 |
| /splash      | 闪屏页面，应用启动页           | 应用启动时显示，自动跳转至主页面 |
| /edit/:id?   | 编辑页面，新建或编辑指定 Prompt   | 从主页面点击新建或编辑按钮 |
| /detail/:id  | 详情页面，查看 Prompt 详细内容   | 从主页面点击Prompt卡片 |
| /version/:id | 版本管理页面，查看历史版本和对比      | 从详情页面点击版本历史按钮 |
| /profile     | 个人资料页面，可选登录入口         | 从底部导航栏点击"我的"选项 |
| /settings    | 设置页面，应用配置和用户偏好        | 从个人资料页面点击设置图标 |
| /search      | 搜索页面，高级搜索和筛选          | 从主页面点击搜索图标 |

## 4. Supabase数据库设计

### 4.1 数据库表结构

根据提供的数据库图片，实现以下表结构：

```sql
-- 用户资料表
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    email VARCHAR(255),
    username VARCHAR(100),
    full_name VARCHAR(100),
    avatar_url TEXT,
    bio TEXT,
    website_url TEXT,
    location VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Prompt主表
CREATE TABLE prompts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    content TEXT NOT NULL,
    category VARCHAR(100),
    tags TEXT,
    status prompt_status DEFAULT 'draft',
    is_public BOOLEAN DEFAULT false,
    language VARCHAR(10) DEFAULT 'zh',
    version_number INTEGER DEFAULT 1,
    like_count INTEGER DEFAULT 0,
    favorite_count INTEGER DEFAULT 0,
    view_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Prompt版本表
CREATE TABLE prompt_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prompt_id UUID REFERENCES prompts(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id),
    version_number INTEGER NOT NULL,
    title VARCHAR(255),
    content TEXT NOT NULL,
    description TEXT,
    change_summary TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 用户交互表
CREATE TABLE user_interactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id),
    prompt_id UUID REFERENCES prompts(id) ON DELETE CASCADE,
    interaction_type interaction_type NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 评论表
CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prompt_id UUID REFERENCES prompts(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id),
    parent_id UUID REFERENCES comments(id),
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### 4.2 枚举类型定义

```sql
-- Prompt状态枚举
CREATE TYPE prompt_status AS ENUM ('draft', 'published', 'archived');

-- 用户交互类型枚举
CREATE TYPE interaction_type AS ENUM ('like', 'favorite', 'view', 'share');
```

### 4.3 索引和权限设置

```sql
-- 创建索引以优化查询性能
CREATE INDEX idx_prompts_user_id ON prompts(user_id);
CREATE INDEX idx_prompts_category ON prompts(category);
CREATE INDEX idx_prompts_status ON prompts(status);
CREATE INDEX idx_prompts_created_at ON prompts(created_at DESC);
CREATE INDEX idx_prompt_versions_prompt_id ON prompt_versions(prompt_id);
CREATE INDEX idx_user_interactions_user_id ON user_interactions(user_id);
CREATE INDEX idx_user_interactions_prompt_id ON user_interactions(prompt_id);

-- 设置行级安全策略 (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE prompts ENABLE ROW LEVEL SECURITY;
ALTER TABLE prompt_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;

-- 基础权限策略
-- 允许匿名用户查看公开内容和创建临时内容
CREATE POLICY "Allow anonymous read public prompts" ON prompts
    FOR SELECT USING (is_public = true OR user_id IS NULL);

CREATE POLICY "Allow anonymous create prompts" ON prompts
    FOR INSERT WITH CHECK (user_id IS NULL);

-- 允许认证用户管理自己的内容
CREATE POLICY "Users can manage own prompts" ON prompts
    FOR ALL USING (auth.uid() = user_id);

-- 版本管理权限
CREATE POLICY "Allow version management" ON prompt_versions
    FOR ALL USING (auth.uid() = user_id OR user_id IS NULL);
```

### 4.4 云端默认模板数据

```sql
-- 插入默认模板数据
INSERT INTO prompts (id, title, description, content, category, tags, is_public, user_id) VALUES
('template-001', '代码审查助手', '帮助开发者进行代码审查和优化建议', 
 '请作为一名资深的代码审查专家，对以下代码进行详细审查...', 
 '开发工具', 'code,review,development', true, NULL),
 
('template-002', '文案创作助手', '协助创作各类营销文案和内容', 
 '请作为一名专业的文案策划师，根据以下要求创作文案...', 
 '内容创作', 'writing,marketing,content', true, NULL),
 
('template-003', '学习计划制定', '帮助制定个性化学习计划', 
 '请作为一名教育专家，为我制定一个关于[学习主题]的学习计划...', 
 '教育学习', 'education,planning,learning', true, NULL);
```

## 5. API接口定义

### 5.1 Supabase API接口

#### 5.1.1 Prompt管理接口

**获取公开模板列表**
```typescript
// 获取云端默认模板
async function getPublicTemplates(): Promise<Prompt[]> {
  const { data, error } = await supabase
    .from('prompts')
    .select('*')
    .eq('is_public', true)
    .eq('user_id', null)
    .order('created_at', { ascending: false });
  
  if (error) throw error;
  return data;
}
```

**创建新Prompt（游客模式）**
```typescript
async function createPrompt(prompt: CreatePromptRequest): Promise<Prompt> {
  const { data, error } = await supabase
    .from('prompts')
    .insert({
      title: prompt.title,
      description: prompt.description,
      content: prompt.content,
      category: prompt.category,
      tags: prompt.tags,
      user_id: null, // 游客模式
      status: 'draft'
    })
    .select()
    .single();
  
  if (error) throw error;
  return data;
}
```

**保存Prompt版本**
```typescript
async function savePromptVersion(
  promptId: string, 
  content: string, 
  changeSummary?: string
): Promise<PromptVersion> {
  // 1. 更新主表版本号
  const { data: prompt } = await supabase
    .from('prompts')
    .select('version_number')
    .eq('id', promptId)
    .single();
  
  const newVersionNumber = (prompt?.version_number || 0) + 1;
  
  // 2. 创建版本记录
  const { data, error } = await supabase
    .from('prompt_versions')
    .insert({
      prompt_id: promptId,
      version_number: newVersionNumber,
      content: content,
      change_summary: changeSummary || '版本更新',
      user_id: null
    })
    .select()
    .single();
  
  // 3. 更新主表
  await supabase
    .from('prompts')
    .update({ 
      content: content,
      version_number: newVersionNumber,
      updated_at: new Date().toISOString()
    })
    .eq('id', promptId);
  
  if (error) throw error;
  return data;
}
```

**获取版本历史**
```typescript
async function getPromptVersions(promptId: string): Promise<PromptVersion[]> {
  const { data, error } = await supabase
    .from('prompt_versions')
    .select('*')
    .eq('prompt_id', promptId)
    .order('version_number', { ascending: false });
  
  if (error) throw error;
  return data;
}
```

#### 5.1.2 用户认证接口（可选）

**用户注册**
```typescript
async function signUp(email: string, password: string): Promise<AuthResponse> {
  const { data, error } = await supabase.auth.signUp({
    email,
    password
  });
  
  if (error) throw error;
  return data;
}
```

**用户登录**
```typescript
async function signIn(email: string, password: string): Promise<AuthResponse> {
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password
  });
  
  if (error) throw error;
  return data;
}
```

### 5.2 数据类型定义

```typescript
interface Prompt {
  id: string;
  user_id?: string;
  title: string;
  description?: string;
  content: string;
  category?: string;
  tags?: string;
  status: 'draft' | 'published' | 'archived';
  is_public: boolean;
  language: string;
  version_number: number;
  like_count: number;
  favorite_count: number;
  view_count: number;
  created_at: string;
  updated_at: string;
}

interface PromptVersion {
  id: string;
  prompt_id: string;
  user_id?: string;
  version_number: number;
  title?: string;
  content: string;
  description?: string;
  change_summary?: string;
  created_at: string;
}

interface CreatePromptRequest {
  title: string;
  description?: string;
  content: string;
  category?: string;
  tags?: string;
}
```
  
## 6. 应用启动流程优化

### 6.1 启动流程设计

```mermaid
graph TD
    A[应用启动] --> B[闪屏页面显示]
    B --> C[初始化Supabase客户端]
    C --> D[检查网络连接]
    D --> E[加载云端默认模板]
    E --> F[初始化本地缓存]
    F --> G[直接进入主页面]
    G --> H[游客模式运行]
    
    H --> I[用户点击"我的"页面]
    I --> J[显示可选登录入口]
    J --> K{用户选择}
    K -->|登录| L[显示登录界面]
    K -->|继续游客模式| M[返回主页面]
    L --> N[登录成功]
    N --> O[数据合并处理]
    O --> P[更新用户状态]
```

### 6.2 导航错误修复方案

**问题分析**：
- 导航器锁定状态检查不足
- 路由处理逻辑存在断言失败
- 页面状态管理不当

**解决方案**：

```dart
class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = 
      GlobalKey<NavigatorState>();
  
  /// 安全导航方法
  static Future<T?> safePush<T>(String routeName, {Object? arguments}) async {
    try {
      // 检查导航器状态
      if (navigatorKey.currentState == null) {
        debugPrint('Navigator not ready');
        return null;
      }
      
      // 检查是否已在目标页面
      final currentRoute = ModalRoute.of(navigatorKey.currentContext!)?.settings.name;
      if (currentRoute == routeName) {
        debugPrint('Already on route: $routeName');
        return null;
      }
      
      return await navigatorKey.currentState!.pushNamed(
        routeName,
        arguments: arguments,
      );
    } catch (e) {
      debugPrint('Navigation error: $e');
      return null;
    }
  }
  
  /// 安全返回方法
  static void safePop<T>([T? result]) {
    try {
      if (navigatorKey.currentState?.canPop() == true) {
        navigatorKey.currentState!.pop(result);
      }
    } catch (e) {
      debugPrint('Pop error: $e');
    }
  }
}
```

### 6.3 数据流程完整实现

**数据保存流程**：

```dart
class PromptService {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  /// 完整的数据保存流程
  Future<Prompt> savePromptWithVersion({
    required String title,
    required String content,
    String? description,
    String? category,
    List<String>? tags,
    String? promptId,
  }) async {
    try {
      Prompt savedPrompt;
      
      if (promptId == null) {
        // 创建新Prompt
        savedPrompt = await _createNewPrompt(
          title: title,
          content: content,
          description: description,
          category: category,
          tags: tags,
        );
      } else {
        // 更新现有Prompt并创建版本
        savedPrompt = await _updatePromptWithVersion(
          promptId: promptId,
          title: title,
          content: content,
          description: description,
        );
      }
      
      // 立即刷新UI显示
      Get.find<HomeController>().refreshPromptList();
      
      return savedPrompt;
    } catch (e) {
      debugPrint('Save error: $e');
      rethrow;
    }
  }
  
  /// 创建新Prompt
  Future<Prompt> _createNewPrompt({
    required String title,
    required String content,
    String? description,
    String? category,
    List<String>? tags,
  }) async {
    final response = await _supabase
        .from('prompts')
        .insert({
          'title': title,
          'description': description,
          'content': content,
          'category': category ?? '默认分类',
          'tags': tags?.join(',') ?? '',
          'user_id': null, // 游客模式
          'status': 'draft',
          'version_number': 1,
        })
        .select()
        .single();
    
    // 创建初始版本记录
    await _supabase.from('prompt_versions').insert({
      'prompt_id': response['id'],
      'version_number': 1,
      'content': content,
      'change_summary': '初始版本',
      'user_id': null,
    });
    
    return Prompt.fromJson(response);
  }
  
  /// 更新Prompt并创建版本
  Future<Prompt> _updatePromptWithVersion({
    required String promptId,
    required String title,
    required String content,
    String? description,
  }) async {
    // 获取当前版本号
    final currentPrompt = await _supabase
        .from('prompts')
        .select('version_number')
        .eq('id', promptId)
        .single();
    
    final newVersionNumber = (currentPrompt['version_number'] as int) + 1;
    
    // 更新主记录
    final response = await _supabase
        .from('prompts')
        .update({
          'title': title,
          'description': description,
          'content': content,
          'version_number': newVersionNumber,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', promptId)
        .select()
        .single();
    
    // 创建版本记录
    await _supabase.from('prompt_versions').insert({
      'prompt_id': promptId,
      'version_number': newVersionNumber,
      'content': content,
      'change_summary': '版本更新',
      'user_id': null,
    });
    
    return Prompt.fromJson(response);
  }
}
```

## 7. 代码优化规范

### 7.1 基础代码规范

**命名规范**：
- 类名使用 PascalCase：`PromptController`
- 方法名使用 camelCase：`savePrompt()`
- 变量名使用 camelCase：`promptList`
- 常量使用 UPPER_SNAKE_CASE：`MAX_PROMPT_LENGTH`

**注释规范**：
```dart
/// Prompt管理服务类
/// 
/// 负责处理Prompt的CRUD操作，包括：
/// - 创建新的Prompt
/// - 更新现有Prompt
/// - 版本管理
/// - 云端同步
class PromptService {
  /// 保存Prompt并创建版本
  /// 
  /// [title] Prompt标题
  /// [content] Prompt内容
  /// [promptId] 可选，更新现有Prompt时提供
  /// 
  /// 返回保存后的Prompt对象
  Future<Prompt> savePromptWithVersion({
    required String title,
    required String content,
    String? promptId,
  }) async {
    // 实现代码...
  }
}
```

### 7.2 错误处理规范

```dart
class ErrorHandler {
  /// 统一错误处理
  static void handleError(dynamic error, {String? context}) {
    String errorMessage;
    
    if (error is PostgrestException) {
      errorMessage = '数据库操作失败: ${error.message}';
    } else if (error is AuthException) {
      errorMessage = '认证失败: ${error.message}';
    } else if (error is SocketException) {
      errorMessage = '网络连接失败，请检查网络设置';
    } else {
      errorMessage = '操作失败: ${error.toString()}';
    }
    
    debugPrint('Error in $context: $errorMessage');
    
    // 显示用户友好的错误提示
    Get.snackbar(
      '操作失败',
      errorMessage,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade800,
    );
  }
}
```

### 7.3 性能优化规范

**列表优化**：
```dart
class OptimizedPromptList extends StatelessWidget {
  final List<Prompt> prompts;
  
  const OptimizedPromptList({Key? key, required this.prompts}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // 使用itemExtent提高性能
      itemExtent: 120.0,
      itemCount: prompts.length,
      itemBuilder: (context, index) {
        final prompt = prompts[index];
        return PromptCard(
          key: ValueKey(prompt.id), // 使用稳定的key
          prompt: prompt,
        );
      },
    );
  }
}
```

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
