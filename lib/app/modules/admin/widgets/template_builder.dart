import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/template_model.dart';
import '../../../data/models/slide_model.dart';
import '../../../utils/constants/color_constants.dart';
import 'slide_builder.dart';
import 'json_preview.dart';

class TemplateBuilder extends StatefulWidget {
  final TemplateModel? template;
  final Function(TemplateModel) onTemplateChanged;

  const TemplateBuilder({
    Key? key,
    this.template,
    required this.onTemplateChanged,
  }) : super(key: key);

  @override
  State<TemplateBuilder> createState() => _TemplateBuilderState();
}

class _TemplateBuilderState extends State<TemplateBuilder>
    with TickerProviderStateMixin {
  late TemplateModel _template;
  late TabController _tabController;
  int _selectedSlideIndex = 0;

  @override
  void initState() {
    super.initState();
    _template = widget.template ?? _createEmptyTemplate();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  TemplateModel _createEmptyTemplate() {
    return TemplateModel(
      name: 'New Template',
      description: '',
      category: 'marketing',
      settings: TemplateSettings(),
      slides: [],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      child: Column(
        children: [
          _buildTemplateHeader(),
          _buildTabBar(),
          Expanded(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildTemplateHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _template.name,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Template Name',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    _template = _template.copyWith(name: value);
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
              
              _buildActionButtons(),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _template.description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Template Description',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    _template = _template.copyWith(description: value);
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
              
              SizedBox(width: 20.w),
              
              DropdownButton<String>(
                value: _template.category,
                dropdownColor: ColorConstants.darkSurfaceColor,
                style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
                items: [
                  'marketing', 'social-media', 'education', 'business', 
                  'entertainment', 'wedding', 'birthday'
                ].map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.capitalize!),
                  );
                }).toList(),
                onChanged: (category) {
                  if (category != null) {
                    _template = _template.copyWith(category: category);
                    widget.onTemplateChanged(_template);
                  }
                },
              ),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          _buildTemplateStats(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        IconButton(
          onPressed: _addSlide,
          icon: Icon(Icons.add, color: ColorConstants.primaryColor),
          tooltip: 'Add Slide',
        ),
        
        IconButton(
          onPressed: _duplicateSlide,
          icon: Icon(Icons.copy, color: ColorConstants.primaryColor),
          tooltip: 'Duplicate Slide',
        ),
        
        IconButton(
          onPressed: _deleteSlide,
          icon: Icon(Icons.delete, color: ColorConstants.errorColor),
          tooltip: 'Delete Slide',
        ),
        
        SizedBox(width: 10.w),
        
        ElevatedButton.icon(
          onPressed: _previewTemplate,
          icon: Icon(Icons.play_arrow),
          label: Text('Preview'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorConstants.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateStats() {
    return Row(
      children: [
        _buildStatChip('${_template.slides.length} Slides', Icons.slideshow),
        SizedBox(width: 10.w),
        _buildStatChip('${_template.totalDuration.toInt()}s', Icons.timer),
        SizedBox(width: 10.w),
        _buildStatChip('${_template.settings.width}x${_template.settings.height}', Icons.aspect_ratio),
      ],
    );
  }

  Widget _buildStatChip(String label, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: ColorConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: ColorConstants.primaryColor),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: ColorConstants.primaryColor,
        unselectedLabelColor: ColorConstants.darkTextSecondaryColor,
        indicatorColor: ColorConstants.primaryColor,
        tabs: [
          Tab(text: 'Slides'),
          Tab(text: 'Settings'),
          Tab(text: 'JSON'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildSlidesTab(),
        _buildSettingsTab(),
        _buildJsonTab(),
      ],
    );
  }

  Widget _buildSlidesTab() {
    return Row(
      children: [
        // Slide thumbnails
        Container(
          width: 200.w,
          decoration: BoxDecoration(
            color: ColorConstants.darkBackgroundColor,
            border: Border(right: BorderSide(color: ColorConstants.darkBorderColor)),
          ),
          child: _buildSlideList(),
        ),
        
        // Slide editor
        Expanded(
          child: _template.slides.isNotEmpty
              ? SlideBuilder(
                  slide: _template.slides[_selectedSlideIndex],
                  onSlideChanged: (slide) {
                    _template.slides[_selectedSlideIndex] = slide;
                    widget.onTemplateChanged(_template);
                    setState(() {});
                  },
                )
              : _buildEmptyState(),
        ),
      ],
    );
  }

  Widget _buildSlideList() {
    return ListView.builder(
      padding: EdgeInsets.all(10.w),
      itemCount: _template.slides.length,
      itemBuilder: (context, index) {
        final slide = _template.slides[index];
        final isSelected = index == _selectedSlideIndex;
        
        return GestureDetector(
          onTap: () => setState(() => _selectedSlideIndex = index),
          child: Container(
            margin: EdgeInsets.only(bottom: 10.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: isSelected ? ColorConstants.primaryColor.withOpacity(0.1) : ColorConstants.darkSurfaceColor,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: isSelected ? ColorConstants.primaryColor : ColorConstants.darkBorderColor,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Slide thumbnail
                Container(
                  width: double.infinity,
                  height: 60.h,
                  decoration: BoxDecoration(
                    color: ColorConstants.darkBorderColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorConstants.darkTextSecondaryColor,
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                Text(
                  slide.name,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                Text(
                  '${slide.duration.toInt()}s',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.slideshow,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No slides yet',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add your first slide to get started',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
          SizedBox(height: 20.h),
          ElevatedButton.icon(
            onPressed: _addSlide,
            icon: Icon(Icons.add),
            label: Text('Add Slide'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Template Settings',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          
          SizedBox(height: 20.h),
          
          Row(
            children: [
              Expanded(
                child: _buildSettingField(
                  'Width',
                  _template.settings.width.toString(),
                  (value) {
                    final width = int.tryParse(value) ?? 1920;
                    _template = _template.copyWith(
                      settings: _template.settings.copyWith(width: width),
                    );
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
              
              SizedBox(width: 16.w),
              
              Expanded(
                child: _buildSettingField(
                  'Height',
                  _template.settings.height.toString(),
                  (value) {
                    final height = int.tryParse(value) ?? 1080;
                    _template = _template.copyWith(
                      settings: _template.settings.copyWith(height: height),
                    );
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          Row(
            children: [
              Expanded(
                child: _buildSettingField(
                  'FPS',
                  _template.settings.fps.toString(),
                  (value) {
                    final fps = int.tryParse(value) ?? 30;
                    _template = _template.copyWith(
                      settings: _template.settings.copyWith(fps: fps),
                    );
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
              
              SizedBox(width: 16.w),
              
              Expanded(
                child: _buildSettingField(
                  'Background Color',
                  _template.settings.backgroundColor,
                  (value) {
                    _template = _template.copyWith(
                      settings: _template.settings.copyWith(backgroundColor: value),
                    );
                    widget.onTemplateChanged(_template);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingField(String label, String value, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 8.h),
        
        TextFormField(
          initialValue: value,
          style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
          decoration: InputDecoration(
            filled: true,
            fillColor: ColorConstants.darkBackgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: ColorConstants.darkBorderColor),
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildJsonTab() {
    return JsonPreview(data: _template.toJson());
  }

  void _addSlide() {
    final newSlide = SlideModel(
      name: 'Slide ${_template.slides.length + 1}',
      duration: 3.0,
      background: SlideBackground(type: 'color', value: '#000000'),
      layers: [],
    );
    
    _template.slides.add(newSlide);
    _selectedSlideIndex = _template.slides.length - 1;
    widget.onTemplateChanged(_template);
    setState(() {});
  }

  void _duplicateSlide() {
    if (_template.slides.isNotEmpty && _selectedSlideIndex < _template.slides.length) {
      final originalSlide = _template.slides[_selectedSlideIndex];
      final duplicatedSlide = SlideModel.fromJson(originalSlide.toJson())
          .copyWith(name: '${originalSlide.name} Copy');
      
      _template.slides.insert(_selectedSlideIndex + 1, duplicatedSlide);
      _selectedSlideIndex = _selectedSlideIndex + 1;
      widget.onTemplateChanged(_template);
      setState(() {});
    }
  }

  void _deleteSlide() {
    if (_template.slides.isNotEmpty && _selectedSlideIndex < _template.slides.length) {
      _template.slides.removeAt(_selectedSlideIndex);
      
      if (_selectedSlideIndex >= _template.slides.length && _template.slides.isNotEmpty) {
        _selectedSlideIndex = _template.slides.length - 1;
      } else if (_template.slides.isEmpty) {
        _selectedSlideIndex = 0;
      }
      
      widget.onTemplateChanged(_template);
      setState(() {});
    }
  }

  void _previewTemplate() {
    // Implementation for template preview
    Get.snackbar('Preview', 'Template preview coming soon!');
  }
}
