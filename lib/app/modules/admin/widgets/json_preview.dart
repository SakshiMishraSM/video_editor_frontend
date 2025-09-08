import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../utils/constants/color_constants.dart';

class JsonPreview extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool editable;
  final Function(Map<String, dynamic>)? onChanged;

  const JsonPreview({
    Key? key,
    required this.data,
    this.editable = false,
    this.onChanged,
  }) : super(key: key);

  @override
  State<JsonPreview> createState() => _JsonPreviewState();
}

class _JsonPreviewState extends State<JsonPreview> {
  late TextEditingController _controller;
  bool _isValid = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _formatJson(widget.data),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatJson(Map<String, dynamic> data) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 16.h),
          Expanded(child: _buildJsonEditor()),
          if (!_isValid) _buildErrorMessage(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'JSON Preview',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        Spacer(),
        
        IconButton(
          onPressed: _copyToClipboard,
          icon: Icon(Icons.copy, color: ColorConstants.primaryColor),
          tooltip: 'Copy to Clipboard',
        ),
        
        if (widget.editable) ...[
          IconButton(
            onPressed: _resetJson,
            icon: Icon(Icons.refresh, color: ColorConstants.warningColor),
            tooltip: 'Reset',
          ),
          
          IconButton(
            onPressed: _validateAndSave,
            icon: Icon(Icons.save, color: ColorConstants.successColor),
            tooltip: 'Save Changes',
          ),
        ],
      ],
    );
  }

  Widget _buildJsonEditor() {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.darkBackgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: _isValid ? ColorConstants.darkBorderColor : ColorConstants.errorColor,
        ),
      ),
      child: widget.editable
          ? TextField(
              controller: _controller,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.sp,
                color: ColorConstants.darkTextPrimaryColor,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16.w),
              ),
              maxLines: null,
              expands: true,
              onChanged: _validateJson,
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: SelectableText(
                _controller.text,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.sp,
                  color: ColorConstants.darkTextPrimaryColor,
                ),
              ),
            ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorConstants.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstants.errorColor),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: ColorConstants.errorColor, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              _errorMessage,
              style: TextStyle(
                color: ColorConstants.errorColor,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _validateJson(String value) {
    try {
      jsonDecode(value);
      setState(() {
        _isValid = true;
        _errorMessage = '';
      });
    } catch (e) {
      setState(() {
        _isValid = false;
        _errorMessage = 'Invalid JSON: $e';
      });
    }
  }

  void _validateAndSave() {
    if (!widget.editable || widget.onChanged == null) return;

    try {
      final data = jsonDecode(_controller.text) as Map<String, dynamic>;
      widget.onChanged!(data);
      Get.snackbar('Success', 'JSON updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Invalid JSON format: $e');
    }
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _controller.text));
    Get.snackbar('Copied', 'JSON copied to clipboard');
  }

  void _resetJson() {
    setState(() {
      _controller.text = _formatJson(widget.data);
      _isValid = true;
      _errorMessage = '';
    });
  }
}

// Enhanced JSON viewer with syntax highlighting
class JsonHighlightWidget extends StatelessWidget {
  final Map<String, dynamic> data;
  final int indentLevel;

  const JsonHighlightWidget({
    Key? key,
    required this.data,
    this.indentLevel = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data.entries.map((entry) => _buildJsonEntry(entry)).toList(),
    );
  }

  Widget _buildJsonEntry(MapEntry<String, dynamic> entry) {
    final indent = '  ' * indentLevel;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indent
          Text(
            indent,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: Colors.transparent,
            ),
          ),
          
          // Key
          Text(
            '"${entry.key}": ',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: ColorConstants.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          // Value
          Expanded(child: _buildValueWidget(entry.value)),
        ],
      ),
    );
  }

  Widget _buildValueWidget(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '{',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: JsonHighlightWidget(
              data: value,
              indentLevel: indentLevel + 1,
            ),
          ),
          Text(
            '}',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
        ],
      );
    } else if (value is List) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          ...value.asMap().entries.map((entry) => Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: _buildValueWidget(entry.value),
          )),
          Text(
            ']',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.sp,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
        ],
      );
    } else {
      return Text(
        _formatPrimitiveValue(value),
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 12.sp,
          color: _getValueColor(value),
        ),
      );
    }
  }

  String _formatPrimitiveValue(dynamic value) {
    if (value is String) {
      return '"$value"';
    } else if (value == null) {
      return 'null';
    } else {
      return value.toString();
    }
  }

  Color _getValueColor(dynamic value) {
    if (value is String) {
      return ColorConstants.successColor;
    } else if (value is num) {
      return ColorConstants.warningColor;
    } else if (value is bool) {
      return ColorConstants.infoColor;
    } else if (value == null) {
      return ColorConstants.errorColor;
    } else {
      return ColorConstants.darkTextPrimaryColor;
    }
  }
}
