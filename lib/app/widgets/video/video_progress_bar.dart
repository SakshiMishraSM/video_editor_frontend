import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

class VideoProgressBar extends StatefulWidget {
  final Duration duration;
  final Duration position;
  final ValueChanged<Duration> onSeek;
  final Color? activeColor;
  final Color? inactiveColor;
  final double? height;

  const VideoProgressBar({
    Key? key,
    required this.duration,
    required this.position,
    required this.onSeek,
    this.activeColor,
    this.inactiveColor,
    this.height,
  }) : super(key: key);

  @override
  State<VideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<VideoProgressBar> {
  bool _isDragging = false;
  Duration _dragPosition = Duration.zero;

  @override
  Widget build(BuildContext context) {
    final progress = _isDragging
        ? _dragPosition.inMilliseconds / widget.duration.inMilliseconds
        : widget.position.inMilliseconds / widget.duration.inMilliseconds;

    return Container(
      height: widget.height ?? 40.h,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
          overlayShape: RoundSliderOverlayShape(overlayRadius: 16.r),
          trackHeight: 4.h,
          activeTrackColor: widget.activeColor ?? ColorConstants.primaryColor,
          inactiveTrackColor: widget.inactiveColor ?? Colors.grey.withOpacity(0.3),
          thumbColor: widget.activeColor ?? ColorConstants.primaryColor,
          overlayColor: (widget.activeColor ?? ColorConstants.primaryColor).withOpacity(0.2),
        ),
        child: Slider(
          value: progress.clamp(0.0, 1.0),
          onChanged: (value) {
            setState(() {
              _isDragging = true;
              _dragPosition = Duration(
                milliseconds: (value * widget.duration.inMilliseconds).round(),
              );
            });
          },
          onChangeEnd: (value) {
            setState(() {
              _isDragging = false;
            });
            final newPosition = Duration(
              milliseconds: (value * widget.duration.inMilliseconds).round(),
            );
            widget.onSeek(newPosition);
          },
        ),
      ),
    );
  }
}
