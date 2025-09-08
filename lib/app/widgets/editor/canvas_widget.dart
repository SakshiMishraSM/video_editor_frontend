import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

class CanvasWidget extends StatefulWidget {
  final Widget child;
  final Color? backgroundColor;
  final double? width;
  final double? height;
  final Function(Offset)? onTap;
  final Function(DragUpdateDetails)? onPanUpdate;
  final Function(DragStartDetails)? onPanStart;
  final Function(DragEndDetails)? onPanEnd;

  const CanvasWidget({
    Key? key,
    required this.child,
    this.backgroundColor,
    this.width,
    this.height,
    this.onTap,
    this.onPanUpdate,
    this.onPanStart,
    this.onPanEnd,
  }) : super(key: key);

  @override
  State<CanvasWidget> createState() => _CanvasWidgetState();
}

class _CanvasWidgetState extends State<CanvasWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.black,
        border: Border.all(color: ColorConstants.borderColor),
      ),
      child: GestureDetector(
        onTapUp: (details) {
          if (widget.onTap != null) {
            widget.onTap!(details.localPosition);
          }
        },
        onPanStart: widget.onPanStart,
        onPanUpdate: widget.onPanUpdate,
        onPanEnd: widget.onPanEnd,
        child: ClipRect(
          child: widget.child,
        ),
      ),
    );
  }
}
