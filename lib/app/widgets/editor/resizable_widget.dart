import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

class ResizableWidget extends StatefulWidget {
  final Widget child;
  final Function(Size)? onResize;
  final Size? initialSize;
  final Size? minSize;
  final Size? maxSize;
  final bool showHandles;

  const ResizableWidget({
    Key? key,
    required this.child,
    this.onResize,
    this.initialSize,
    this.minSize,
    this.maxSize,
    this.showHandles = true,
  }) : super(key: key);

  @override
  State<ResizableWidget> createState() => _ResizableWidgetState();
}

class _ResizableWidgetState extends State<ResizableWidget> {
  late Size _size;

  @override
  void initState() {
    super.initState();
    _size = widget.initialSize ?? Size(200.w, 200.h);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          width: _size.width,
          height: _size.height,
          child: widget.child,
        ),
        
        if (widget.showHandles) ..._buildResizeHandles(),
      ],
    );
  }

  List<Widget> _buildResizeHandles() {
    return [
      // Bottom-right corner handle
      Positioned(
        right: -4.w,
        bottom: -4.h,
        child: GestureDetector(
          onPanUpdate: (details) => _handleResize(details.delta),
          child: Container(
            width: 16.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: ColorConstants.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              Icons.drag_handle,
              color: Colors.white,
              size: 8.sp,
            ),
          ),
        ),
      ),
      
      // Right edge handle
      Positioned(
        right: -4.w,
        top: _size.height / 2 - 8.h,
        child: GestureDetector(
          onPanUpdate: (details) => _handleResize(Offset(details.delta.dx, 0)),
          child: Container(
            width: 8.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: ColorConstants.primaryColor,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: Colors.white, width: 1),
            ),
          ),
        ),
      ),
      
      // Bottom edge handle
      Positioned(
        bottom: -4.h,
        left: _size.width / 2 - 8.w,
        child: GestureDetector(
          onPanUpdate: (details) => _handleResize(Offset(0, details.delta.dy)),
          child: Container(
            width: 16.w,
            height: 8.h,
            decoration: BoxDecoration(
              color: ColorConstants.primaryColor,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: Colors.white, width: 1),
            ),
          ),
        ),
      ),
    ];
  }

  void _handleResize(Offset delta) {
    setState(() {
      double newWidth = _size.width + delta.dx;
      double newHeight = _size.height + delta.dy;
      
      // Apply constraints
      if (widget.minSize != null) {
        newWidth = newWidth.clamp(widget.minSize!.width, double.infinity);
        newHeight = newHeight.clamp(widget.minSize!.height, double.infinity);
      }
      
      if (widget.maxSize != null) {
        newWidth = newWidth.clamp(0, widget.maxSize!.width);
        newHeight = newHeight.clamp(0, widget.maxSize!.height);
      }
      
      _size = Size(newWidth, newHeight);
    });
    
    widget.onResize?.call(_size);
  }
}
