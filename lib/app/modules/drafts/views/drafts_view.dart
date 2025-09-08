import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/draft_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/draft_card.dart';
import '../widgets/auto_save_indicator.dart';

class DraftsView extends GetView<DraftController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Drafts'),
        actions: [
          AutoSaveIndicator(),
          IconButton(
            onPressed: controller.cleanupOldDrafts,
            icon: Icon(Icons.cleaning_services),
            tooltip: 'Cleanup Old Drafts',
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8.w),
                    Text('Refresh'),
                  ],
                ),
                onTap: controller.loadDrafts,
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8.w),
                    Text('Auto-save Settings'),
                  ],
                ),
                onTap: () => _showAutoSaveSettings(),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterTabs(),
          Expanded(child: _buildDraftsList()),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      height: 50.h,
      color: ColorConstants.surfaceColor,
      child: Row(
        children: [
          Expanded(
            child: TabBar(
              controller: TabController(length: 3, vsync: Get.find()),
              labelColor: ColorConstants.primaryColor,
              unselectedLabelColor: ColorConstants.textSecondaryColor,
              indicatorColor: ColorConstants.primaryColor,
              tabs: [
                Tab(text: 'All Drafts'),
                Tab(text: 'Manual'),
                Tab(text: 'Auto-saves'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (controller.drafts.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        onRefresh: controller.loadDrafts,
        child: ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.drafts.length,
          itemBuilder: (context, index) {
            final draft = controller.drafts[index];
            return DraftCard(
              draft: draft,
              onTap: () => _restoreDraft(draft),
              onDelete: () => _deleteDraft(draft),
            );
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.drafts,
            size: 64.sp,
            color: ColorConstants.textSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No drafts yet',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your saved projects will appear here',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.textHintColor,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () => Get.toNamed('/video-editor'),
            child: Text('Create New Project'),
          ),
        ],
      ),
    );
  }

  void _restoreDraft(draft) {
    Get.dialog(
      AlertDialog(
        title: Text('Restore Draft'),
        content: Text('Are you sure you want to restore "${draft.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              final project = await controller.restoreFromDraft(draft);
              if (project != null) {
                Get.toNamed('/video-editor', arguments: project);
              }
            },
            child: Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _deleteDraft(draft) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Draft'),
        content: Text('Are you sure you want to delete "${draft.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteDraft(draft.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAutoSaveSettings() {
    Get.dialog(
      AlertDialog(
        title: Text('Auto-save Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => SwitchListTile(
              title: Text('Enable Auto-save'),
              subtitle: Text('Automatically save your work every 30 seconds'),
              value: controller.autoSaveEnabled.value,
              onChanged: controller.toggleAutoSave,
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
