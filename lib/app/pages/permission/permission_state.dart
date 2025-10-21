/// 权限授权页面状态 - Permission Authorization State
///
/// 管理权限授权页面的状态数据
/// Manages permission authorization page state data
class PermissionState {
  /// 是否正在请求权限 - Whether requesting permissions
  bool isRequestingPermissions = false;

  /// 权限请求结果 - Permission request result
  bool permissionGranted = false;

  /// 是否正在加载 - Whether loading
  bool isLoading = false;

  /// 错误信息 - Error message
  String? errorMessage;
}
