import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'version_logic.dart';
import 'version_state.dart';
import '../../data/models/prompt_version_model.dart';

/// 版本管理页面视图
class VersionView extends StatelessWidget {
  const VersionView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(VersionLogic());
    final state = logic.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(logic, state),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3a6186), Color(0xFF89253e)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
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
              return _buildVersionTimeline(logic, state);
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(() => state.selectedVersions.length == 2
          ? FloatingActionButton.extended(
              onPressed: () {/* TODO: logic.compareVersions(); */},
              label: const Text('对比'),
              icon: const Icon(Icons.compare_arrows),
            )
          : const SizedBox.shrink()),
    );
  }

  PreferredSizeWidget _buildAppBar(VersionLogic logic, VersionState state) {
    return AppBar(
      backgroundColor: Colors.white.withOpacity(0.1),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Obx(() => Text(
            '版本历史 (${state.filteredVersions.length})',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          )),
      actions: [
        // ... [排序等按钮] ...
      ],
    );
  }

  Widget _buildVersionTimeline(VersionLogic logic, VersionState state) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.filteredVersions.length,
      itemBuilder: (context, index) {
        final version = state.filteredVersions[index];
        return _buildTimelineItem(logic, state, version, index == 0);
      },
    );
  }

  Widget _buildTimelineItem(VersionLogic logic, VersionState state,
      PromptVersionModel version, bool isFirst) {
    final isSelected = state.selectedVersions.contains(version.id);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTimelineIndicator(isFirst),
          Expanded(child: _buildVersionCard(logic, version, isSelected)),
        ],
      ),
    );
  }

  Widget _buildTimelineIndicator(bool isFirst) {
    return Column(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFirst ? Colors.white : Colors.white54,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
        Expanded(
          child: Container(
            width: 2,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  Widget _buildVersionCard(
      VersionLogic logic, PromptVersionModel version, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.3)
                  : Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => logic.toggleVersionSelection(version.id),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '版本 ${version.versionNumber}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            DateFormat('yyyy-MM-dd HH:mm')
                                .format(version.createdAt as DateTime),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white30),
                      Text(
                        version.changeSummary,
                        style: const TextStyle(
                            color: Colors.white, fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        version.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white70, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
