import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/layer_controller.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/layer_item.dart';
import '../widgets/property_panel.dart';

class LayersPanelView extends GetView<LayerController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildLayerTools(),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildLayersList()),
                Container(width: 1, color: ColorConstants.darkBorderColor),
                Expanded(flex: 3, child: _buildLayerProperties()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Layers'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        PopupMenuButton(
          icon: Icon(Icons.more_vert),
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Text('Select All'),
              onTap: controller.selectAllLayers,
            ),
            PopupMenuItem(
              child: Text('Deselect All'),
              onTap: controller.deselectAllLayers,
            ),
            PopupMenuItem(
              child: Text('Delete Selected'),
              onTap: controller.deleteSelectedLayers,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLayerTools() {
    return Container(
      height: 60.h,
      color: ColorConstants.darkSurfaceColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _buildLayerToolButton(
            icon: Icons.videocam,
            label: 'Video',
            onTap: () => controller.addVideoLayer(),
          ),
          SizedBox(width: 12.w),
          _buildLayerToolButton(
            icon: Icons.image,
            label: 'Image',
            onTap: () => controller.addImageLayer(),
          ),
          SizedBox(width: 12.w),
          _buildLayerToolButton(
            icon: Icons.text_fields,
            label: 'Text',
            onTap: () => controller.addTextLayer(),
          ),
          SizedBox(width: 12.w),
          _buildLayerToolButton(
            icon: Icons.audiotrack,
            label: 'Audio',
            onTap: () => controller.addAudioLayer(),
          ),
          SizedBox(width: 12.w),
          _buildLayerToolButton(
            icon: Icons.emoji_emotions,
            label: 'Sticker',
            onTap: () => controller.addStickerLayer(),
          ),
          
          Spacer(),
          
          // Layer blend mode
          Obx(() => DropdownButton<String>(
            value: controller.blendMode.value,
            dropdownColor: ColorConstants.darkSurfaceColor,
            style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
            items: ['Normal', 'Multiply', 'Screen', 'Overlay', 'Darken', 'Lighten'].map((mode) {
              return DropdownMenuItem(value: mode, child: Text(mode));
            }).toList(),
            onChanged: (mode) => controller.setBlendMode(mode!),
          )),
        ],
      ),
    );
  }

  Widget _buildLayerToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: ColorConstants.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: ColorConstants.primaryColor.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ColorConstants.primaryColor, size: 20.sp),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: ColorConstants.primaryColor,
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayersList() {
    return Container(
      color: ColorConstants.darkSurfaceColor,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Text(
                  'Layers',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                ),
                Spacer(),
                Obx(() => Text(
                  '${controller.layers.length}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                )),
              ],
            ),
          ),
          
          Expanded(
            child: Obx(() {
              if (controller.layers.isEmpty) {
                return _buildEmptyLayersState();
              }
              
              return ReorderableListView.builder(
                onReorder: controller.reorderLayers,
                itemCount: controller.layers.length,
                itemBuilder: (context, index) {
                  final layer = controller.layers[index];
                  final isSelected = controller.selectedLayers.contains(layer.id);
                  
                  return LayerItem(
                    key: ValueKey(layer.id),
                    layer: layer,
                    isSelected: isSelected,
                    onTap: () => controller.selectLayer(layer.id),
                    onDelete: () => controller.deleteLayer(layer.id),
                    onVisibilityToggle: (visible) => controller.toggleLayerVisibility(layer.id, visible),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLayersState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.layers,
            size: 48.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No layers yet',
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add media to create layers',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerProperties() {
    return Container(
      color: ColorConstants.darkBackgroundColor,
      child: Obx(() {
        final selectedLayer = controller.selectedLayer.value;
        if (selectedLayer == null) {
          return _buildNoSelectionState();
        }
        
        return PropertyPanel(layer: selectedLayer);
      }),
    );
  }

  Widget _buildNoSelectionState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app,
            size: 48.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'Select a layer',
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Choose a layer to edit its properties',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
        ],
      ),
    );
  }
}
