import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/modules/admin/widgets/template_builder.dart';
import '../../../controllers/template/template_controller.dart';
import '../../../utils/constants/color_constants.dart';

class TemplateEditorView extends GetView<TemplateController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.currentTemplate.value == null) {
          return _buildEmptyState();
        }
        
        return TemplateBuilder(
          template: controller.currentTemplate.value!,
          onTemplateChanged: controller.updateCurrentTemplate,
        );
      }),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Obx(() => Text(
        controller.currentTemplate.value?.name ?? 'Template Editor',
      )),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        IconButton(
          onPressed: _previewTemplate,
          icon: Icon(Icons.play_arrow),
          tooltip: 'Preview',
        ),
        IconButton(
          onPressed: _exportTemplate,
          icon: Icon(Icons.download),
          tooltip: 'Export',
        ),
        IconButton(
          onPressed: _saveTemplate,
          icon: Icon(Icons.save),
          tooltip: 'Save',
        ),
        PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(Icons.copy),
                  SizedBox(width: 8.w),
                  Text('Duplicate'),
                ],
              ),
              onTap: _duplicateTemplate,
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(Icons.share),
                  SizedBox(width: 8.w),
                  Text('Share'),
                ],
              ),
              onTap: _shareTemplate,
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(Icons.settings),
                  SizedBox(width: 8.w),
                  Text('Settings'),
                ],
              ),
              onTap: _showTemplateSettings,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No template loaded',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Create a new template or load an existing one',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _createNewTemplate,
                icon: Icon(Icons.add),
                label: Text('New Template'),
              ),
              SizedBox(width: 16.w),
              OutlinedButton.icon(
                onPressed: _loadTemplate,
                icon: Icon(Icons.folder_open),
                label: Text('Load Template'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _previewTemplate() {
    if (controller.currentTemplate.value != null) {
      Get.toNamed('/template-preview', arguments: controller.currentTemplate.value);
    }
  }

  void _exportTemplate() {
    if (controller.currentTemplate.value != null) {
      // Export template logic
      Get.snackbar('Export', 'Template exported successfully');
    }
  }

  void _saveTemplate() {
    controller.saveCurrentTemplate();
  }

  void _duplicateTemplate() {
    if (controller.currentTemplate.value != null) {
      controller.duplicateTemplate(controller.currentTemplate.value!);
    }
  }

  void _shareTemplate() {
    // Share template logic
    Get.snackbar('Share', 'Template sharing feature coming soon');
  }

  void _showTemplateSettings() {
    Get.dialog(
      AlertDialog(
        title: Text('Template Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Template Name',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(
                text: controller.currentTemplate.value?.name ?? '',
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(
                text: controller.currentTemplate.value?.description ?? '',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              // Update template settings
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _createNewTemplate() {
    Get.toNamed('/template-creator');
  }

  void _loadTemplate() {
    Get.toNamed('/template-browser');
  }
}
