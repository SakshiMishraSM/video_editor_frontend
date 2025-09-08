import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/widgets/editor/draggable_layer.dart';
import 'package:nyota_video_editor_frontend/app/widgets/editor/transform_handles.dart';
import 'package:video_player/video_player.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../controllers/video_editor/layer_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../utils/constants/app_constants.dart';
import '../../../data/models/layer_model.dart';

class VideoPreviewCanvas extends GetView<VideoEditorController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorConstants.darkBackgroundColor,
      child: Center(
        child: AspectRatio(
          aspectRatio: AppConstants.canvasAspectRatio,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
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
              child: Stack(
                children: [
                  // Canvas background
                  _buildCanvasBackground(),
                  
                  // Video layers
                  _buildVideoLayers(),
                  
                  // Interactive layers
                  _buildInteractiveLayers(),
                  
                  // Selection and transform handles
                  _buildSelectionOverlay(),
                  
                  // Canvas controls overlay
                  _buildCanvasControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCanvasBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Obx(() {
        final project = controller.currentProject.value;
        final backgroundColor = project?.settings.backgroundColor ?? '#000000';
        
        return Container(
          color: _hexToColor(backgroundColor),
          child: CustomPaint(
            painter: CanvasGridPainter(),
            child: Container(),
          ),
        );
      }),
    );
  }

  Widget _buildVideoLayers() {
    return Obx(() {
      final videoLayers = controller.layers
          .where((layer) => layer.type == LayerType.video && layer.visible)
          .toList();
      
      if (videoLayers.isEmpty) return SizedBox.shrink();
      
      return Stack(
        children: videoLayers.map((layer) => _buildVideoLayer(layer)).toList(),
      );
    });
  }

  Widget _buildVideoLayer(LayerModel layer) {
    if (layer.mediaUrl == null) return SizedBox.shrink();
    
    return Positioned.fill(
      child: Transform(
        transform: Matrix4.identity()
          ..translate(layer.transform.x, layer.transform.y)
          ..scale(layer.transform.scaleX, layer.transform.scaleY)
          ..rotateZ(layer.transform.rotation * 3.14159 / 180),
        alignment: Alignment.center,
        child: Opacity(
          opacity: layer.opacity,
          child: Container(
            width: layer.transform.width,
            height: layer.transform.height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: VideoPlayer(
                VideoPlayerController.network(layer.mediaUrl!),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveLayers() {
    return Obx(() {
      final interactiveLayers = controller.layers
          .where((layer) => 
              layer.type != LayerType.video && 
              layer.visible &&
              _isLayerInCurrentTime(layer))
          .toList();
      
      return Stack(
        children: interactiveLayers.map((layer) => _buildInteractiveLayer(layer)).toList(),
      );
    });
  }

  Widget _buildInteractiveLayer(LayerModel layer) {
    return Positioned(
      left: layer.transform.x,
      top: layer.transform.y,
      child: DraggableLayer(
        layer: layer,
        onPositionChanged: (newPosition) {
          final updatedTransform = layer.transform..x = newPosition.dx..y = newPosition.dy;
          final updatedLayer = layer.copyWith(transform: updatedTransform);
          controller.updateLayer(updatedLayer);
        },
        onTap: () => controller.selectLayer(layer),
        child: Transform(
          transform: Matrix4.identity()
            ..scale(layer.transform.scaleX, layer.transform.scaleY)
            ..rotateZ(layer.transform.rotation * 3.14159 / 180),
          alignment: Alignment.center,
          child: Opacity(
            opacity: layer.opacity,
            child: _buildLayerContent(layer),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerContent(LayerModel layer) {
    switch (layer.type) {
      case LayerType.image:
        return _buildImageLayer(layer);
      case LayerType.text:
        return _buildTextLayer(layer);
      case LayerType.sticker:
        return _buildStickerLayer(layer);
      case LayerType.placeholder:
        return _buildPlaceholderLayer(layer);
      default:
        return Container(
          width: layer.transform.width,
          height: layer.transform.height,
          color: Colors.grey.withOpacity(0.5),
          child: Center(
            child: Icon(
              Icons.layers,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        );
    }
  }

  Widget _buildImageLayer(LayerModel layer) {
    if (layer.mediaUrl == null && !layer.isPlaceholder) {
      return _buildPlaceholderLayer(layer);
    }

    return Container(
      width: layer.transform.width,
      height: layer.transform.height,
      child: layer.mediaUrl != null
          ? Image.network(
              layer.mediaUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(layer),
            )
          : _buildPlaceholderLayer(layer),
    );
  }

  Widget _buildTextLayer(LayerModel layer) {
    final properties = layer.properties;
    
    return Container(
      width: layer.transform.width,
      height: layer.transform.height,
      child: Stack(
        children: [
          // Background if specified
          if (properties.backgroundColor != null)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: _hexToColor(properties.backgroundColor!),
            ),
          
          // Text content
          Center(
            child: Text(
              layer.isPlaceholder 
                  ? (layer.placeholderText ?? 'Enter text here')
                  : (properties.text ?? 'Sample Text'),
              style: TextStyle(
                fontSize: properties.fontSize,
                fontFamily: properties.fontFamily,
                fontWeight: _getFontWeight(properties.fontWeight),
                fontStyle: _getFontStyle(properties.fontStyle),
                color: _hexToColor(properties.color),
                shadows: properties.shadow != null ? [
                  Shadow(
                    color: _hexToColor(properties.shadow!.color),
                    blurRadius: properties.shadow!.blur,
                    offset: Offset(properties.shadow!.offsetX, properties.shadow!.offsetY),
                  ),
                ] : null,
              ),
              textAlign: _getTextAlign(properties.textAlign),
            ),
          ),
          
          // Stroke effect
          if (properties.stroke != null && properties.stroke!.width > 0)
            Center(
              child: Stack(
                children: [
                  // Stroke
                  Text(
                    layer.isPlaceholder 
                        ? (layer.placeholderText ?? 'Enter text here')
                        : (properties.text ?? 'Sample Text'),
                    style: TextStyle(
                      fontSize: properties.fontSize,
                      fontFamily: properties.fontFamily,
                      fontWeight: _getFontWeight(properties.fontWeight),
                      fontStyle: _getFontStyle(properties.fontStyle),
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = properties.stroke!.width
                        ..color = _hexToColor(properties.stroke!.color),
                    ),
                    textAlign: _getTextAlign(properties.textAlign),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStickerLayer(LayerModel layer) {
    if (layer.mediaUrl == null) {
      return Container(
        width: layer.transform.width,
        height: layer.transform.height,
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey, style: BorderStyle.solid),
        ),
        child: Center(
          child: Icon(
            Icons.emoji_emotions,
            color: Colors.grey,
            size: 32.sp,
          ),
        ),
      );
    }

    return Container(
      width: layer.transform.width,
      height: layer.transform.height,
      child: Image.network(
        layer.mediaUrl!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(layer),
      ),
    );
  }

  Widget _buildPlaceholderLayer(LayerModel layer) {
    IconData icon;
    String text;
    
    switch (layer.placeholderType) {
      case PlaceholderType.image:
        icon = Icons.image;
        text = layer.placeholderText ?? 'Upload Image';
        break;
      case PlaceholderType.video:
        icon = Icons.videocam;
        text = layer.placeholderText ?? 'Upload Video';
        break;
      case PlaceholderType.logo:
        icon = Icons.business;
        text = layer.placeholderText ?? 'Upload Logo';
        break;
      case PlaceholderType.text:
        icon = Icons.text_fields;
        text = layer.placeholderText ?? 'Enter Text';
        break;
      default:
        icon = Icons.add_photo_alternate;
        text = layer.placeholderText ?? 'Upload Media';
    }

    return Container(
      width: layer.transform.width,
      height: layer.transform.height,
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: ColorConstants.primaryColor.withOpacity(0.5),
          width: 2,
          style: BorderStyle.values[1], // Dashed border
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: ColorConstants.primaryColor,
            size: 32.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            text,
            style: TextStyle(
              color: ColorConstants.primaryColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder(LayerModel layer) {
    return Container(
      width: layer.transform.width,
      height: layer.transform.height,
      decoration: BoxDecoration(
        color: ColorConstants.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstants.errorColor),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: ColorConstants.errorColor,
              size: 24.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              'Failed to load',
              style: TextStyle(
                color: ColorConstants.errorColor,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionOverlay() {
    return Obx(() {
      final selectedLayer = controller.selectedLayer.value;
      if (selectedLayer == null || !_isLayerInCurrentTime(selectedLayer)) {
        return SizedBox.shrink();
      }

      return Positioned(
        left: selectedLayer.transform.x - 4.w,
        top: selectedLayer.transform.y - 4.h,
        child: TransformHandles(
          layer: selectedLayer,
          onTransformChanged: (newTransform) {
            final updatedLayer = selectedLayer.copyWith(transform: newTransform);
            controller.updateLayer(updatedLayer);
          },
        ),
      );
    });
  }

  Widget _buildCanvasControls() {
    return Positioned(
      top: 12.h,
      right: 12.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Zoom controls
          Container(
            decoration: BoxDecoration(
              color: ColorConstants.darkSurfaceColor.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: _zoomOut,
                  icon: Icon(Icons.zoom_out, color: Colors.white, size: 18.sp),
                  padding: EdgeInsets.all(8.w),
                  constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                ),
                Text(
                  '100%', // This should be dynamic based on canvas zoom
                  style: TextStyle(color: Colors.white, fontSize: 10.sp),
                ),
                IconButton(
                  onPressed: _zoomIn,
                  icon: Icon(Icons.zoom_in, color: Colors.white, size: 18.sp),
                  padding: EdgeInsets.all(8.w),
                  constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 8.h),
          
          // Canvas tools
          Container(
            decoration: BoxDecoration(
              color: ColorConstants.darkSurfaceColor.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              children: [
                IconButton(
                  onPressed: controller.toggleFullscreen,
                  icon: Icon(
                    controller.isFullscreen.value ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white,
                    size: 18.sp,
                  ),
                  tooltip: 'Toggle Fullscreen',
                ),
                IconButton(
                  onPressed: _resetCanvasView,
                  icon: Icon(Icons.center_focus_strong, color: Colors.white, size: 18.sp),
                  tooltip: 'Reset View',
                ),
                IconButton(
                  onPressed: _showCanvasSettings,
                  icon: Icon(Icons.settings, color: Colors.white, size: 18.sp),
                  tooltip: 'Canvas Settings',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  bool _isLayerInCurrentTime(LayerModel layer) {
    final currentTime = controller.currentPosition.value / 1000; // Convert to seconds
    return currentTime >= layer.startTime && currentTime <= layer.endTime;
  }

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  FontWeight _getFontWeight(String fontWeight) {
    switch (fontWeight.toLowerCase()) {
      case 'bold':
        return FontWeight.bold;
      case 'light':
        return FontWeight.w300;
      case 'medium':
        return FontWeight.w500;
      case 'semibold':
        return FontWeight.w600;
      default:
        return FontWeight.normal;
    }
  }

  FontStyle _getFontStyle(String fontStyle) {
    switch (fontStyle.toLowerCase()) {
      case 'italic':
        return FontStyle.italic;
      default:
        return FontStyle.normal;
    }
  }

  TextAlign _getTextAlign(String textAlign) {
    switch (textAlign.toLowerCase()) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      case 'justify':
        return TextAlign.justify;
      default:
        return TextAlign.center;
    }
  }

  void _zoomIn() {
    // Canvas zoom implementation
  }

  void _zoomOut() {
    // Canvas zoom implementation
  }

  void _resetCanvasView() {
    // Reset canvas view implementation
  }

  void _showCanvasSettings() {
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
              'Canvas Settings',
              style: TextStyle(
                color: ColorConstants.darkTextPrimaryColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),
            
            // Resolution settings
            Text(
              'Resolution',
              style: TextStyle(
                color: ColorConstants.darkTextSecondaryColor,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 8.h),
            DropdownButton<String>(
              value: '1920x1080',
              dropdownColor: ColorConstants.darkSurfaceColor,
              style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
              items: ['1920x1080', '1280x720', '3840x2160'].map((resolution) {
                return DropdownMenuItem(
                  value: resolution,
                  child: Text(resolution),
                );
              }).toList(),
              onChanged: (resolution) {
                // Handle resolution change
              },
            ),
            
            SizedBox(height: 20.h),
            
            // Background color
            Text(
              'Background Color',
              style: TextStyle(
                color: ColorConstants.darkTextSecondaryColor,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: ColorConstants.borderColor),
                  ),
                ),
                SizedBox(width: 12.w),
                ElevatedButton(
                  onPressed: () {
                    // Show color picker
                  },
                  child: Text('Change Color'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CanvasGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;

    const gridSize = 20.0;
    
    // Draw vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Draw horizontal lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
