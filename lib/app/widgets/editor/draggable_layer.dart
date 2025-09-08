import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/data/models/layer_model.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

class DraggableLayer extends StatefulWidget {
  final LayerModel layer;
  final Widget child;
  final Function(LayerModel)? onLayerUpdated;
  final Function(LayerModel)? onLayerSelected;
  final bool isSelected;
  final bool showHandles;
  final Size canvasSize;

  const DraggableLayer({
    Key? key,
    required this.layer,
    required this.child,
    this.onLayerUpdated,
    this.onLayerSelected,
    this.isSelected = false,
    this.showHandles = true,
    required this.canvasSize,
  }) : super(key: key);

  @override
  State<DraggableLayer> createState() => _DraggableLayerState();
}

class _DraggableLayerState extends State<DraggableLayer> {
  Offset _position = Offset.zero;
  Size _size = Size.zero;
  bool _isDragging = false;
  bool _isResizing = false;

  @override
  void initState() {
    super.initState();
    _position = Offset(widget.layer.transform.x, widget.layer.transform.y);
    _size = Size(widget.layer.transform.width, widget.layer.transform.height);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onTap: () => widget.onLayerSelected?.call(widget.layer),
        onPanStart: (details) {
          setState(() {
            _isDragging = true;
          });
        },
        onPanUpdate: (details) {
          if (!_isResizing) {
            setState(() {
              _position += details.delta;
              
              // Constrain to canvas bounds
              _position = Offset(
                _position.dx.clamp(0, widget.canvasSize.width - _size.width),
                _position.dy.clamp(0, widget.canvasSize.height - _size.height),
              );
            });
            
            _updateLayerTransform();
          }
        },
        onPanEnd: (details) {
          setState(() {
            _isDragging = false;
          });
        },
        child: Stack(
          children: [
            // Layer content
            Container(
              width: _size.width,
              height: _size.height,
              decoration: BoxDecoration(
                border: widget.isSelected
                    ? Border.all(color: ColorConstants.primaryColor, width: 2)
                    : null,
              ),
              child: widget.child,
            ),
            
            // Selection overlay
            if (widget.isSelected && widget.showHandles) _buildSelectionOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionOverlay() {
    return Positioned.fill(
      child: Stack(
        children: [
          // Resize handles
          _buildResizeHandle(Alignment.topLeft),
          _buildResizeHandle(Alignment.topRight),
          _buildResizeHandle(Alignment.bottomLeft),
          _buildResizeHandle(Alignment.bottomRight),
          _buildResizeHandle(Alignment.topCenter),
          _buildResizeHandle(Alignment.bottomCenter),
          _buildResizeHandle(Alignment.centerLeft),
          _buildResizeHandle(Alignment.centerRight),
          
          // Rotation handle
          _buildRotationHandle(),
        ],
      ),
    );
  }

  Widget _buildResizeHandle(Alignment alignment) {
    return Positioned(
      left: _getHandleX(alignment),
      top: _getHandleY(alignment),
      child: GestureDetector(
        onPanStart: (details) {
          setState(() {
            _isResizing = true;
          });
        },
        onPanUpdate: (details) {
          _handleResize(alignment, details.delta);
        },
        onPanEnd: (details) {
          setState(() {
            _isResizing = false;
          });
        },
        child: Container(
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(
            color: ColorConstants.primaryColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRotationHandle() {
    return Positioned(
      left: _size.width / 2 - 8.w,
      top: -24.h,
      child: GestureDetector(
        onPanUpdate: (details) {
          // Calculate rotation angle
          final center = Offset(_size.width / 2, _size.height / 2);
          final angle = (details.localPosition - center).direction;
          
          // Update layer rotation
          final updatedTransform = widget.layer.transform.copyWith(
            rotation: angle,
          );
          final updatedLayer = widget.layer.copyWith(transform: updatedTransform);
          widget.onLayerUpdated?.call(updatedLayer);
        },
        child: Container(
          width: 16.w,
          height: 16.h,
          decoration: BoxDecoration(
            color: ColorConstants.warningColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.rotate_right,
            color: Colors.white,
            size: 8.sp,
          ),
        ),
      ),
    );
  }

  double _getHandleX(Alignment alignment) {
    switch (alignment) {
      case Alignment.topLeft:
      case Alignment.centerLeft:
      case Alignment.bottomLeft:
        return -6.w;
      case Alignment.topCenter:
      case Alignment.bottomCenter:
        return _size.width / 2 - 6.w;
      case Alignment.topRight:
      case Alignment.centerRight:
      case Alignment.bottomRight:
        return _size.width - 6.w;
      default:
        return 0;
    }
  }

  double _getHandleY(Alignment alignment) {
    switch (alignment) {
      case Alignment.topLeft:
      case Alignment.topCenter:
      case Alignment.topRight:
        return -6.h;
      case Alignment.centerLeft:
      case Alignment.centerRight:
        return _size.height / 2 - 6.h;
      case Alignment.bottomLeft:
      case Alignment.bottomCenter:
      case Alignment.bottomRight:
        return _size.height - 6.h;
      default:
        return 0;
    }
  }

  void _handleResize(Alignment alignment, Offset delta) {
    setState(() {
      double newWidth = _size.width;
      double newHeight = _size.height;
      double newX = _position.dx;
      double newY = _position.dy;

      // Handle width changes
      if (alignment == Alignment.topLeft ||
          alignment == Alignment.centerLeft ||
          alignment == Alignment.bottomLeft) {
        newWidth -= delta.dx;
        newX += delta.dx;
      } else if (alignment == Alignment.topRight ||
                 alignment == Alignment.centerRight ||
                 alignment == Alignment.bottomRight) {
        newWidth += delta.dx;
      } else if (alignment == Alignment.topCenter ||
                 alignment == Alignment.bottomCenter) {
        // No width change for center handles
      }

      // Handle height changes
      if (alignment == Alignment.topLeft ||
          alignment == Alignment.topCenter ||
          alignment == Alignment.topRight) {
        newHeight -= delta.dy;
        newY += delta.dy;
      } else if (alignment == Alignment.bottomLeft ||
                 alignment == Alignment.bottomCenter ||
                 alignment == Alignment.bottomRight) {
        newHeight += delta.dy;
      } else if (alignment == Alignment.centerLeft ||
                 alignment == Alignment.centerRight) {
        // No height change for center handles
      }

      // Apply constraints
      newWidth = newWidth.clamp(20.0, widget.canvasSize.width - newX);
      newHeight = newHeight.clamp(20.0, widget.canvasSize.height - newY);
      newX = newX.clamp(0.0, widget.canvasSize.width - newWidth);
      newY = newY.clamp(0.0, widget.canvasSize.height - newHeight);

      _size = Size(newWidth, newHeight);
      _position = Offset(newX, newY);
    });

    _updateLayerTransform();
  }

  void _updateLayerTransform() {
    final updatedTransform = widget.layer.transform.copyWith(
      x: _position.dx,
      y: _position.dy,
      width: _size.width,
      height: _size.height,
    );
    
    final updatedLayer = widget.layer.copyWith(transform: updatedTransform);
    widget.onLayerUpdated?.call(updatedLayer);
  }
}

// Usage Example:
/*
DraggableLayer(
  layer: layerModel,
  canvasSize: Size(800, 600),
  isSelected: selectedLayerId == layerModel.id,
  onLayerUpdated: (updatedLayer) {
    // Update layer in your state management
  },
  onLayerSelected: (layer) {
    // Set as selected layer
  },
  child: YourLayerContentWidget(),
)
*/
