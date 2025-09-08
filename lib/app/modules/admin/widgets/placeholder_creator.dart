import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/constants/color_constants.dart';

class PlaceholderCreator extends StatefulWidget {
  @override
  State<PlaceholderCreator> createState() => _PlaceholderCreatorState();
}

class _PlaceholderCreatorState extends State<PlaceholderCreator> {
  String placeholderName = '';
  String placeholderType = 'image';
  String placeholderText = 'Click to replace';
  double width = 300;
  double height = 200;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Placeholder',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          
          SizedBox(height: 20.h),
          
          TextFormField(
            decoration: InputDecoration(
              labelText: 'Placeholder Name',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => placeholderName = value),
          ),
          
          SizedBox(height: 16.h),
          
          DropdownButtonFormField<String>(
            value: placeholderType,
            decoration: InputDecoration(
              labelText: 'Placeholder Type',
              border: OutlineInputBorder(),
            ),
            items: ['image', 'video', 'audio', 'text', 'sticker']
                .map((type) => DropdownMenuItem(
                  value: type,
                  child: Text(type.capitalize!),
                ))
                .toList(),
            onChanged: (value) => setState(() => placeholderType = value!),
          ),
          
          SizedBox(height: 16.h),
          
          TextFormField(
            initialValue: placeholderText,
            decoration: InputDecoration(
              labelText: 'Placeholder Text',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => placeholderText = value),
          ),
          
          SizedBox(height: 16.h),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: width.toString(),
                  decoration: InputDecoration(
                    labelText: 'Width',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => setState(() => width = double.tryParse(value) ?? width),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: TextFormField(
                  initialValue: height.toString(),
                  decoration: InputDecoration(
                    labelText: 'Height',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => setState(() => height = double.tryParse(value) ?? height),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 24.h),
          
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
                  onPressed: _createPlaceholder,
                  child: Text('Create Placeholder'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _createPlaceholder() {
    // Create placeholder logic
    final placeholder = {
      'name': placeholderName,
      'type': placeholderType,
      'text': placeholderText,
      'width': width,
      'height': height,
    };
    
    Get.back(result: placeholder);
    Get.snackbar('Success', 'Placeholder created successfully');
  }
}
