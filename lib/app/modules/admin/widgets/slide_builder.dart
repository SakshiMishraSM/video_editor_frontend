import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/modules/template/widgets/placeholder_widget.dart';
import '../../../data/models/slide_model.dart';
import '../../../data/models/layer_model.dart';
import '../../../utils/constants/color_constants.dart';
import 'layer_builder.dart';

class SlideBuilder extends StatefulWidget {
  final SlideModel slide;
  final Function(SlideModel) onSlideChanged;

  const SlideBuilder({
    Key? key,
    required this.slide,
    required this.onSlideChanged,
  }) : super(key: key);

  @override
  State<SlideBuilder> createState() => _SlideBuilderState();
}

class _SlideBuilderState extends State<SlideBuilder> {
  late SlideModel _slide;
  LayerModel? _selectedLayer;

  @override
  void initState() {
    super.initState();
    _slide = widget.slide;
  }

  @override
  void didUpdateWidget(covariant SlideBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slide != widget.slide) {
      setState(() {
        _slide = widget.slide;
        _selectedLayer = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Canvas Preview
        Expanded(
          flex: 2,
          child: _buildCanvasPreview(),
        ),
        
        // Properties Panel
        Container(
          width: 350.w,
          decoration: BoxDecoration(
            color: ColorConstants.darkSurfaceColor,
            border: Border(left: BorderSide(color: ColorConstants.darkBorderColor)),
          ),
          child: _buildPropertiesPanel(),
        ),
      ],
    );
  }

