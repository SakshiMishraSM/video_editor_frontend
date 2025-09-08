import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/constants/color_constants.dart';

class ColorPicker extends StatefulWidget {
  final String initialColor;
  final ValueChanged<String> onColorChanged;

  const ColorPicker({
    Key? key,
    required this.initialColor,
    required this.onColorChanged,
  }) : super(key: key);

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  late Color _selectedColor;
  final List<Color> _presetColors = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.cyan,
    Colors.lime,
    Colors.indigo,
    Colors.brown,
    Colors.grey,
    Colors.teal,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = _hexToColor(widget.initialColor) ?? Colors.white;
  }

  Color? _hexToColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return null;
    }
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Color',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 16.h),
        
        // Current color preview
        Container(
          width: double.infinity,
          height: 60.h,
          decoration: BoxDecoration(
            color: _selectedColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstants.darkBorderColor),
          ),
        ),
        
        SizedBox(height: 16.h),
        
        // Preset colors grid
        Text(
          'Preset Colors',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstants.darkTextSecondaryColor,
          ),
        ),
        
        SizedBox(height: 8.h),
        
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            childAspectRatio: 1,
          ),
          itemCount: _presetColors.length,
          itemBuilder: (context, index) {
            final color = _presetColors[index];
            final isSelected = color.value == _selectedColor.value;
            
            return GestureDetector(
              onTap: () => _selectColor(color),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: isSelected 
                        ? ColorConstants.primaryColor 
                        : ColorConstants.darkBorderColor,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? Icon(Icons.check, color: _getContrastColor(color), size: 16.sp)
                    : null,
              ),
            );
          },
        ),
        
        SizedBox(height: 20.h),
        
        // HSV Color picker
        Text(
          'Custom Color',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstants.darkTextSecondaryColor,
          ),
        ),
        
        SizedBox(height: 8.h),
        
        _buildHSVPicker(),
        
        SizedBox(height: 20.h),
        
        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Get.back(),
                child: Text('Cancel'),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  widget.onColorChanged(_colorToHex(_selectedColor));
                  Get.back();
                },
                child: Text('Select'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHSVPicker() {
    final hsv = HSVColor.fromColor(_selectedColor);
    
    return Column(
      children: [
        // Hue slider
        _buildColorSlider(
          value: hsv.hue / 360,
          onChanged: (value) {
            _selectColor(hsv.withHue(value * 360).toColor());
          },
          gradient: LinearGradient(
            colors: [
              Colors.red,
              Colors.yellow,
              Colors.green,
              Colors.cyan,
              Colors.blue,
              Colors.pink,
              Colors.red,
            ],
          ),
        ),
        
        SizedBox(height: 12.h),
        
        // Saturation slider
        _buildColorSlider(
          value: hsv.saturation,
          onChanged: (value) {
            _selectColor(hsv.withSaturation(value).toColor());
          },
          gradient: LinearGradient(
            colors: [
              Colors.white,
              HSVColor.fromAHSV(1, hsv.hue, 1, hsv.value).toColor(),
            ],
          ),
        ),
        
        SizedBox(height: 12.h),
        
        // Value slider
        _buildColorSlider(
          value: hsv.value,
          onChanged: (value) {
            _selectColor(hsv.withValue(value).toColor());
          },
          gradient: LinearGradient(
            colors: [
              Colors.black,
              HSVColor.fromAHSV(1, hsv.hue, hsv.saturation, 1).toColor(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildColorSlider({
    required double value,
    required ValueChanged<double> onChanged,
    required LinearGradient gradient,
  }) {
    return Container(
      height: 30.h,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 0,
          thumbColor: Colors.white,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.r),
          overlayShape: RoundSliderOverlayShape(overlayRadius: 15.r),
        ),
        child: Slider(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.transparent,
          inactiveColor: Colors.transparent,
        ),
      ),
    );
  }

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
    });
  }

  Color _getContrastColor(Color color) {
    return color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}
