import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/text_style_model.dart';
import '../../utils/constants/app_constants.dart';

class TextController extends GetxController {
  final TextEditingController textController = TextEditingController();
  
  // Text properties
  RxString fontFamily = 'Roboto'.obs;
  RxDouble fontSize = 24.0.obs;
  RxString fontWeight = 'normal'.obs;
  RxString textAlign = 'center'.obs;
  RxString textColor = '#FFFFFF'.obs;
  Rx<String?> backgroundColor = Rx<String?>(null);
  
  // Effects
  RxBool hasShadow = false.obs;
  RxBool hasStroke = false.obs;
  RxString selectedAnimation = 'None'.obs;
  
  // Shadow properties
  RxString shadowColor = '#000000'.obs;
  RxDouble shadowOffsetX = 2.0.obs;
  RxDouble shadowOffsetY = 2.0.obs;
  RxDouble shadowBlurRadius = 4.0.obs;
  
  // Stroke properties
  RxString strokeColor = '#000000'.obs;
  RxDouble strokeWidth = 2.0.obs;
  
  // Animation properties
  RxDouble animationDuration = 1.0.obs;
  RxDouble animationDelay = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _initDefaultText();
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }

  void _initDefaultText() {
    textController.text = 'Enter your text here';
  }

  // Setters for text properties
  void setFontFamily(String family) {
    fontFamily.value = family;
    _notifyTextChange();
  }

  void setFontSize(double size) {
    fontSize.value = size.clamp(8.0, 120.0);
    _notifyTextChange();
  }

  void setFontWeight(String weight) {
    fontWeight.value = weight;
    _notifyTextChange();
  }

  void setTextAlign(String align) {
    textAlign.value = align;
    _notifyTextChange();
  }

  void setTextColor(String color) {
    textColor.value = color;
    _notifyTextChange();
  }

  void setBackgroundColor(String? color) {
    backgroundColor.value = color;
    _notifyTextChange();
  }

  // Effects
  void toggleShadow(bool enabled) {
    hasShadow.value = enabled;
    _notifyTextChange();
  }

  void toggleStroke(bool enabled) {
    hasStroke.value = enabled;
    _notifyTextChange();
  }

  void setShadowColor(String color) {
    shadowColor.value = color;
    _notifyTextChange();
  }

  void setShadowOffset(double x, double y) {
    shadowOffsetX.value = x;
    shadowOffsetY.value = y;
    _notifyTextChange();
  }

  void setShadowBlurRadius(double radius) {
    shadowBlurRadius.value = radius.clamp(0.0, 20.0);
    _notifyTextChange();
  }

  void setStrokeColor(String color) {
    strokeColor.value = color;
    _notifyTextChange();
  }

  void setStrokeWidth(double width) {
    strokeWidth.value = width.clamp(0.0, 10.0);
    _notifyTextChange();
  }

  void setAnimation(String animation) {
    selectedAnimation.value = animation;
    _notifyTextChange();
  }

  void setAnimationDuration(double duration) {
    animationDuration.value = duration.clamp(0.1, 10.0);
    _notifyTextChange();
  }

  void setAnimationDelay(double delay) {
    animationDelay.value = delay.clamp(0.0, 5.0);
    _notifyTextChange();
  }

  // Create text style object
  TextStyleModel createTextStyle() {
    return TextStyleModel(
      fontFamily: fontFamily.value,
      fontSize: fontSize.value,
      fontWeight: fontWeight.value,
      fontStyle: 'normal',
      color: textColor.value,
      backgroundColor: backgroundColor.value,
      textAlign: _getTextAlign(),
      shadow: hasShadow.value
          ? TextShadowModel(
              color: shadowColor.value,
              offsetX: shadowOffsetX.value,
              offsetY: shadowOffsetY.value,
              blurRadius: shadowBlurRadius.value,
            )
          : null,
      stroke: hasStroke.value
          ? TextStrokeModel(
              color: strokeColor.value,
              width: strokeWidth.value,
            )
          : null,
      animations: selectedAnimation.value != 'None'
          ? [
              TextAnimationModel(
                type: selectedAnimation.value,
                duration: animationDuration.value,
                delay: animationDelay.value,
              )
            ]
          : [],
    );
  }

  TextAlign _getTextAlign() {
    switch (textAlign.value) {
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

  void _notifyTextChange() {
    // Notify video editor controller about text changes
    // This would trigger canvas updates
    update();
  }

  // Preset text styles
  void applyPreset(String preset) {
    switch (preset) {
      case 'title':
        setFontSize(48);
        setFontWeight('bold');
        setTextColor('#FFFFFF');
        setBackgroundColor(null);
        break;
      case 'subtitle':
        setFontSize(24);
        setFontWeight('normal');
        setTextColor('#CCCCCC');
        break;
      case 'caption':
        setFontSize(16);
        setFontWeight('light');
        setTextColor('#888888');
        break;
      case 'neon':
        setTextColor('#00FFFF');
        toggleShadow(true);
        setShadowColor('#00FFFF');
        setShadowBlurRadius(10);
        break;
      case 'outline':
        setTextColor('#FFFFFF');
        toggleStroke(true);
        setStrokeColor('#000000');
        setStrokeWidth(3);
        break;
    }
  }

  List<String> get availableFonts => AppConstants.availableFonts;
  List<String> get availableAnimations => [
    'None',
    'Fade In',
    'Slide In Left',
    'Slide In Right',
    'Slide In Up',
    'Slide In Down',
    'Bounce In',
    'Zoom In',
    'Typewriter',
    'Flash',
  ];
}