  Widget _buildCanvasPreview() {
    return Container(
      color: ColorConstants.darkBackgroundColor,
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: _getBackgroundColor(),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: ColorConstants.darkBorderColor),
            ),
            child: Stack(
              children: [
                // Background
                _buildBackground(),
                
                // Layers
                ..._slide.layers.map((layer) => _buildLayerPreview(layer)).toList(),
                
                // Selection overlay
                if (_selectedLayer != null) _buildSelectionOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    switch (_slide.background.type) {
      case 'color':
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: _hexToColor(_slide.background.value),
        );
      case 'gradient':
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: _parseGradient(_slide.background.value),
          ),
        );
      case 'image':
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(_slide.background.value),
              fit: BoxFit.cover,
            ),
          ),
        );
      default:
        return Container(color: Colors.black);
    }
  }

  Widget _buildLayerPreview(LayerModel layer) {
    final isSelected = _selectedLayer?.id == layer.id;
    
    return Positioned(
      left: layer.transform.x,
      top: layer.transform.y,
      width: layer.transform.width,
      height: layer.transform.height,
      child: GestureDetector(
        onTap: () => _selectLayer(layer),
        child: Container(
          decoration: BoxDecoration(
            border: isSelected 
                ? Border.all(color: ColorConstants.primaryColor, width: 2)
                : null,
          ),
          child: _buildLayerContent(layer),
        ),
      ),
    );
  }

  Widget _buildLayerContent(LayerModel layer) {
    if (layer.isPlaceholder) {
      return PlaceholderWidget(
        placeholderType: layer.placeholderType ?? 'image',
        placeholderText: layer.placeholderText ?? 'Click to replace',
      );
    }

    switch (layer.type) {
      case LayerType.image:
        return layer.mediaUrl.isNotEmpty
            ? Image.network(layer.mediaUrl, fit: BoxFit.cover)
            : Container(color: Colors.grey);
      
      case LayerType.text:
        return Center(
          child: Text(
            layer.properties.text ?? 'Sample Text',
            style: TextStyle(
              fontSize: layer.properties.fontSize ?? 16,
              color: _hexToColor(layer.properties.color ?? '#FFFFFF'),
              fontWeight: _getFontWeight(layer.properties.fontWeight ?? 'normal'),
            ),
          ),
        );
      
      case LayerType.video:
        return Container(
          color: Colors.black,
          child: Center(
            child: Icon(Icons.play_circle, color: Colors.white, size: 32.sp),
          ),
        );
      
      default:
        return Container(
          color: ColorConstants.getLayerColor(layer.type.name),
          child: Center(
            child: Text(
              layer.name,
              style: TextStyle(color: Colors.white, fontSize: 12.sp),
            ),
          ),
        );
    }
  }

  Widget _buildSelectionOverlay() {
    if (_selectedLayer == null) return SizedBox.shrink();
    
    return Positioned(
      left: _selectedLayer!.transform.x - 10,
      top: _selectedLayer!.transform.y - 10,
      child: Container(
        width: _selectedLayer!.transform.width + 20,
        height: _selectedLayer!.transform.height + 20,
        decoration: BoxDecoration(
          border: Border.all(color: ColorConstants.primaryColor, width: 2),
        ),
        child: Stack(
          children: [
            // Resize handles
            _buildResizeHandle(Alignment.topLeft),
            _buildResizeHandle(Alignment.topRight),
            _buildResizeHandle(Alignment.bottomLeft),
            _buildResizeHandle(Alignment.bottomRight),
          ],
        ),
      ),
    );
  }

  Widget _buildResizeHandle(Alignment alignment) {
    return Positioned(
      left: alignment.x < 0 ? -6 : null,
      right: alignment.x > 0 ? -6 : null,
      top: alignment.y < 0 ? -6 : null,
      bottom: alignment.y > 0 ? -6 : null,
      child: Container(
        width: 12.w,
        height: 12.h,
        decoration: BoxDecoration(
          color: ColorConstants.primaryColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }

  Widget _buildPropertiesPanel() {
    return Column(
      children: [
        _buildPanelHeader(),
        Expanded(child: _buildPanelContent()),
      ],
    );
  }

  Widget _buildPanelHeader() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Row(
        children: [
          Text(
            'Properties',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          
          Spacer(),
          
          PopupMenuButton(
            icon: Icon(Icons.add, color: ColorConstants.primaryColor),
            tooltip: 'Add Layer',
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.text_fields),
                    SizedBox(width: 8.w),
                    Text('Text Layer'),
                  ],
                ),
                onTap: () => _addTextLayer(),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.image),
                    SizedBox(width: 8.w),
                    Text('Image Placeholder'),
                  ],
                ),
                onTap: () => _addImagePlaceholder(),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.video_library),
                    SizedBox(width: 8.w),
                    Text('Video Placeholder'),
                  ],
                ),
                onTap: () => _addVideoPlaceholder(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPanelContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSlideProperties(),
          SizedBox(height: 20.h),
          _buildLayersList(),
          if (_selectedLayer != null) ...[
            SizedBox(height: 20.h),
            _buildSelectedLayerProperties(),
          ],
        ],
      ),
    );
  }

  Widget _buildSlideProperties() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Slide Properties',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 12.h),
        
        TextFormField(
          initialValue: _slide.name,
          decoration: InputDecoration(
            labelText: 'Slide Name',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            _slide = _slide.copyWith(name: value);
            widget.onSlideChanged(_slide);
          },
        ),
        
        SizedBox(height: 12.h),
        
        TextFormField(
          initialValue: _slide.duration.toString(),
          decoration: InputDecoration(
            labelText: 'Duration (seconds)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            final duration = double.tryParse(value) ?? _slide.duration;
            _slide = _slide.copyWith(duration: duration);
            widget.onSlideChanged(_slide);
          },
        ),
      ],
    );
  }

  Widget _buildLayersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Layers',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 12.h),
        
        if (_slide.layers.isEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: ColorConstants.darkBackgroundColor,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: ColorConstants.darkBorderColor),
            ),
            child: Center(
              child: Text(
                'No layers in this slide',
                style: TextStyle(
                  color: ColorConstants.darkTextSecondaryColor,
                  fontSize: 12.sp,
                ),
              ),
            ),
          )
        else
          ...List.generate(_slide.layers.length, (index) {
            final layer = _slide.layers[index];
            final isSelected = _selectedLayer?.id == layer.id;
            
            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              decoration: BoxDecoration(
                color: isSelected 
                    ? ColorConstants.primaryColor.withOpacity(0.1)
                    : ColorConstants.darkBackgroundColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: isSelected 
                      ? ColorConstants.primaryColor 
                      : ColorConstants.darkBorderColor,
                ),
              ),
              child: ListTile(
                leading: Icon(
                  _getLayerIcon(layer.type),
                  color: ColorConstants.getLayerColor(layer.type.name),
                ),
                title: Text(
                  layer.name,
                  style: TextStyle(
                    color: ColorConstants.darkTextPrimaryColor,
                    fontSize: 12.sp,
                  ),
                ),
                subtitle: layer.isPlaceholder
                    ? Text(
                        'Placeholder: ${layer.placeholderType}',
                        style: TextStyle(
                          color: ColorConstants.primaryColor,
                          fontSize: 10.sp,
                        ),
                      )
                    : null,
                trailing: IconButton(
                  onPressed: () => _deleteLayer(layer),
                  icon: Icon(Icons.delete, color: Colors.red, size: 16.sp),
                ),
                onTap: () => _selectLayer(layer),
                dense: true,
              ),
            );
          }),
      ],
    );
  }

  Widget _buildSelectedLayerProperties() {
    if (_selectedLayer == null) return SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Layer Properties',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 12.h),
        
        // Transform properties
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _selectedLayer!.transform.x.toString(),
                decoration: InputDecoration(
                  labelText: 'X',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _updateLayerTransform(
                  x: double.tryParse(value),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                initialValue: _selectedLayer!.transform.y.toString(),
                decoration: InputDecoration(
                  labelText: 'Y',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _updateLayerTransform(
                  y: double.tryParse(value),
                ),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 8.h),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _selectedLayer!.transform.width.toString(),
                decoration: InputDecoration(
                  labelText: 'Width',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _updateLayerTransform(
                  width: double.tryParse(value),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                initialValue: _selectedLayer!.transform.height.toString(),
                decoration: InputDecoration(
                  labelText: 'Height',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _updateLayerTransform(
                  height: double.tryParse(value),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _selectLayer(LayerModel layer) {
    setState(() {
      _selectedLayer = layer;
    });
  }

  void _deleteLayer(LayerModel layer) {
    setState(() {
      _slide.layers.remove(layer);
      if (_selectedLayer?.id == layer.id) {
        _selectedLayer = null;
      }
    });
    widget.onSlideChanged(_slide);
  }

  void _addTextLayer() {
    final newLayer = LayerModel(
      type: LayerType.text,
      name: 'Text Layer ${_slide.layers.length + 1}',
      transform: LayerTransform(x: 100, y: 100, width: 200, height: 50),
      properties: LayerProperties(
        text: 'Sample Text',
        fontSize: 24,
        color: '#FFFFFF',
        fontWeight: 'normal',
      ),
    );
    
    setState(() {
      _slide.layers.add(newLayer);
      _selectedLayer = newLayer;
    });
    widget.onSlideChanged(_slide);
  }

  void _addImagePlaceholder() {
    final newLayer = LayerModel(
      type: LayerType.image,
      name: 'Image Placeholder ${_slide.layers.length + 1}',
      transform: LayerTransform(x: 100, y: 100, width: 300, height: 200),
      isPlaceholder: true,
      placeholderType: 'image',
      placeholderText: 'Upload your image here',
    );
    
    setState(() {
      _slide.layers.add(newLayer);
      _selectedLayer = newLayer;
    });
    widget.onSlideChanged(_slide);
  }

  void _addVideoPlaceholder() {
    final newLayer = LayerModel(
      type: LayerType.video,
      name: 'Video Placeholder ${_slide.layers.length + 1}',
      transform: LayerTransform(x: 100, y: 100, width: 400, height: 225),
      isPlaceholder: true,
      placeholderType: 'video',
      placeholderText: 'Upload your video here',
    );
    
    setState(() {
      _slide.layers.add(newLayer);
      _selectedLayer = newLayer;
    });
    widget.onSlideChanged(_slide);
  }

  void _updateLayerTransform({double? x, double? y, double? width, double? height}) {
    if (_selectedLayer == null) return;
    
    final transform = _selectedLayer!.transform.copyWith(
      x: x ?? _selectedLayer!.transform.x,
      y: y ?? _selectedLayer!.transform.y,
      width: width ?? _selectedLayer!.transform.width,
      height: height ?? _selectedLayer!.transform.height,
    );
    
    final updatedLayer = _selectedLayer!.copyWith(transform: transform);
    
    final layerIndex = _slide.layers.indexWhere((l) => l.id == _selectedLayer!.id);
    if (layerIndex >= 0) {
      setState(() {
        _slide.layers[layerIndex] = updatedLayer;
        _selectedLayer = updatedLayer;
      });
      widget.onSlideChanged(_slide);
    }
  }

  Color _getBackgroundColor() {
    if (_slide.background.type == 'color') {
      return _hexToColor(_slide.background.value);
    }
    return Colors.black;
  }

  Color _hexToColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.black;
    }
  }

  LinearGradient? _parseGradient(String gradientValue) {
    // Simple gradient parsing - can be enhanced
    return LinearGradient(
      colors: [Colors.blue, Colors.purple],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  FontWeight _getFontWeight(String weight) {
    switch (weight) {
      case 'bold':
        return FontWeight.bold;
      case 'light':
        return FontWeight.w300;
      default:
        return FontWeight.normal;
    }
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
