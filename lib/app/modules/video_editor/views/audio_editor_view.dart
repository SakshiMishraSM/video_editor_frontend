import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/audio_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/audio_waveform.dart';
import '../widgets/slider_controls.dart';

class AudioEditorView extends GetView<AudioController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildAudioPreview(),
          _buildAudioControls(),
          Expanded(child: _buildAudioSettings()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Audio Editor'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        IconButton(
          onPressed: controller.importAudio,
          icon: Icon(Icons.library_music),
          tooltip: 'Import Audio',
        ),
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Done', style: TextStyle(color: ColorConstants.primaryColor)),
        ),
      ],
    );
  }

  Widget _buildAudioPreview() {
    return Container(
      height: 120.h,
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Obx(() {
        final currentAudio = controller.currentAudio.value;
        if (currentAudio == null) {
          return _buildEmptyAudioState();
        }
        return AudioWaveform(audioUrl: currentAudio.url);
      }),
    );
  }

  Widget _buildEmptyAudioState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.audiotrack,
            size: 48.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 8.h),
          Text(
            'No audio selected',
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 8.h),
          ElevatedButton.icon(
            onPressed: controller.importAudio,
            icon: Icon(Icons.add),
            label: Text('Import Audio'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioControls() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: ColorConstants.darkSurfaceColor,
      child: Obx(() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: controller.isPlaying.value ? controller.pause : controller.play,
            icon: Icon(
              controller.isPlaying.value ? Icons.pause : Icons.play_arrow,
              color: ColorConstants.primaryColor,
              size: 32.sp,
            ),
          ),
          SizedBox(width: 16.w),
          IconButton(
            onPressed: controller.stop,
            icon: Icon(Icons.stop, color: Colors.white, size: 24.sp),
          ),
          SizedBox(width: 24.w),
          Expanded(
            child: Column(
              children: [
                Obx(() => LinearProgressIndicator(
                  value: controller.progress.value,
                  backgroundColor: ColorConstants.darkBorderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(ColorConstants.primaryColor),
                )),
                SizedBox(height: 4.h),
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(controller.currentPosition.value),
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                    Text(
                      _formatDuration(controller.totalDuration.value),
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                  ],
                )),
              ],
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildAudioSettings() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVolumeSection(),
          SizedBox(height: 24.h),
          _buildTrimSection(),
          SizedBox(height: 24.h),
          _buildFadeSection(),
          SizedBox(height: 24.h),
          _buildEffectsSection(),
        ],
      ),
    );
  }

  Widget _buildVolumeSection() {
    return _buildSettingsCard(
      title: 'Volume',
      child: Obx(() => SliderControls(
        label: 'Volume',
        value: controller.volume.value,
        min: 0.0,
        max: 2.0,
        divisions: 20,
        onChanged: controller.setVolume,
        displayValue: '${(controller.volume.value * 100).toInt()}%',
      )),
    );
  }

  Widget _buildTrimSection() {
    return _buildSettingsCard(
      title: 'Trim Audio',
      child: Obx(() {
        final audio = controller.currentAudio.value;
        if (audio == null) return SizedBox.shrink();
        
        return Column(
          children: [
            SliderControls(
              label: 'Start Time',
              value: controller.trimStart.value,
              min: 0.0,
              max: audio.duration,
              onChanged: controller.setTrimStart,
              displayValue: _formatDuration(controller.trimStart.value),
            ),
            SizedBox(height: 16.h),
            SliderControls(
              label: 'End Time',
              value: controller.trimEnd.value,
              min: controller.trimStart.value,
              max: audio.duration,
              onChanged: controller.setTrimEnd,
              displayValue: _formatDuration(controller.trimEnd.value),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: controller.resetTrim,
                    child: Text('Reset'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: controller.applyTrim,
                    child: Text('Apply Trim'),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFadeSection() {
    return _buildSettingsCard(
      title: 'Fade Effects',
      child: Column(
        children: [
          Obx(() => SliderControls(
            label: 'Fade In',
            value: controller.fadeInDuration.value,
            min: 0.0,
            max: 5.0,
            onChanged: controller.setFadeIn,
            displayValue: '${controller.fadeInDuration.value.toStringAsFixed(1)}s',
          )),
          SizedBox(height: 16.h),
          Obx(() => SliderControls(
            label: 'Fade Out',
            value: controller.fadeOutDuration.value,
            min: 0.0,
            max: 5.0,
            onChanged: controller.setFadeOut,
            displayValue: '${controller.fadeOutDuration.value.toStringAsFixed(1)}s',
          )),
        ],
      ),
    );
  }

  Widget _buildEffectsSection() {
    return _buildSettingsCard(
      title: 'Audio Effects',
      child: Column(
        children: [
          Obx(() => SliderControls(
            label: 'Speed',
            value: controller.speed.value,
            min: 0.5,
            max: 2.0,
            onChanged: controller.setSpeed,
            displayValue: '${controller.speed.value.toStringAsFixed(1)}x',
          )),
          SizedBox(height: 16.h),
          Obx(() => SliderControls(
            label: 'Pitch',
            value: controller.pitch.value,
            min: 0.5,
            max: 2.0,
            onChanged: controller.setPitch,
            displayValue: '${controller.pitch.value.toStringAsFixed(1)}x',
          )),
          SizedBox(height: 16.h),
          
          // Echo Effect
          Obx(() => SwitchListTile(
            title: Text('Echo', style: TextStyle(color: Colors.white)),
            value: controller.hasEcho.value,
            activeColor: ColorConstants.primaryColor,
            onChanged: controller.toggleEcho,
          )),
          
          // Reverb Effect
          Obx(() => SwitchListTile(
            title: Text('Reverb', style: TextStyle(color: Colors.white)),
            value: controller.hasReverb.value,
            activeColor: ColorConstants.primaryColor,
            onChanged: controller.toggleReverb,
          )),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({required String title, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }

  String _formatDuration(double seconds) {
    final duration = Duration(milliseconds: (seconds * 1000).round());
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
