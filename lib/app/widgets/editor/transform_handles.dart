import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

class TransformHandles extends StatelessWidget {
  final Size size;
  final Function(Offset)? onDragStart;
  final Function(Offset)? onDragUpdate;
  final Function()? onDragEnd;
  final Function(double)? onRotate;

  const TransformHandles({
    Key? key,
    required this.size,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.onRotate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Corner handles
        _buildHandle(Alignment.topLeft),
        _buildHandle(Alignment.topRight),
        _buildHandle(Alignment.bottomLeft),
        _buildHandle(Alignment.bottomRight),
        
        // Edge handles
        _buildHandle(Alignment.topCenter),
        _buildHandle(Alignment.bottomCenter),
        _buildHandle(Alignment.centerLeft),
        _buildHandle(Alignment.centerRight),
        
        // Rotation handle
        if (onRotate != null) _buildRotationHandle(),
      ],
    );
  }

  Widget _buildHandle(Alignment alignment) {
    return Positioned(
      left: _getHandleLeft(alignment),
      top: _getHandleTop(alignment),
      child: GestureDetector(
        onPanStart: (details) => onDragStart?.call(details.localPosition),
        onPanUpdate: (details) => onDragUpdate?.call(details.delta),
        onPanEnd: (_) => onDragEnd?.call(),
        child: Container(
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(
            color: ColorConstants.primaryColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRotationHandle() {
    return Positioned(
      left: size.width / 2 - 8.w,
      top: -24.h,
      child: GestureDetector(
        onPanUpdate: (details) {
          // Calculate rotation angle based on drag
          final center = Offset(size.width / 2, size.height / 2);
          final angle = (details.localPosition - center).direction;
          onRotate?.call(angle);
        },
        child: Container(
          width: 16.w,
          height: 16.h,
          decoration: BoxDecoration(
            color: ColorConstants.warningColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.rotate_right,
            color: Colors.white,
            size: 8.sp,
          ),
        ),
      ),
    );
  }

  double _getHandleLeft(Alignment alignment) {
    switch (alignment) {
      case Alignment.topLeft:
      case Alignment.centerLeft:
      case Alignment.bottomLeft:
        return -6.w;
      case Alignment.topCenter:
      case Alignment.bottomCenter:
        return size.width / 2 - 6.w;
      case Alignment.topRight:
      case Alignment.centerRight:
      case Alignment.bottomRight:
        return size.width - 6.w;
      default:
        return 0;
    }
  }

  double _getHandleTop(Alignment alignment) {
    switch (alignment) {
      case Alignment.topLeft:
      case Alignment.topCenter:
      case Alignment.topRight:
        return -6.h;
      case Alignment.centerLeft:
      case Alignment.centerRight:
        return size.height / 2 - 6.h;
      case Alignment.bottomLeft:
      case Alignment.bottomCenter:
      case Alignment.bottomRight:
        return size.height - 6.h;
      default:
        return 0;
    }
  }
}
