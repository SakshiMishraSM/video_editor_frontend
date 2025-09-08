import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/timeline_controller.dart';
import '../../../utils/constants/color_constants.dart';

class TimelineWidget extends GetView<TimelineController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200.h,
      color: ColorConstants.timelineBackgroundColor,
      child: Column(
        children: [
          _buildTimelineRuler(),
          Expanded(
            child: _buildTimelineTracks(),
          ),
          _buildTimelineControls(),
        ],
      ),
    );
  }

  Widget _buildTimelineRuler() {
    return Container(
      height: 30.h,
      child: Obx(() => CustomPaint(
        painter: TimelineRulerPainter(
          duration: controller.totalDuration.value,
          zoom: controller.zoomLevel.value,
          scrollOffset: controller.scrollOffset.value,
        ),
        child: Container(),
      )),
    );
  }

  Widget _buildTimelineTracks() {
    return Obx(() => ListView.builder(
      itemCount: controller.tracks.length,
      itemBuilder: (context, index) {
        final track = controller.tracks[index];
        return _buildTrackItem(track, index);
      },
    ));
  }

  Widget _buildTrackItem(track, int index) {
    return Container(
      height: 60.h,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: ColorConstants.timelineTrackColor,
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Row(
        children: [
          _buildTrackHeader(track),
          Expanded(
            child: _buildTrackLayers(track),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackHeader(track) {
    return Container(
      width: 120.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            track.name,
            style: TextStyle(
              color: ColorConstants.darkTextPrimaryColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => controller.toggleTrackMute(track.id),
                icon: Icon(
                  track.isMuted ? Icons.volume_off : Icons.volume_up,
                  size: 16.sp,
                  color: track.isMuted ? Colors.red : Colors.white,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
              ),
              IconButton(
                onPressed: () => controller.toggleTrackLock(track.id),
                icon: Icon(
                  track.isLocked ? Icons.lock : Icons.lock_open,
                  size: 16.sp,
                  color: track.isLocked ? Colors.orange : Colors.white,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrackLayers(track) {
    return Stack(
      children: track.layers.map<Widget>((layer) {
        return _buildLayerClip(layer);
      }).toList()..add(_buildPlayhead()),
    );
  }

  Widget _buildLayerClip(layer) {
    return Obx(() {
      final startX = (layer.startTime * 100 * controller.zoomLevel.value) - controller.scrollOffset.value;
      final width = (layer.endTime - layer.startTime) * 100 * controller.zoomLevel.value;
      
      return Positioned(
        left: startX,
        top: 10.h,
        width: width.clamp(50.0, double.infinity),
        height: 40.h,
        child: GestureDetector(
          onTap: () => controller.selectLayer(layer.id),
          child: Container(
            decoration: BoxDecoration(
              color: ColorConstants.getLayerColor(layer.type.toString()),
              borderRadius: BorderRadius.circular(4.r),
              border: controller.isLayerSelected(layer.id)
                  ? Border.all(color: ColorConstants.primaryColor, width: 2)
                  : null,
            ),
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Center(
              child: Text(
                layer.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildPlayhead() {
    return Obx(() {
      final position = (controller.currentPosition.value * 100 * controller.zoomLevel.value) - controller.scrollOffset.value;
      
      return Positioned(
        left: position - 1.w,
        top: 0,
        child: Container(
          width: 2.w,
          height: 60.h,
          color: ColorConstants.primaryColor,
        ),
      );
    });
  }

  Widget _buildTimelineControls() {
    return Container(
      height: 40.h,
      color: ColorConstants.darkSurfaceColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          IconButton(
            onPressed: controller.zoomOut,
            icon: Icon(Icons.zoom_out, color: Colors.white),
          ),
          Obx(() => Text(
            '${(controller.zoomLevel.value * 100).toInt()}%',
            style: TextStyle(color: Colors.white, fontSize: 12.sp),
          )),
          IconButton(
            onPressed: controller.zoomIn,
            icon: Icon(Icons.zoom_in, color: Colors.white),
          ),
          Spacer(),
          Obx(() => Text(
            '${controller.currentPosition.value.toStringAsFixed(1)}s / ${controller.totalDuration.value.toStringAsFixed(1)}s',
            style: TextStyle(color: Colors.white, fontSize: 12.sp),
          )),
        ],
      ),
    );
  }
}

class TimelineRulerPainter extends CustomPainter {
  final double duration;
  final double zoom;
  final double scrollOffset;

  TimelineRulerPainter({
    required this.duration,
    required this.zoom,
    required this.scrollOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1;

    // Draw time markers every second
    for (int i = 0; i <= duration; i++) {
      final x = (i * 100 * zoom) - scrollOffset;
      if (x >= 0 && x <= size.width) {
        canvas.drawLine(
          Offset(x, size.height - 15),
          Offset(x, size.height),
          paint,
        );
        
        // Draw time labels
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${i}s',
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
