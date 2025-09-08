import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/constants/color_constants.dart';

class TemplateStats extends StatelessWidget {
  final int totalDownloads;
  final int totalViews;
  final int totalLikes;
  final double averageRating;
  final Map<String, dynamic>? usageData;

  const TemplateStats({
    Key? key,
    this.totalDownloads = 0,
    this.totalViews = 0,
    this.totalLikes = 0,
    this.averageRating = 0.0,
    this.usageData,
  }) : super(key: key);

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
            'Template Statistics',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          
          SizedBox(height: 20.h),
          
          Row(
            children: [
              Expanded(child: _buildStatCard('Downloads', totalDownloads, Icons.download, ColorConstants.successColor)),
              SizedBox(width: 12.w),
              Expanded(child: _buildStatCard('Views', totalViews, Icons.visibility, ColorConstants.infoColor)),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          Row(
            children: [
              Expanded(child: _buildStatCard('Likes', totalLikes, Icons.favorite, ColorConstants.errorColor)),
              SizedBox(width: 12.w),
              Expanded(child: _buildRatingCard()),
            ],
          ),
          
          if (usageData != null) ...[
            SizedBox(height: 20.h),
            _buildUsageChart(),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32.sp, color: color),
          SizedBox(height: 8.h),
          Text(
            _formatNumber(value),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.warningColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstants.warningColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.star, size: 32.sp, color: ColorConstants.warningColor),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.warningColor,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(Icons.star, size: 16.sp, color: ColorConstants.warningColor),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Rating',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Usage Over Time',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 12.h),
        
        Container(
          height: 120.h,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: ColorConstants.darkBackgroundColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstants.darkBorderColor),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bar_chart,
                  size: 48.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Usage Chart Placeholder',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toString();
    }
  }
}
