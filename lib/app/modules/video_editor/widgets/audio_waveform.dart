import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;
import '../../../utils/constants/color_constants.dart';

class AudioWaveform extends StatefulWidget {
  final String audioUrl;
  final double? progress;
  final Color? waveColor;
  final Color? progressColor;
  final double height;

  const AudioWaveform({
    Key? key,
    required this.audioUrl,
    this.progress,
    this.waveColor,
    this.progressColor,
    this.height = 100,
  }) : super(key: key);

  @override
  State<AudioWaveform> createState() => _AudioWaveformState();
}

class _AudioWaveformState extends State<AudioWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  List<double> waveformData = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _generateMockWaveform();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _generateMockWaveform() {
    // Generate mock waveform data for demonstration
    final random = math.Random();
    waveformData = List.generate(100, (index) {
      return random.nextDouble() * 0.8 + 0.1; // 0.1 to 0.9
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height.h,
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return CustomPaint(
              painter: WaveformPainter(
                waveformData: waveformData,
                progress: widget.progress ?? 0.0,
                waveColor: widget.waveColor ?? ColorConstants.primaryColor.withOpacity(0.3),
                progressColor: widget.progressColor ?? ColorConstants.primaryColor,
                animationValue: _animationController.value,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class WaveformPainter extends CustomPainter {
  final List<double> waveformData;
  final double progress;
  final Color waveColor;
  final Color progressColor;
  final double animationValue;

  WaveformPainter({
    required this.waveformData,
    required this.progress,
    required this.waveColor,
    required this.progressColor,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (waveformData.isEmpty) return;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.0;

    final progressPaint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.0;

    final barWidth = size.width / waveformData.length;
    final centerY = size.height / 2;
    final progressX = size.width * progress;

    for (int i = 0; i < waveformData.length; i++) {
      final x = i * barWidth;
      final barHeight = waveformData[i] * size.height * 0.8 * animationValue;
      
      // Choose color based on progress
      if (x <= progressX) {
        paint.color = progressColor;
      } else {
        paint.color = waveColor;
      }

      // Draw waveform bar
      final rect = Rect.fromLTWH(
        x,
        centerY - barHeight / 2,
        barWidth * 0.8, // Leave some space between bars
        barHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(1.0)),
        paint,
      );
    }

    // Draw progress line
    if (progress > 0) {
      final linePaint = Paint()
        ..color = progressColor
        ..strokeWidth = 2.0;

      canvas.drawLine(
        Offset(progressX, 0),
        Offset(progressX, size.height),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// Helper widget for audio visualization with controls
class AudioWaveformWithControls extends StatelessWidget {
  final String audioUrl;
  final double progress;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final Function(double)? onSeek;

  const AudioWaveformWithControls({
    Key? key,
    required this.audioUrl,
    required this.progress,
    required this.isPlaying,
    required this.onPlayPause,
    this.onSeek,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Waveform display
        GestureDetector(
          onTapUp: (details) {
            if (onSeek != null) {
              final RenderBox renderBox = context.findRenderObject() as RenderBox;
              final localPosition = renderBox.globalToLocal(details.globalPosition);
              final seekProgress = localPosition.dx / renderBox.size.width;
              onSeek!(seekProgress.clamp(0.0, 1.0));
            }
          },
          child: AudioWaveform(
            audioUrl: audioUrl,
            progress: progress,
            height: 80,
          ),
        ),
        
        SizedBox(height: 12.h),
        
        // Play controls
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: onPlayPause,
              icon: Icon(
                isPlaying ? Icons.pause_circle : Icons.play_circle,
                color: ColorConstants.primaryColor,
                size: 32.sp,
              ),
            ),
            
            SizedBox(width: 16.w),
            
            // Progress text
            Text(
              '${_formatDuration(progress * 100)} / ${_formatDuration(100)}', // Mock duration
              style: TextStyle(
                color: ColorConstants.darkTextSecondaryColor,
                fontSize: 12.sp,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.round());
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
