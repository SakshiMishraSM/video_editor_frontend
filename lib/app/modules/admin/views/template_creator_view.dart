import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/data/models/slide_model.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/admin/template_creator_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../data/models/layer_model.dart';
import '../widgets/slide_builder.dart';
import '../widgets/layer_builder.dart';
import '../widgets/placeholder_creator.dart';
import '../widgets/template_builder.dart';
import '../widgets/json_preview.dart';

class TemplateCreatorView extends GetView<TemplateCreatorController> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        return Scaffold(
          backgroundColor: ColorConstants.darkBackgroundColor,
          appBar: _buildAppBar(),
          body: _buildResponsiveLayout(context, sizingInformation),
          floatingActionButton: _buildFloatingActions(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: ColorConstants.darkSurfaceColor,
      elevation: 0,
      title: Text(
        'Template Creator',
        style: TextStyle(
          color: ColorConstants.darkTextPrimaryColor,
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        // Preview toggle
        Obx(() => IconButton(
          onPressed: controller.togglePreviewMode,
          icon: Icon(
            controller.isPreviewMode.value ? Icons.edit : Icons.preview,
            color: controller.isPreviewMode.value 
                ? ColorConstants.primaryColor 
                : ColorConstants.darkTextPrimaryColor,
          ),
          tooltip: controller.isPreviewMode.value ? 'Exit Preview' : 'Preview Template',
        )),
        
        // Export JSON
        IconButton(
          onPressed: controller.exportTemplateJSON,
          icon: Icon(Icons.code, color: ColorConstants.darkTextPrimaryColor),
          tooltip: 'Export JSON',
        ),
        
        // Save template
        Obx(() => Padding(
          padding: EdgeInsets.only(right: 16.w),
          child: ElevatedButton(
            onPressed: controller.saveTemplate,
            child: controller.isSaving.value
                ? SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text('Save Template'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.primaryColor,
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildResponsiveLayout(BuildContext context, SizingInformation sizingInformation) {
    if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
      return _buildDesktopLayout();
    } else if (sizingInformation.deviceScreenType == DeviceScreenType.tablet) {
      return _buildTabletLayout();
    } else {
      return _buildMobileLayout();
    }
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left Panel - Template Settings and Slides
        Container(
          width: 300.w,
          color: ColorConstants.darkSurfaceColor,
          child: Column(
            children: [
              // Template settings
              Container(
                height: 200.h,
                child: TemplateBuilder(),
              ),
              
              // Slides list
              Expanded(
                child: _buildSlidesList(),
              ),
            ],
          ),
        ),
        
        // Center - Slide Editor
        Expanded(
          flex: 2,
          child: Column(
            children: [
              // Slide editor header
              _buildSlideEditorHeader(),
              
              // Slide canvas
              Expanded(
                child: _buildSlideCanvas(),
              ),
            ],
          ),
        ),
        
        // Right Panel - Layer Tools and Properties
        Container(
          width: 320.w,
          color: ColorConstants.darkSurfaceColor,
          child: Column(
            children: [
              // Layer tools
              Container(
                height: 60.h,
                child: _buildLayerTools(),
              ),
              
              // Layers list
              Container(
                height: 250.h,
                child: _buildLayersList(),
              ),
              
              // Layer properties
              Expanded(
                child: _buildLayerProperties(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        // Top section - Template settings and tools
        Container(
          height: 120.h,
          color: ColorConstants.darkSurfaceColor,
          child: Row(
            children: [
              Expanded(child: TemplateBuilder()),
              Container(width: 200.w, child: _buildLayerTools()),
            ],
          ),
        ),
        
        // Main section
        Expanded(
          child: Row(
            children: [
              // Left - Slides and layers
              Container(
                width: 250.w,
                color: ColorConstants.darkSurfaceColor,
                child: Column(
                  children: [
                    Expanded(flex: 2, child: _buildSlidesList()),
                    Expanded(flex: 3, child: _buildLayersList()),
                  ],
                ),
              ),
              
              // Right - Slide canvas
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildSlideEditorHeader(),
                    Expanded(child: _buildSlideCanvas()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Obx(() {
      if (controller.isPreviewMode.value) {
        return _buildMobilePreview();
      }
      
      return Column(
        children: [
          // Template info
          Container(
            height: 80.h,
            padding: EdgeInsets.all(16.w),
            color: ColorConstants.darkSurfaceColor,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.templateNameController.text.isNotEmpty
                            ? controller.templateNameController.text
                            : 'New Template',
                        style: TextStyle(
                          color: ColorConstants.darkTextPrimaryColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${controller.slides.length} slides',
                        style: TextStyle(
                          color: ColorConstants.darkTextSecondaryColor,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showMobileTemplateSettings,
                  icon: Icon(Icons.settings, color: ColorConstants.darkTextPrimaryColor),
                ),
              ],
            ),
          ),
          
          // Slide navigation
          Container(
            height: 60.h,
            child: _buildMobileSlideNavigation(),
          ),
          
          // Slide canvas
          Expanded(
            flex: 2,
            child: _buildSlideCanvas(),
          ),
          
          // Bottom tools
          Container(
            height: 80.h,
            child: _buildMobileBottomTools(),
          ),
        ],
      );
    });
  }

  Widget _buildSlidesList() {
    return Container(
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Slides',
                style: TextStyle(
                  color: ColorConstants.darkTextPrimaryColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: controller.addSlide,
                icon: Icon(Icons.add, color: ColorConstants.primaryColor),
                tooltip: 'Add Slide',
              ),
            ],
          ),
          
          SizedBox(height: 8.h),
          
          Expanded(
            child: Obx(() => ReorderableListView(
              onReorder: controller.reorderSlides,
              children: controller.slides.asMap().entries.map((entry) {
                final index = entry.key;
                final slide = entry.value;
                final isSelected = controller.currentSlideIndex.value == index;
                
                return Container(
                  key: ValueKey(slide.id),
                  margin: EdgeInsets.only(bottom: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? ColorConstants.primaryColor.withOpacity(0.2)
                        : ColorConstants.timelineTrackColor,
                    borderRadius: BorderRadius.circular(8.r),
                    border: isSelected ? Border.all(
                      color: ColorConstants.primaryColor,
                      width: 2,
                    ) : null,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    leading: Container(
                      width: 40.w,
                      height: 30.h,
                      decoration: BoxDecoration(
                        color: ColorConstants.darkBackgroundColor,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: slide.thumbnail != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(4.r),
                              child: Image.network(
                                slide.thumbnail!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: ColorConstants.darkTextPrimaryColor,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ),
                    title: Text(
                      slide.name,
                      style: TextStyle(
                        color: ColorConstants.darkTextPrimaryColor,
                        fontSize: 12.sp,
                      ),
                    ),
                    subtitle: Text(
                      '${slide.duration}s • ${slide.layers.length} layers',
                      style: TextStyle(
                        color: ColorConstants.darkTextSecondaryColor,
                        fontSize: 10.sp,
                      ),
                    ),
                    trailing: PopupMenuButton(
                      icon: Icon(Icons.more_vert, color: ColorConstants.darkTextSecondaryColor),
                      color: ColorConstants.darkSurfaceColor,
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Text('Duplicate', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
                          onTap: () => controller.duplicateSlide(index),
                        ),
                        PopupMenuItem(
                          child: Text('Delete', style: TextStyle(color: ColorConstants.errorColor)),
                          onTap: () => controller.removeSlide(index),
                        ),
                      ],
                    ),
                    onTap: () => controller.currentSlideIndex.value = index,
                  ),
                );
              }).toList(),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideEditorHeader() {
    return Container(
      height: 50.h,
      color: ColorConstants.darkSurfaceColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        final currentSlide = controller.currentSlide.value;
        if (currentSlide == null) return SizedBox.shrink();
        
        return Row(
          children: [
            Text(
              currentSlide.name,
              style: TextStyle(
                color: ColorConstants.darkTextPrimaryColor,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            SizedBox(width: 16.w),
            
            Text(
              'Duration:',
              style: TextStyle(
                color: ColorConstants.darkTextSecondaryColor,
                fontSize: 12.sp,
              ),
            ),
            
            SizedBox(width: 8.w),
            
            Container(
              width: 60.w,
              height: 32.h,
              child: TextField(
                controller: controller.slideDurationController,
                style: TextStyle(color: ColorConstants.darkTextPrimaryColor, fontSize: 12.sp),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  suffixText: 's',
                  suffixStyle: TextStyle(
                    color: ColorConstants.darkTextSecondaryColor,
                    fontSize: 10.sp,
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final duration = double.tryParse(value) ?? 5.0;
                  controller.updateSlideDuration(controller.currentSlideIndex.value, duration);
                },
              ),
            ),
            
            Spacer(),
            
            // Slide background controls
            ElevatedButton.icon(
              onPressed: _showBackgroundSelector,
              icon: Icon(Icons.color_lens, size: 14.sp),
              label: Text('Background'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants.secondaryColor,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSlideCanvas() {
    return Container(
      color: ColorConstants.darkBackgroundColor,
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: ColorConstants.shadowColor,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Obx(() {
                final currentSlide = controller.currentSlide.value;
                if (currentSlide == null) {
                  return Container(
                    color: ColorConstants.timelineTrackColor,
                    child: Center(
                      child: Text(
                        'Select a slide to edit',
                        style: TextStyle(
                          color: ColorConstants.darkTextSecondaryColor,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  );
                }
                
                return Stack(
                  children: [
                    // Slide background
                    _buildSlideBackground(currentSlide),
                    
                    // Slide layers
                    ...currentSlide.layers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final layer = entry.value;
                      return _buildSlideLayer(layer, index);
                    }).toList(),
                    
                    // Selection overlay
                    if (controller.selectedLayer.value != null)
                      _buildLayerSelectionOverlay(controller.selectedLayer.value!),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlideBackground(slide) {
    switch (slide.background.type) {
      case BackgroundType.color:
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: _hexToColor(slide.background.value),
        );
      case BackgroundType.image:
        return Container(
          width: double.infinity,
          height: double.infinity,
          child: Image.network(
            slide.background.value,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey,
              child: Icon(Icons.error, color: Colors.white),
            ),
          ),
        );
      case BackgroundType.gradient:
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple], // Parse gradient from value
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        );
      default:
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black,
        );
    }
  }

  Widget _buildSlideLayer(LayerModel layer, int index) {
    return Positioned(
      left: layer.transform.x,
      top: layer.transform.y,
      child: GestureDetector(
        onTap: () => controller.selectLayer(layer),
        onPanUpdate: (details) {
          final newTransform = layer.transform
            ..x += details.delta.dx
            ..y += details.delta.dy;
          final updatedLayer = layer.copyWith(transform: newTransform);
          controller.updateSelectedLayer(updatedLayer);
        },
        child: Transform(
          transform: Matrix4.identity()
            ..scale(layer.transform.scaleX, layer.transform.scaleY)
            ..rotateZ(layer.transform.rotation * 3.14159 / 180),
          child: Opacity(
            opacity: layer.opacity,
            child: Container(
              width: layer.transform.width,
              height: layer.transform.height,
              child: _buildLayerContent(layer),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerContent(LayerModel layer) {
    if (layer.isPlaceholder) {
      return _buildPlaceholderContent(layer);
    }

    switch (layer.type) {
      case LayerType.text:
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: layer.properties.backgroundColor != null
              ? _hexToColor(layer.properties.backgroundColor!)
              : Colors.transparent,
          child: Center(
            child: Text(
              layer.properties.text ?? 'Sample Text',
              style: TextStyle(
                fontSize: layer.properties.fontSize,
                fontFamily: layer.properties.fontFamily,
                color: _hexToColor(layer.properties.color),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      case LayerType.image:
        return layer.mediaUrl != null
            ? Image.network(
                layer.mediaUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildPlaceholderContent(layer),
              )
            : _buildPlaceholderContent(layer);
      case LayerType.sticker:
        return layer.mediaUrl != null
            ? Image.network(
                layer.mediaUrl!,
                fit: BoxFit.contain,
              )
            : Icon(Icons.emoji_emotions, color: Colors.grey, size: 32.sp);
      default:
        return Container(
          color: Colors.grey.withOpacity(0.5),
          child: Center(
            child: Icon(Icons.layers, color: Colors.white, size: 24.sp),
          ),
        );
    }
  }

  Widget _buildPlaceholderContent(LayerModel layer) {
    IconData icon;
    String text;
    
    switch (layer.placeholderType) {
      case PlaceholderType.image:
        icon = Icons.image;
        text = 'Image';
        break;
      case PlaceholderType.video:
        icon = Icons.videocam;
        text = 'Video';
        break;
      case PlaceholderType.text:
        icon = Icons.text_fields;
        text = layer.placeholderText ?? 'Text';
        break;
      case PlaceholderType.logo:
        icon = Icons.business;
        text = 'Logo';
        break;
      default:
        icon = Icons.add_photo_alternate;
        text = 'Media';
    }

    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: ColorConstants.primaryColor,
          width: 2,
          style: BorderStyle.values[1], // Dashed
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: ColorConstants.primaryColor, size: 24.sp),
          SizedBox(height: 4.h),
          Text(
            text,
            style: TextStyle(
              color: ColorConstants.primaryColor,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLayerSelectionOverlay(LayerModel layer) {
    return Positioned(
      left: layer.transform.x - 4.w,
      top: layer.transform.y - 4.h,
      child: Container(
        width: layer.transform.width + 8.w,
        height: layer.transform.height + 8.h,
        decoration: BoxDecoration(
          border: Border.all(
            color: ColorConstants.primaryColor,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Stack(
          children: [
            // Resize handles
            ...['tl', 'tr', 'bl', 'br'].map((position) => _buildResizeHandle(position)),
          ],
        ),
      ),
    );
  }

  Widget _buildResizeHandle(String position) {
    double? top, bottom, left, right;
    
    switch (position) {
      case 'tl':
        top = -4.h; left = -4.w;
        break;
      case 'tr':
        top = -4.h; right = -4.w;
        break;
      case 'bl':
        bottom = -4.h; left = -4.w;
        break;
      case 'br':
        bottom = -4.h; right = -4.w;
        break;
    }
    
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 8.w,
        height: 8.h,
        decoration: BoxDecoration(
          color: ColorConstants.primaryColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildLayerTools() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(
          bottom: BorderSide(color: ColorConstants.darkBorderColor),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLayerTool(Icons.text_fields, 'Text', () {
            controller.addLayerToCurrentSlide(LayerType.text, name: 'Text Layer');
          }),
          _buildLayerTool(Icons.image, 'Image', () {
            controller.createImagePlaceholder();
          }),
          _buildLayerTool(Icons.videocam, 'Video', () {
            controller.createVideoPlaceholder();
          }),
          _buildLayerTool(Icons.emoji_emotions, 'Sticker', () {
            controller.addLayerToCurrentSlide(LayerType.sticker, name: 'Sticker Layer');
          }),
          _buildLayerTool(Icons.business, 'Logo', () {
            controller.createLogoPlaceholder();
          }),
        ],
      ),
    );
  }

  Widget _buildLayerTool(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ColorConstants.darkTextPrimaryColor, size: 20.sp),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: ColorConstants.darkTextSecondaryColor,
                fontSize: 8.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayersList() {
    return Container(
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Layers',
            style: TextStyle(
              color: ColorConstants.darkTextPrimaryColor,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          SizedBox(height: 8.h),
          
          Expanded(
            child: Obx(() {
              final currentSlide = controller.currentSlide.value;
              if (currentSlide == null || currentSlide.layers.isEmpty) {
                return Center(
                  child: Text(
                    'No layers in this slide',
                    style: TextStyle(
                      color: ColorConstants.darkTextSecondaryColor,
                      fontSize: 12.sp,
                    ),
                  ),
                );
              }
              
              return ReorderableListView(
                onReorder: controller.reorderLayersInCurrentSlide,
                children: currentSlide.layers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final layer = entry.value;
                  final isSelected = controller.selectedLayer.value?.id == layer.id;
                  
                  return Container(
                    key: ValueKey(layer.id),
                    margin: EdgeInsets.only(bottom: 4.h),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? ColorConstants.primaryColor.withOpacity(0.2)
                          : ColorConstants.timelineTrackColor,
                      borderRadius: BorderRadius.circular(4.r),
                      border: isSelected ? Border.all(
                        color: ColorConstants.primaryColor,
                        width: 1,
                      ) : null,
                    ),
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      leading: Icon(
                        _getLayerIcon(layer.type),
                        color: ColorConstants.getLayerColor(layer.type.name),
                        size: 16.sp,
                      ),
                      title: Text(
                        layer.name,
                        style: TextStyle(
                          color: ColorConstants.darkTextPrimaryColor,
                          fontSize: 11.sp,
                        ),
                      ),
                      subtitle: layer.isPlaceholder ? Text(
                        'Placeholder: ${layer.placeholderText}',
                        style: TextStyle(
                          color: ColorConstants.primaryColor,
                          fontSize: 9.sp,
                          fontStyle: FontStyle.italic,
                        ),
                      ) : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              final updatedLayer = layer.copyWith(visible: !layer.visible);
                              controller.updateSelectedLayer(updatedLayer);
                            },
                            icon: Icon(
                              layer.visible ? Icons.visibility : Icons.visibility_off,
                              color: layer.visible 
                                  ? ColorConstants.darkTextSecondaryColor 
                                  : ColorConstants.errorColor,
                              size: 14.sp,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(),
                          ),
                          IconButton(
                            onPressed: () => controller.removeLayerFromCurrentSlide(layer.id),
                            icon: Icon(Icons.delete, color: ColorConstants.errorColor, size: 14.sp),
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(),
                          ),
                        ],
                      ),
                      onTap: () => controller.selectLayer(layer),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerProperties() {
    return Obx(() {
      final selectedLayer = controller.selectedLayer.value;
      if (selectedLayer == null) {
        return Center(
          child: Text(
            'Select a layer to edit properties',
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 12.sp,
            ),
          ),
        );
      }
      
      return LayerBuilder(
        layer: selectedLayer,
        onLayerUpdated: controller.updateSelectedLayer,
      );
    });
  }

  Widget _buildMobileSlideNavigation() {
    return Container(
      color: ColorConstants.darkSurfaceColor,
      child: Obx(() => ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        itemCount: controller.slides.length + 1,
        itemBuilder: (context, index) {
          if (index == controller.slides.length) {
            return _buildAddSlideButton();
          }
          
          final slide = controller.slides[index];
          final isSelected = controller.currentSlideIndex.value == index;
          
          return GestureDetector(
            onTap: () => controller.currentSlideIndex.value = index,
            child: Container(
              width: 80.w,
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected 
                    ? ColorConstants.primaryColor.withOpacity(0.2)
                    : ColorConstants.timelineTrackColor,
                borderRadius: BorderRadius.circular(8.r),
                border: isSelected ? Border.all(
                  color: ColorConstants.primaryColor,
                  width: 2,
                ) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60.w,
                    height: 34.h,
                    decoration: BoxDecoration(
                      color: ColorConstants.darkBackgroundColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: ColorConstants.darkTextPrimaryColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${slide.duration}s',
                    style: TextStyle(
                      color: ColorConstants.darkTextSecondaryColor,
                      fontSize: 8.sp,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      )),
    );
  }

  Widget _buildAddSlideButton() {
    return GestureDetector(
      onTap: controller.addSlide,
      child: Container(
        width: 60.w,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: ColorConstants.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: ColorConstants.primaryColor,
            width: 1,
            style: BorderStyle.values[1],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.add,
            color: ColorConstants.primaryColor,
            size: 24.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildMobileBottomTools() {
    return Container(
      color: ColorConstants.darkSurfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildMobileToolButton(Icons.text_fields, 'Text', () {
            controller.addLayerToCurrentSlide(LayerType.text);
          }),
          _buildMobileToolButton(Icons.image, 'Image', () {
            controller.createImagePlaceholder();
          }),
          _buildMobileToolButton(Icons.videocam, 'Video', () {
            controller.createVideoPlaceholder();
          }),
          _buildMobileToolButton(Icons.emoji_emotions, 'Sticker', () {
            controller.addLayerToCurrentSlide(LayerType.sticker);
          }),
          _buildMobileToolButton(Icons.layers, 'Layers', () {
            _showMobileLayersList();
          }),
          _buildMobileToolButton(Icons.tune, 'Properties', () {
            _showMobileLayerProperties();
          }),
        ],
      ),
    );
  }

  Widget _buildMobileToolButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ColorConstants.darkTextPrimaryColor, size: 24.sp),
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
      ),
    );
  }

  Widget _buildMobilePreview() {
    return Container(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            color: ColorConstants.darkBackgroundColor,
            child: Center(
              child: Text(
                'Template Preview Mode',
                style: TextStyle(
                  color: ColorConstants.darkTextPrimaryColor,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'json_export',
          onPressed: _showJSONPreview,
          backgroundColor: ColorConstants.secondaryColor,
          child: Icon(Icons.code),
          tooltip: 'View JSON',
        ),
        SizedBox(height: 16.h),
        FloatingActionButton(
          heroTag: 'save_template',
          onPressed: controller.saveTemplate,
          backgroundColor: ColorConstants.primaryColor,
          child: Obx(() => controller.isSaving.value
              ? SizedBox(
                  width: 20.w,
                  height: 20.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(Icons.save)),
          tooltip: 'Save Template',
        ),
      ],
    );
  }

  // Helper methods
  IconData _getLayerIcon(LayerType type) {
    switch (type) {
      case LayerType.text:
        return Icons.text_fields;
      case LayerType.image:
        return Icons.image;
      case LayerType.video:
        return Icons.videocam;
      case LayerType.sticker:
        return Icons.emoji_emotions;
      case LayerType.placeholder:
        return Icons.add_photo_alternate;
      default:
        return Icons.layers;
    }
  }

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  void _showBackgroundSelector() {
    Get.bottomSheet(
      Container(
        height: 300.h,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Slide Background',
              style: TextStyle(
                color: ColorConstants.darkTextPrimaryColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),
            // Background options implementation
          ],
        ),
      ),
    );
  }

  void _showJSONPreview() {
    final json = controller.generateTemplateJSON();
    Get.dialog(
      Dialog(
        backgroundColor: ColorConstants.darkSurfaceColor,
        child: Container(
          width: Get.width * 0.8,
          height: Get.height * 0.8,
          child: JsonPreview(jsonData: json),
        ),
      ),
    );
  }

  void _showMobileTemplateSettings() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: TemplateBuilder(),
      ),
      isScrollControlled: true,
    );
  }

  void _showMobileLayersList() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.6,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: _buildLayersList(),
      ),
      isScrollControlled: true,
    );
  }

  void _showMobileLayerProperties() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: _buildLayerProperties(),
      ),
      isScrollControlled: true,
    );
  }
}
