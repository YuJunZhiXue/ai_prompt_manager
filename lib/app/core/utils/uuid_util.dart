import 'package:uuid/uuid.dart';

/// UUID (Universally Unique Identifier) 是一种全球唯一的ID。
/// 这个工具类用于生成和处理 UUID，确保我们创建的数据有唯一的标识符。
class UuidUtil {
  // 创建一个 Uuid 实例。`const` 确保这个实例在编译时就确定，并且是单例。
  static const Uuid _uuid = Uuid();

  /// 系统预定义的特殊ID前缀
  /// 用于识别那些不是由用户创建，而是由系统内置的默认数据。
  static const List<String> _systemPrefixes = ['system', 'default', 'template'];

  /// 生成新的UUID (v4)
  /// v4 版本的 UUID 是基于随机数生成的，能保证极高的唯一性。
  /// @return 返回一个标准的UUID v4格式字符串，例如: '123e4567-e89b-12d3-a456-426614174000'
  static String generate() {
    return _uuid.v4();
  }

  /// 生成带前缀的ID
  /// @param [prefix] ID前缀, 如 'prompt', 'user' 等。
  /// @return 返回一个带前缀的ID，例如: 'prompt_123e4567-e89b-12d3-a456-426614174000'
  /// 这样做的好处是，通过ID本身就能大致判断出它属于哪种类型的数据。
  static String generateWithPrefix(String prefix) {
    return '${prefix}_${_uuid.v4()}';
  }

  /// 检查是否为系统预定义的特殊ID
  /// @param [id] 需要检查的ID字符串。
  /// @return 如果ID是系统ID，返回 `true`，否则返回 `false`。
  static bool isSystemId(String id) {
    // 遍历所有系统前缀
    for (final prefix in _systemPrefixes) {
      // 检查ID是否完全匹配前缀，或者以前缀开头（例如 'system_default_prompt'）
      if (id == prefix || id.startsWith('${prefix}_')) {
        return true;
      }
    }
    // 如果都不匹配，则不是系统ID
    return false;
  }
}
