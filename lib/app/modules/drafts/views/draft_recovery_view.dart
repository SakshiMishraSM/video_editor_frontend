import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/draft_controller.dart';
import '../../../utils/constants/color_constants.dart';

class DraftRecoveryView extends GetView<DraftController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Draft Recovery'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: 20.h),
            _buildRecoveryOptions(),
            SizedBox(height: 30.h),
            _buildRecentDrafts(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Draft Recovery',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Recover your unsaved work or restore from previous sessions.',
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRecoveryOptions() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.warningColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.warningColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber,
                color: ColorConstants.warningColor,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Text(
                'Recovery Available',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.warningColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'We found some unsaved work from your previous session. Would you like to recover it?',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              ElevatedButton(
                onPressed: _recoverUnsavedWork,
                child: Text('Recover Work'),
              ),
              SizedBox(width: 12.w),
              OutlinedButton(
                onPressed: _discardUnsavedWork,
                child: Text('Discard'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentDrafts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Auto-saves',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 16.h),
        Obx(() {
          final autoSaves = controller.autoSaves;
          if (autoSaves.isEmpty) {
            return Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: ColorConstants.surfaceColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: ColorConstants.borderColor),
              ),
              child: Center(
                child: Text(
                  'No auto-saves available',
                  style: TextStyle(
                    color: ColorConstants.textSecondaryColor,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: autoSaves.length.clamp(0, 5),
            itemBuilder: (context, index) {
              final draft = autoSaves[index];
              return _buildDraftItem(draft);
            },
          );
        }),
      ],
    );
  }

  Widget _buildDraftItem(draft) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.borderColor),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome,
            color: ColorConstants.primaryColor,
            size: 24.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.textPrimaryColor,
                  ),
                ),
                Text(
                  'Auto-saved ${_formatDateTime(draft.updatedAt)}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstants.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _restoreDraft(draft),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
            child: Text('Restore', style: TextStyle(fontSize: 12.sp)),
          ),
        ],
      ),
    );
  }

  void _recoverUnsavedWork() {
    // Implement unsaved work recovery
    Get.snackbar('Success', 'Unsaved work recovered successfully');
    Get.back();
  }

  void _discardUnsavedWork() {
    Get.dialog(
      AlertDialog(
        title: Text('Discard Unsaved Work'),
        content: Text('Are you sure you want to discard your unsaved work? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.back();
              Get.snackbar('Discarded', 'Unsaved work has been discarded');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Discard', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _restoreDraft(draft) {
    controller.restoreFromDraft(draft).then((project) {
      if (project != null) {
        Get.offNamed('/video-editor', arguments: project);
      }
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}
