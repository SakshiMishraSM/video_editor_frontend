import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/controllers/video_editor/filters_controller.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/video_preview_canvas.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/tool_panel.dart';

import '../widgets/export_options.dart';

class VideoEditorView extends GetView<VideoEditorController> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        return Scaffold(
          backgroundColor: ColorConstants.darkBackgroundColor,
          body: _buildResponsiveLayout(context, sizingInformation),
        );
      },
    );
  }

  Widget _buildResponsiveLayout(BuildContext context, SizingInformation sizingInformation) {
    if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
      return _buildDesktopLayout(context);
    } else if (sizingInformation.deviceScreenType == DeviceScreenType.tablet) {
      return _buildTabletLayout(context);
    } else {
      return _buildMobileLayout(context);
    }
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Column(
      children: [
        _buildTopToolbar(context),
        Expanded(
          child: Row(
            children: [
              // Left Panel - Tools
              Container(
                width: 80.w,
                color: ColorConstants.darkSurfaceColor,
                child: ToolPanel(),
              ),
              
              // Center - Main Content
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    // Video Preview
                    Expanded(
                      flex: 2,
                      child: Container(
                        color: ColorConstants.darkBackgroundColor,
                        child: VideoPreviewCanvas(),
                      ),
                    ),
                    
                    // Timeline
                    Obx(() => controller.showTimeline.value
                        ? Container(
                            height: 200.h,
                            child: TimelineWidget(),
                          )
                        : SizedBox.shrink()),
                  ],
                ),
              ),
              
              // Right Panel - Layers and Properties
              Obx(() => controller.showLayersPanel.value || controller.showPropertiesPanel.value
                  ? Container(
                      width: 320.w,
                      color: ColorConstants.darkSurfaceColor,
                      child: Column(
                        children: [
                          if (controller.showLayersPanel.value)
                            Expanded(
                              child: LayersPanel(),
                            ),
                          if (controller.showPropertiesPanel.value)
                            Expanded(
                              child: PropertiesPanel(),
                            ),
                        ],
                      ),
                    )
                  : SizedBox.shrink()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Column(
      children: [
        _buildTopToolbar(context),
        Expanded(
          child: Row(
            children: [
              // Collapsed tool panel
              Container(
                width: 60.w,
                color: ColorConstants.darkSurfaceColor,
                child: ToolPanel(isCollapsed: true),
              ),
              
              // Main content
              Expanded(
                child: Column(
                  children: [
                    // Video preview
                    Expanded(
                      flex: 3,
                      child: VideoPreviewCanvas(),
                    ),
                    
                    // Timeline
                    Obx(() => controller.showTimeline.value
                        ? Container(
                            height: 150.h,
                            child: TimelineWidget(),
                          )
                        : SizedBox.shrink()),
                  ],
                ),
              ),
              
              // Collapsible right panel
              Obx(() => controller.showPropertiesPanel.value
                  ? Container(
                      width: 280.w,
                      color: ColorConstants.darkSurfaceColor,
                      child: PropertiesPanel(),
                    )
                  : SizedBox.shrink()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Obx(() => controller.isFullscreen.value
        ? _buildFullscreenMobile(context)
        : _buildNormalMobile(context));
  }

  Widget _buildFullscreenMobile(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(child: VideoPreviewCanvas()),
          
          // Floating controls
          Positioned(
            top: 50.h,
            right: 20.w,
            child: FloatingActionButton(
              mini: true,
              onPressed: controller.toggleFullscreen,
              backgroundColor: Colors.black54,
              child: Icon(Icons.fullscreen_exit, color: Colors.white),
            ),
          ),
          
          // Bottom controls
          Positioned(
            bottom: 30.h,
            left: 20.w,
            right: 20.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: controller.skipBackward,
                  icon: Icon(Icons.skip_previous, color: Colors.white, size: 32.sp),
                ),
                Obx(() => IconButton(
                  onPressed: controller.togglePlayPause,
                  icon: Icon(
                    controller.isPlaying.value ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 40.sp,
                  ),
                )),
                IconButton(
                  onPressed: controller.skipForward,
                  icon: Icon(Icons.skip_next, color: Colors.white, size: 32.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalMobile(BuildContext context) {
    return Column(
      children: [
        _buildMobileTopBar(context),
        
        // Video preview
        Expanded(
          flex: 2,
          child: VideoPreviewCanvas(),
        ),
        
        // Mobile timeline (shorter)
        Container(
          height: 120.h,
          child: TimelineWidget(isMobile: true),
        ),
        
        // Bottom tool bar
        _buildMobileBottomBar(context),
      ],
    );
  }

  Widget _buildTopToolbar(BuildContext context) {
    return Container(
      height: 60.h,
      color: ColorConstants.darkSurfaceColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          // Project name
          Expanded(
            child: Obx(() => Text(
              controller.currentProject.value?.name ?? 'Untitled Project',
              style: TextStyle(
                color: ColorConstants.darkTextPrimaryColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            )),
          ),
          
          // Playback controls
          Row(
            children: [
              IconButton(
                onPressed: controller.skipBackward,
                icon: Icon(Icons.skip_previous, color: ColorConstants.darkTextPrimaryColor),
              ),
              
              Obx(() => IconButton(
                onPressed: controller.togglePlayPause,
                icon: Icon(
                  controller.isPlaying.value ? Icons.pause : Icons.play_arrow,
                  color: ColorConstants.primaryColor,
                  size: 28.sp,
                ),
              )),
              
              IconButton(
                onPressed: controller.skipForward,
                icon: Icon(Icons.skip_next, color: ColorConstants.darkTextPrimaryColor),
              ),
            ],
          ),
          
          SizedBox(width: 20.w),
          
          // Undo/Redo
          Row(
            children: [
              Obx(() => IconButton(
                onPressed: controller.canUndo() ? controller.undo : null,
                icon: Icon(
                  Icons.undo,
                  color: controller.canUndo() 
                      ? ColorConstants.darkTextPrimaryColor 
                      : ColorConstants.darkTextSecondaryColor,
                ),
              )),
              
              Obx(() => IconButton(
                onPressed: controller.canRedo() ? controller.redo : null,
                icon: Icon(
                  Icons.redo,
                  color: controller.canRedo() 
                      ? ColorConstants.darkTextPrimaryColor 
                      : ColorConstants.darkTextSecondaryColor,
                ),
              )),
            ],
          ),
          
          SizedBox(width: 20.w),
          
          // View toggles
          Row(
            children: [
              Obx(() => IconButton(
                onPressed: controller.toggleTimeline,
                icon: Icon(
                  Icons.timeline,
                  color: controller.showTimeline.value 
                      ? ColorConstants.primaryColor 
                      : ColorConstants.darkTextSecondaryColor,
                ),
                tooltip: 'Toggle Timeline',
              )),
              
              Obx(() => IconButton(
                onPressed: controller.toggleLayersPanel,
                icon: Icon(
                  Icons.layers,
                  color: controller.showLayersPanel.value 
                      ? ColorConstants.primaryColor 
                      : ColorConstants.darkTextSecondaryColor,
                ),
                tooltip: 'Toggle Layers Panel',
              )),
              
              Obx(() => IconButton(
                onPressed: controller.togglePropertiesPanel,
                icon: Icon(
                  Icons.tune,
                  color: controller.showPropertiesPanel.value 
                      ? ColorConstants.primaryColor 
                      : ColorConstants.darkTextSecondaryColor,
                ),
                tooltip: 'Toggle Properties Panel',
              )),
            ],
          ),
          
          SizedBox(width: 20.w),
          
          // Import and Export
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: controller.importMedia,
                icon: Icon(Icons.file_upload, size: 16.sp),
                label: Text('Import'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.secondaryColor,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                ),
              ),
              
              SizedBox(width: 12.w),
              
              ElevatedButton.icon(
                onPressed: () => _showExportDialog(context),
                icon: Icon(Icons.file_download, size: 16.sp),
                label: Text('Export'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.primaryColor,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                ),
              ),
            ],
          ),
          
          SizedBox(width: 12.w),
          
          // Save button
          Obx(() => ElevatedButton(
            onPressed: controller.saveProject,
            child: controller.isLoading.value
                ? SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text('Save'),
            style: ElevatedButton.styleFrom(
              backgroundColor: controller.hasUnsavedChanges.value 
                  ? ColorConstants.warningColor 
                  : ColorConstants.darkSurfaceColor,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMobileTopBar(BuildContext context) {
    return AppBar(
      backgroundColor: ColorConstants.darkSurfaceColor,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Get.back(),
        icon: Icon(Icons.arrow_back, color: ColorConstants.darkTextPrimaryColor),
      ),
      title: Obx(() => Text(
        controller.currentProject.value?.name ?? 'Untitled Project',
        style: TextStyle(
          color: ColorConstants.darkTextPrimaryColor,
          fontSize: 16.sp,
        ),
      )),
      actions: [
        IconButton(
          onPressed: controller.toggleFullscreen,
          icon: Icon(Icons.fullscreen, color: ColorConstants.darkTextPrimaryColor),
        ),
        IconButton(
          onPressed: () => _showMobileMenu(context),
          icon: Icon(Icons.more_vert, color: ColorConstants.darkTextPrimaryColor),
        ),
      ],
    );
  }

  Widget _buildMobileBottomBar(BuildContext context) {
    return Container(
      height: 80.h,
      color: ColorConstants.darkSurfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildMobileToolButton(Icons.content_cut, 'Split', () {
            controller.setCurrentTool('split');
          }),
          _buildMobileToolButton(Icons.crop, 'Crop', () {
            controller.setCurrentTool('crop');
          }),
          _buildMobileToolButton(Icons.rotate_right, 'Rotate', () {
            controller.setCurrentTool('rotate');
          }),
          _buildMobileToolButton(Icons.tune, 'Adjust', () {
            _showMobileAdjustments(context);
          }),
          _buildMobileToolButton(Icons.filter, 'Filter', () {
            _showMobileFilters(context);
          }),
          _buildMobileToolButton(Icons.layers, 'Layers', () {
            _showMobileLayers(context);
          }),
        ],
      ),
    );
  }

  Widget _buildMobileToolButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: ColorConstants.darkTextPrimaryColor,
            size: 24.sp,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: ColorConstants.darkSurfaceColor,
        child: Container(
          width: 400.w,
          height: 500.h,
          child: ExportOptions(),
        ),
      ),
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorConstants.darkSurfaceColor,
      builder: (context) => Container(
        height: 200.h,
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.save, color: ColorConstants.darkTextPrimaryColor),
              title: Text('Save Project', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
              onTap: () {
                Get.back();
                controller.saveProject();
              },
            ),
            ListTile(
              leading: Icon(Icons.file_upload, color: ColorConstants.darkTextPrimaryColor),
              title: Text('Import Media', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
              onTap: () {
                Get.back();
                controller.importMedia();
              },
            ),
            ListTile(
              leading: Icon(Icons.file_download, color: ColorConstants.darkTextPrimaryColor),
              title: Text('Export Video', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
              onTap: () {
                Get.back();
                _showExportDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMobileAdjustments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorConstants.darkSurfaceColor,
      isScrollControlled: true,
      builder: (context) => Container(
        height: Get.height * 0.7,
        child: PropertiesPanel(isMobile: true),
      ),
    );
  }

  void _showMobileFilters(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          children: [
            Container(
              height: 4.h,
              width: 40.w,
              margin: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: ColorConstants.darkTextSecondaryColor,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Expanded(
              child: Get.find<FiltersController>().view,
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showMobileLayers(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.6,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: LayersPanel(isMobile: true),
      ),
      isScrollControlled: true,
    );
  }
}
