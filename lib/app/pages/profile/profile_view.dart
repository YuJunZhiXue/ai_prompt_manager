import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_logic.dart';

/// 用户资料页面视图
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileLogic>(
      init: ProfileLogic(),
      builder: (logic) {
        // 游客模式界面
        if (logic.state.isGuest) {
          return _buildGuestView(logic);
        }

        return logic.state.isLoading && logic.state.profile == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: logic.refreshData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildProfileHeader(logic),
                      const SizedBox(height: 24),
                      _buildStatsSection(logic),
                      const SizedBox(height: 24),
                      _buildProfileForm(logic),
                      const SizedBox(height: 32),
                      _buildActionButtons(logic),
                    ],
                  ),
                ),
              );
      },
    );
  }

  /// 构建资料头部
  Widget _buildProfileHeader(ProfileLogic logic) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 头像
          GestureDetector(
            onTap: logic.state.isEditing ? logic.pickImage : null,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue[100],
                  backgroundImage: logic.state.profile != null && 
                      logic.state.profile!.avatarUrl.isNotEmpty
                      ? NetworkImage(logic.state.profile!.avatarUrl)
                      : null,
                  child: logic.state.profile == null || 
                      logic.state.profile!.avatarUrl.isEmpty
                      ? Text(
                          logic.state.profile != null && logic.state.profile!.fullName.isNotEmpty
                              ? logic.state.profile!.fullName[0].toUpperCase()
                              : logic.state.profile != null && logic.state.profile!.username.isNotEmpty
                                  ? logic.state.profile!.username[0].toUpperCase()
                                  : 'U',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        )
                      : null,
                ),
                if (logic.state.isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue[600],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // 用户名和全名
          Text(
            logic.state.profile?.fullName ?? 
            logic.state.profile?.username ?? 
            '未设置姓名',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (logic.state.profile?.username != null && 
              logic.state.profile?.fullName != null &&
              logic.state.profile?.username != logic.state.profile?.fullName)
            Text(
              '@${logic.state.profile?.username ?? ''}',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          
          // 邮箱
          const SizedBox(height: 8),
          Text(
            logic.state.profile?.email ?? '',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          
          // 个人简介
          if (logic.state.profile != null && logic.state.profile!.bio.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              logic.state.profile!.bio,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ],
          
          // 位置和网站
          if ((logic.state.profile != null && logic.state.profile!.location.isNotEmpty) ||
              (logic.state.profile != null && logic.state.profile!.websiteUrl.isNotEmpty)) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (logic.state.profile != null && logic.state.profile!.location.isNotEmpty) ...[
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    logic.state.profile!.location,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
                if ((logic.state.profile != null && logic.state.profile!.location.isNotEmpty) &&
                    (logic.state.profile != null && logic.state.profile!.websiteUrl.isNotEmpty))
                  const SizedBox(width: 16),
                if (logic.state.profile != null && logic.state.profile!.websiteUrl.isNotEmpty) ...[
                  Icon(Icons.link, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    logic.state.profile!.websiteUrl,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 构建统计数据部分
  Widget _buildStatsSection(ProfileLogic logic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('提示词', logic.state.totalPrompts, Icons.auto_awesome),
          _buildStatItem('点赞', logic.state.totalLikes, Icons.favorite),
          _buildStatItem('浏览', logic.state.totalViews, Icons.visibility),
          _buildStatItem('收藏', logic.state.totalFavorites, Icons.bookmark),
        ],
      ),
    );
  }

  /// 构建统计项
  Widget _buildStatItem(String label, int count, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue[600], size: 24),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  /// 构建资料表单
  Widget _buildProfileForm(ProfileLogic logic) {
    if (!logic.state.isEditing) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '编辑资料',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // 错误信息显示
          if (logic.state.errorMessage.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Text(
                logic.state.errorMessage,
                style: TextStyle(
                  color: Colors.red[700],
                  fontSize: 14,
                ),
              ),
            ),

          _buildTextField(
            controller: logic.state.usernameController,
            label: '用户名',
            hint: '请输入用户名',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          
          _buildTextField(
            controller: logic.state.fullNameController,
            label: '姓名',
            hint: '请输入姓名',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 16),
          
          _buildTextField(
            controller: logic.state.bioController,
            label: '个人简介',
            hint: '介绍一下自己',
            icon: Icons.description_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          
          _buildTextField(
            controller: logic.state.websiteController,
            label: '网站',
            hint: '个人网站或博客地址',
            icon: Icons.link,
          ),
          const SizedBox(height: 16),
          
          _buildTextField(
            controller: logic.state.locationController,
            label: '位置',
            hint: '所在城市或地区',
            icon: Icons.location_on_outlined,
          ),
        ],
      ),
    );
  }

  /// 构建输入框
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.grey[500]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[600]!),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  /// 构建操作按钮
  Widget _buildActionButtons(ProfileLogic logic) {
    return Column(
      children: [
        // 退出登录按钮
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: logic.state.isLoading ? null : logic.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('退出登录'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              side: BorderSide(color: Colors.grey[300]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        
        // 删除账户按钮
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: logic.state.isLoading ? null : logic.deleteAccount,
            icon: const Icon(Icons.delete_forever),
            label: const Text('删除账户'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red[600],
              side: BorderSide(color: Colors.red[300]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建游客模式界面
  Widget _buildGuestView(ProfileLogic logic) {
    return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 游客头像
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline,
                  size: 60,
                  color: Colors.blue[600],
                ),
              ),
              const SizedBox(height: 24),
              
              // 游客提示
              Text(
                '游客模式',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),
              
              Text(
                '登录后可以保存和同步您的 Prompt 数据',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 40),
              
              // 登录按钮
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: logic.goToLogin,
                  icon: const Icon(Icons.login),
                  label: const Text('登录账户'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // 功能说明
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '登录后您可以：',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureItem('云端同步 Prompt 数据'),
                    _buildFeatureItem('创建和管理个人 Prompt 库'),
                    _buildFeatureItem('查看版本历史记录'),
                    _buildFeatureItem('收藏和分享 Prompt'),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// 构建功能项
  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Colors.green[600],
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}