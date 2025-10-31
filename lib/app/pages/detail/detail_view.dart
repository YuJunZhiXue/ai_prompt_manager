import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'detail_logic.dart';
import 'detail_state.dart';

/// 详情页面视图
class DetailView extends StatelessWidget {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(DetailLogic());
    final state = logic.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(logic, state),
      body: Stack(
        children: [
          // 背景
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF89F7FE), Color(0xFF66A6FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // 内容
          Obx(() {
            if (state.isLoading.value) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.white));
            }
            if (state.errorMessage.value.isNotEmpty) {
              return Center(
                  child: Text(state.errorMessage.value,
                      style: const TextStyle(color: Colors.white)));
            }
            if (state.prompt.value == null) {
              return const Center(
                  child: Text("未找到 Prompt",
                      style: TextStyle(color: Colors.white)));
            }
            return SingleChildScrollView(
              padding:
                  const EdgeInsets.fromLTRB(16, kToolbarHeight + 80, 16, 16),
              child: Column(
                children: [
                  _buildBasicInfoCard(logic, state),
                  const SizedBox(height: 16),
                  _buildContentCard(logic, state),
                  // ... 其他卡片
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(DetailLogic logic, DetailState state) {
    return AppBar(
      backgroundColor: Colors.white.withOpacity(0.1),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Obx(() => Text(
            state.prompt.value?.title ?? '详情',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          )),
      actions: [
        Obx(() => IconButton(
              icon: Icon(state.isPreviewMode.value
                  ? Icons.edit_note
                  : Icons.visibility),
              onPressed: logic.togglePreviewMode,
              tooltip: state.isPreviewMode.value ? "编辑模式" : "预览模式",
            )),
        Obx(() => IconButton(
              icon: Icon(
                state.prompt.value?.metadata['isFavorite'] == true
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: state.prompt.value?.metadata['isFavorite'] == true
                    ? Colors.redAccent
                    : Colors.white,
              ),
              onPressed: logic.toggleFavorite,
            )),
      ],
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildBasicInfoCard(DetailLogic logic, DetailState state) {
    final prompt = state.prompt.value!;
    return _buildGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt.title,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          if (prompt.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(prompt.description,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.8), fontSize: 16)),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prompt.tags
                .map((tag) => Chip(
                      label: Text(tag),
                      backgroundColor: Colors.white.withOpacity(0.3),
                      labelStyle: const TextStyle(color: Colors.white),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard(DetailLogic logic, DetailState state) {
    final prompt = state.prompt.value!;
    return _buildGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Prompt 内容",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.white),
                onPressed: logic.copyContentToClipboard,
              ),
            ],
          ),
          const Divider(color: Colors.white30),
          const SizedBox(height: 8),
          Obx(() => SelectableText(
                prompt.content,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  height: 1.5,
                  fontFamily: state.isPreviewMode.value ? null : 'monospace',
                ),
              )),
        ],
      ),
    );
  }
}
