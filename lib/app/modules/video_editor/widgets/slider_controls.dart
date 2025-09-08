import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/constants/color_constants.dart';

class SliderControls extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final String? displayValue;
  final Widget? prefixIcon;
  final bool showValue;

  const SliderControls({
    Key? key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
    this.displayValue,
    this.prefixIcon,
    this.showValue = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (prefixIcon != null) ...[
                  prefixIcon!,
                  SizedBox(width: 8.w),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                ),
              ],
            ),
            if (showValue)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  displayValue ?? _formatValue(value),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.primaryColor,
                  ),
                ),
              ),
          ],
        ),
        
        SizedBox(height: 8.h),
        
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: ColorConstants.primaryColor,
            inactiveTrackColor: ColorConstants.darkBorderColor,
            thumbColor: ColorConstants.primaryColor,
            overlayColor: ColorConstants.primaryColor.withOpacity(0.2),
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
            trackHeight: 4.h,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
        
        // Min/Max labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatValue(min),
              style: TextStyle(
                fontSize: 10.sp,
                color: ColorConstants.darkTextSecondaryColor,
              ),
            ),
            Text(
              _formatValue(max),
              style: TextStyle(
                fontSize: 10.sp,
                color: ColorConstants.darkTextSecondaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }
}
