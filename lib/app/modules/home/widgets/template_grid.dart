import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/template/template_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';

class TemplateGrid extends GetView<TemplateController> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        final crossAxisCount = _getCrossAxisCount(sizingInformation);
        
        return GetBuilder<TemplateController>(
          init: TemplateController(),
          builder: (controller) {
            return Obx(() {
              if (controller.isLoading.value) {
                return _buildShimmerGrid(crossAxisCount);
              }
              
              if (controller.templates.isEmpty) {
                return _buildEmptyState();
              }
              
              final templates = controller.templates.take(6).toList();
              
              return GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 16.w,
                  mainAxisSpacing: 16.h,
                ),
                itemCount: templates.length,
                itemBuilder: (context, index) {
                  return _buildTemplateCard(templates[index]);
                },
              );
            });
          },
        );
      },
    );
  }

  int _getCrossAxisCount(SizingInformation sizingInformation) {
    switch (sizingInformation.deviceScreenType) {
      case DeviceScreenType.desktop:
        return 3;
      case DeviceScreenType.tablet:
        return 2;
      case DeviceScreenType.mobile:
        return 2;
      default:
        return 2;
    }
  }

  Widget _buildTemplateCard(template) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.TEMPLATE_PREVIEW, arguments: template),
      child: Container(
        decoration: BoxDecoration(
          color: ColorConstants.surfaceColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: ColorConstants.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Template thumbnail
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                  child: template['thumbnail'] != null
                      ? Image.network(
                          template['thumbnail'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildPlaceholderThumbnail(),
                        )
                      : _buildPlaceholderThumbnail(),
                ),
              ),
            ),
            
            // Template info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template['name'] ?? 'Template',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorConstants.textPrimaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 4.h),
                    
                    Text(
                      template['category']?.toString().replaceAll('-', ' ').capitalize ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                    ),
                    
                    Spacer(),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (template['isPremium'] == true)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: ColorConstants.warningColor,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              'PRO',
                              style: TextStyle(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else
                          SizedBox(),
                        
                        Row(
                          children: [
                            Icon(
                              Icons.download,
                              size: 12.sp,
                              color: ColorConstants.textSecondaryColor,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              '${template['usage']?['downloads'] ?? 0}',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: ColorConstants.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderThumbnail() {
    return Container(
      color: ColorConstants.borderColor,
      child: Center(
        child: Icon(
          Icons.video_library,
          color: ColorConstants.textSecondaryColor,
          size: 32.sp,
        ),
      ),
    );
  }

  Widget _buildShimmerGrid(int crossAxisCount) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: ColorConstants.surfaceColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ColorConstants.borderColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 16.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: ColorConstants.borderColor,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        height: 12.h,
                        width: 80.w,
                        decoration: BoxDecoration(
                          color: ColorConstants.borderColor,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64.sp,
            color: ColorConstants.textSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No templates available',
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
