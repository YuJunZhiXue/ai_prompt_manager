import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_logic.dart';
import 'home_state.dart';
import '../../data/widgets/prompt_card.dart';
import '../../data/widgets/search_bar_widget.dart';
import '../../data/widgets/sort_menu.dart';
import '../../core/enums/app_enums.dart';
import '../profile/profile_view.dart'; // 引入 ProfileView

/// 主页视图 - Home View
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(HomeLogic());
    final state = logic.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true, // 让 body 延伸到 AppBar 后面
      appBar: _buildAppBar(logic, state),
      body: Stack(
        children: [
          // 统一的玻璃拟态背景
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E3192), Color(0xFF1BFFFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // 主要内容
          SafeArea(
            bottom: false, // 底部安全区由 BottomNavigationBar 处理
            child: Obx(() => IndexedStack(
                  index: state.tabIndex.value,
                  children: [
                    _buildPromptManagementPage(logic, state),
                    _buildCommunityPage(), // 社区页面
                    _buildTeamPage(), // 团队页面
                    const ProfileView(), // 我的页面
                  ],
                )),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(logic, state),
      floatingActionButton:
          Obx(() => (state.tabIndex.value == 0 && !state.isSelectionMode.value)
              ? FloatingActionButton(
                  onPressed: logic.createNewPrompt,
                  tooltip: '创建新 Prompt',
                  child: const Icon(Icons.add),
                )
              : const SizedBox.shrink()),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar(HomeLogic logic, HomeState state) {
    return AppBar(
      title: Obx(() => Text(
            _getPageTitle(state.tabIndex.value),
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          )),
      centerTitle: true,
      backgroundColor: Colors.white.withOpacity(0.1), // AppBar 也带玻璃效果
      elevation: 0,
      actions: _buildAppBarActions(logic, state),
    );
  }

  String _getPageTitle(int index) {
    switch (index) {
      case 0:
        return "Prompt 工作台";
      case 1:
        return "社区分享";
      case 2:
        return "团队协作";
      case 3:
        return "我的";
      default:
        return "";
    }
  }

  List<Widget> _buildAppBarActions(HomeLogic logic, HomeState state) {
    // 只在 Prompt 管理页面显示操作按钮
    if (state.tabIndex.value != 0) return [];

    return [
      IconButton(
        icon: Icon(state.showSearchBar.value ? Icons.search_off : Icons.search,
            color: Colors.white),
        onPressed: logic.toggleSearchBar,
      ),
      Obx(() => IconButton(
            icon: Icon(
                state.viewMode.value == ViewMode.list
                    ? Icons.grid_view
                    : Icons.view_list,
                color: Colors.white),
            onPressed: logic.toggleViewMode,
          )),
      Obx(() => SortMenu(
            currentSortType: state.sortType.value,
            onSortChanged: logic.onSortChanged,
          )),
    ];
  }

  Widget _buildPromptManagementPage(HomeLogic logic, HomeState state) {
    return Column(
      children: [
        Obx(() => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: state.showSearchBar.value ? 80 : 0,
              child: state.showSearchBar.value
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      child: SearchBarWidget(
                        controller: state.searchController,
                        onChanged: (value) {}, // Logic 中已用 listener 处理
                      ),
                    )
                  : const SizedBox.shrink(),
            )),
        // FilterChips...
        Expanded(
          child: Obx(() {
            if (state.isLoading.value) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.white));
            }
            if (state.errorMessage.value.isNotEmpty) {
              return Center(
                  child: Text(state.errorMessage.value,
                      style: const TextStyle(color: Colors.white)));
            }
            if (state.filteredPrompts.isEmpty) {
              return const Center(
                  child: Text("没有找到任何 Prompt",
                      style: TextStyle(color: Colors.white70)));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.filteredPrompts.length,
              itemBuilder: (context, index) {
                final prompt = state.filteredPrompts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: PromptCard(
                    prompt: prompt,
                    onTap: () => logic.viewPromptDetail(prompt.id),
                    onLongPress: () => logic.enterSelectionMode(prompt.id),
                    onEdit: () => logic.editPrompt(prompt.id),
                    onDelete: () => logic.deletePrompt(prompt.id),
                    // ... 其他回调
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  // 社区和团队页面的占位符
  Widget _buildCommunityPage() => const Center(
      child: Text("社区页面 - 施工中",
          style: TextStyle(color: Colors.white, fontSize: 24)));
  Widget _buildTeamPage() => const Center(
      child: Text("团队页面 - 施工中",
          style: TextStyle(color: Colors.white, fontSize: 24)));

  Widget _buildBottomNavigationBar(HomeLogic logic, HomeState state) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      color: Colors.black.withOpacity(0.3),
      child: Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(logic,
                  icon: Icons.widgets_outlined, label: "工作台", index: 0),
              _buildNavItem(logic,
                  icon: Icons.explore_outlined, label: "社区", index: 1),
              const SizedBox(width: 40), // 为 FAB 留出空间
              _buildNavItem(logic,
                  icon: Icons.group_outlined, label: "团队", index: 2),
              _buildNavItem(logic,
                  icon: Icons.person_outline, label: "我的", index: 3),
            ],
          )),
    );
  }

  Widget _buildNavItem(HomeLogic logic,
      {required IconData icon, required String label, required int index}) {
    final isSelected = logic.state.tabIndex.value == index;
    final color = isSelected ? Colors.white : Colors.white.withOpacity(0.6);
    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: () => logic.setTabIndex(index),
      tooltip: label,
    );
  }
}
