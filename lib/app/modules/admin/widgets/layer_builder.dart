import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/models/layer_model.dart';
import '../../../utils/constants/color_constants.dart';

class LayerBuilder extends StatefulWidget {
  final LayerModel layer;
  final Function(LayerModel) onLayerChanged;
  final VoidCallback onDelete;

  const LayerBuilder({
    Key? key,
    required this.layer,
    required this.onLayerChanged,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<LayerBuilder> createState() => _LayerBuilderState();
}

class _LayerBuilderState extends State<LayerBuilder> {
  late LayerModel _layer;

  @override
  void initState() {
    super.initState();
    _layer = widget.layer;
  }

  @override
  void didUpdateWidget(covariant LayerBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layer != widget.layer) {
      setState(() {
        _layer = widget.layer;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLayerHeader(),
          SizedBox(height: 16.h),
          _buildLayerProperties(),
        ],
      ),
    );
  }

  Widget _buildLayerHeader() {
    return Row(
      children: [
        Icon(
          _getLayerIcon(_layer.type),
          color: ColorConstants.getLayerColor(_layer.type.name),
          size: 20.sp,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            _layer.name,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
        ),
        IconButton(
          onPressed: widget.onDelete,
          icon: Icon(Icons.delete, color: Colors.red, size: 20.sp),
          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
        ),
      ],
    );
  }

  Widget _buildLayerProperties() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Layer Name
        TextFormField(
          initialValue: _layer.name,
          decoration: InputDecoration(
            labelText: 'Layer Name',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          ),
          style: TextStyle(fontSize: 14.sp),
          onChanged: (value) {
            _layer = _layer.copyWith(name: value);
            widget.onLayerChanged(_layer);
          },
        ),
        
        SizedBox(height: 12.h),
        
        // Transform Properties
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _layer.transform.x.toString(),
                decoration: InputDecoration(
                  labelText: 'X Position',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final x = double.tryParse(value) ?? _layer.transform.x;
                  _updateTransform(x: x);
                },
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                initialValue: _layer.transform.y.toString(),
                decoration: InputDecoration(
                  labelText: 'Y Position',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final y = double.tryParse(value) ?? _layer.transform.y;
                  _updateTransform(y: y);
                },
              ),
            ),
          ],
        ),
        
        SizedBox(height: 8.h),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _layer.transform.width.toString(),
                decoration: InputDecoration(
                  labelText: 'Width',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final width = double.tryParse(value) ?? _layer.transform.width;
                  _updateTransform(width: width);
                },
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                initialValue: _layer.transform.height.toString(),
                decoration: InputDecoration(
                  labelText: 'Height',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final height = double.tryParse(value) ?? _layer.transform.height;
                  _updateTransform(height: height);
                },
              ),
            ),
          ],
        ),
        
        SizedBox(height: 12.h),
        
        // Layer-specific properties
        if (_layer.type == LayerType.text) _buildTextProperties(),
        if (_layer.isPlaceholder) _buildPlaceholderProperties(),
      ],
    );
  }

  Widget _buildTextProperties() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          initialValue: _layer.properties.text ?? 'Sample Text',
          decoration: InputDecoration(
            labelText: 'Text Content',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          ),
          style: TextStyle(fontSize: 14.sp),
          maxLines: 3,
          onChanged: (value) {
            _updateProperties(text: value);
          },
        ),
        
        SizedBox(height: 8.h),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: (_layer.properties.fontSize ?? 24).toString(),
                decoration: InputDecoration(
                  labelText: 'Font Size',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final fontSize = double.tryParse(value) ?? 24;
                  _updateProperties(fontSize: fontSize);
                },
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                initialValue: _layer.properties.color ?? '#FFFFFF',
                decoration: InputDecoration(
                  labelText: 'Text Color',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                style: TextStyle(fontSize: 12.sp),
                onChanged: (value) {
                  _updateProperties(color: value);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlaceholderProperties() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: ColorConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstants.primaryColor.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: ColorConstants.primaryColor,
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Placeholder Layer',
                    style: TextStyle(
                      color: ColorConstants.primaryColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                'Type: ${_layer.placeholderType?.capitalize ?? 'Unknown'}',
                style: TextStyle(
                  color: ColorConstants.primaryColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: 8.h),
        
        TextFormField(
          initialValue: _layer.placeholderText ?? '',
          decoration: InputDecoration(
            labelText: 'Placeholder Text',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          ),
          style: TextStyle(fontSize: 14.sp),
          onChanged: (value) {
            _layer = _layer.copyWith(placeholderText: value);
            widget.onLayerChanged(_layer);
          },
        ),
      ],
    );
  }

  void _updateTransform({double? x, double? y, double? width, double? height}) {
    final transform = _layer.transform.copyWith(
      x: x ?? _layer.transform.x,
      y: y ?? _layer.transform.y,
      width: width ?? _layer.transform.width,
      height: height ?? _layer.transform.height,
    );
    
    _layer = _layer.copyWith(transform: transform);
    widget.onLayerChanged(_layer);
  }

  void _updateProperties({
    String? text,
    double? fontSize,
    String? color,
    String? fontWeight,
  }) {
    final properties = _layer.properties.copyWith(
      text: text ?? _layer.properties.text,
      fontSize: fontSize ?? _layer.properties.fontSize,
      color: color ?? _layer.properties.color,
      fontWeight: fontWeight ?? _layer.properties.fontWeight,
    );
    
    _layer = _layer.copyWith(properties: properties);
    widget.onLayerChanged(_layer);
  }

  IconData _getLayerIcon(LayerType type) {
    switch (type) {
      case LayerType.text:
        return Icons.text_fields;
      case LayerType.image:
        return Icons.image;
      case LayerType.video:
        return Icons.videocam;
      case LayerType.audio:
        return Icons.audiotrack;
      case LayerType.sticker:
        return Icons.emoji_emotions;
      default:
        return Icons.layers;
    }
  }
}
