import 'package:uuid/uuid.dart';
import 'logger_util.dart';

/// UUID工具类 - UUID Utility
/// 提供UUID生成、验证和格式处理功能，支持特殊值处理
class UuidUtil {
  static const Uuid _uuid = Uuid();

  /// 系统预定义的特殊ID前缀
  static const List<String> _systemPrefixes = [
    'system',
    'default',
    'template',
    'sample',
  ];

  /// 生成新的UUID
  /// 返回标准的UUID v4格式
  static String generate() {
    final uuid = _uuid.v4();
    LoggerUtil.debug('Generated new UUID: $uuid', tag: 'UuidUtil');
    return uuid;
  }

  /// 生成带前缀的ID
  /// [prefix] ID前缀，如 'prompt', 'user' 等
  /// [useTimestamp] 是否使用时间戳而不是UUID
  static String generateWithPrefix(String prefix, {bool useTimestamp = false}) {
    final id = useTimestamp
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : _uuid.v4();
    final result = '${prefix}_$id';
    LoggerUtil.debug('Generated prefixed ID: $result', tag: 'UuidUtil');
    return result;
  }

  /// 验证UUID格式是否有效
  /// 支持标准UUID和特殊系统ID
  static bool isValid(String? id) {
    if (id == null || id.isEmpty) {
      return false;
    }

    // 检查是否为系统特殊ID
    if (isSystemId(id)) {
      return true;
    }

    // 检查是否为带前缀的ID
    if (isPrefixedId(id)) {
      return true;
    }

    // 检查是否为标准UUID格式
    return isStandardUuid(id);
  }

  /// 检查是否为标准UUID格式
  static bool isStandardUuid(String id) {
    final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
    return uuidRegex.hasMatch(id);
  }

  /// 检查是否为系统预定义的特殊ID
  /// 支持 'system', 'default', 'default_xxx' 等格式
  static bool isSystemId(String id) {
    // 直接匹配系统前缀
    for (final prefix in _systemPrefixes) {
      if (id == prefix || id.startsWith('${prefix}_')) {
        return true;
      }
    }
    return false;
  }

  /// 检查是否为带前缀的ID
  /// 格式：prefix_uuid 或 prefix_timestamp
  static bool isPrefixedId(String id) {
    if (!id.contains('_')) {
      return false;
    }

    final parts = id.split('_');
    if (parts.length < 2) {
      return false;
    }

    final suffix = parts.sublist(1).join('_');

    // 检查后缀是否为UUID或时间戳
    return isStandardUuid(suffix) || _isTimestamp(suffix);
  }

  /// 检查是否为时间戳格式
  static bool _isTimestamp(String value) {
    if (value.length < 10 || value.length > 13) {
      return false;
    }

    final timestamp = int.tryParse(value);
    if (timestamp == null) {
      return false;
    }

    // 检查时间戳是否在合理范围内（2000年到2100年）
    final minTimestamp = DateTime(2000).millisecondsSinceEpoch;
    final maxTimestamp = DateTime(2100).millisecondsSinceEpoch;

    return timestamp >= minTimestamp ~/ 1000 && timestamp <= maxTimestamp;
  }

  /// 标准化ID格式
  /// 确保ID格式符合系统要求
  static String normalize(String id) {
    if (id.isEmpty) {
      LoggerUtil.warning('Attempting to normalize empty ID', tag: 'UuidUtil');
      return generate();
    }

    // 如果已经是有效格式，直接返回
    if (isValid(id)) {
      return id;
    }

    // 尝试修复常见格式问题
    final trimmed = id.trim();
    if (isValid(trimmed)) {
      LoggerUtil.debug('Normalized ID by trimming: $id -> $trimmed',
          tag: 'UuidUtil');
      return trimmed;
    }

    // 如果无法修复，生成新的UUID
    LoggerUtil.warning('Invalid ID format, generating new UUID: $id',
        tag: 'UuidUtil');
    return generate();
  }

  /// 从ID中提取前缀
  /// 如果没有前缀，返回null
  static String? extractPrefix(String id) {
    if (!id.contains('_')) {
      return null;
    }

    final parts = id.split('_');
    return parts.first;
  }

  /// 从ID中提取后缀（UUID或时间戳部分）
  /// 如果没有后缀，返回原ID
  static String extractSuffix(String id) {
    if (!id.contains('_')) {
      return id;
    }

    final parts = id.split('_');
    return parts.sublist(1).join('_');
  }

  /// 检查两个ID是否相等
  /// 支持大小写不敏感比较
  static bool equals(String? id1, String? id2) {
    if (id1 == null && id2 == null) return true;
    if (id1 == null || id2 == null) return false;

    return id1.toLowerCase() == id2.toLowerCase();
  }

  /// 生成短ID（用于显示）
  /// 从完整UUID中提取前8位作为短ID
  static String toShortId(String id) {
    if (isSystemId(id)) {
      return id; // 系统ID直接返回
    }

    final suffix = extractSuffix(id);
    if (isStandardUuid(suffix)) {
      return suffix.substring(0, 8);
    }

    // 如果是时间戳，返回后6位
    if (_isTimestamp(suffix)) {
      return suffix.length > 6 ? suffix.substring(suffix.length - 6) : suffix;
    }

    // 其他情况返回前8位或全部
    return id.length > 8 ? id.substring(0, 8) : id;
  }

  /// 验证并修复Prompt ID
  /// 专门用于处理Prompt相关的ID验证和修复
  static String validatePromptId(String? id) {
    if (id == null || id.isEmpty) {
      return generateWithPrefix('prompt', useTimestamp: true);
    }

    // 如果是系统ID，直接返回
    if (isSystemId(id)) {
      LoggerUtil.debug('Validated system prompt ID: $id', tag: 'UuidUtil');
      return id;
    }

    // 如果是有效ID，返回
    if (isValid(id)) {
      LoggerUtil.debug('Validated prompt ID: $id', tag: 'UuidUtil');
      return id;
    }

    // 尝试添加prompt前缀
    if (!id.startsWith('prompt_')) {
      final prefixedId = 'prompt_$id';
      if (isValid(prefixedId)) {
        LoggerUtil.debug('Fixed prompt ID by adding prefix: $id -> $prefixedId',
            tag: 'UuidUtil');
        return prefixedId;
      }
    }

    // 无法修复，生成新的
    final newId = generateWithPrefix('prompt', useTimestamp: true);
    LoggerUtil.warning('Invalid prompt ID, generated new one: $id -> $newId',
        tag: 'UuidUtil');
    return newId;
  }

  /// 批量验证ID列表
  /// 返回验证结果和修复后的ID列表
  static Map<String, dynamic> validateIds(List<String> ids) {
    final results = <String, bool>{};
    final fixedIds = <String>[];

    for (final id in ids) {
      final isValidId = isValid(id);
      results[id] = isValidId;
      fixedIds.add(isValidId ? id : normalize(id));
    }

    return {
      'results': results,
      'fixedIds': fixedIds,
      'hasInvalid': results.values.contains(false),
    };
  }
}
