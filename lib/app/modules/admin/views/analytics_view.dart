import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/admin/admin_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/admin_sidebar.dart';

class AnalyticsView extends GetView<AdminController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      body: Row(
        children: [
          AdminSidebar(currentRoute: '/admin/analytics'),
          Expanded(child: _buildAnalyticsContent()),
        ],
      ),
    );
  }

  Widget _buildAnalyticsContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 30.h),
          _buildMetricsRow(),
          SizedBox(height: 30.h),
          Row(
            children: [
              Expanded(child: _buildUserAnalytics()),
              SizedBox(width: 20.w),
              Expanded(child: _buildTemplateAnalytics()),
            ],
          ),
          SizedBox(height: 30.h),
          _buildExportAnalytics(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics',
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: ColorConstants.darkTextPrimaryColor,
              ),
            ),
            Text(
              'Track your platform\'s performance and user engagement.',
              style: TextStyle(
                fontSize: 14.sp,
                color: ColorConstants.darkTextSecondaryColor,
              ),
            ),
          ],
        ),
        Spacer(),
        DropdownButton<String>(
          value: 'Last 7 days',
          dropdownColor: ColorConstants.darkSurfaceColor,
          style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
          items: ['Last 7 days', 'Last 30 days', 'Last 3 months', 'Last year']
              .map((period) => DropdownMenuItem(value: period, child: Text(period)))
              .toList(),
          onChanged: (period) {},
        ),
      ],
    );
  }

  Widget _buildMetricsRow() {
    return Row(
      children: [
        Expanded(child: _buildMetricCard('Total Views', '125,439', '+12.5%', ColorConstants.primaryColor)),
        SizedBox(width: 16.w),
        Expanded(child: _buildMetricCard('Active Users', '2,847', '+8.3%', ColorConstants.successColor)),
        SizedBox(width: 16.w),
        Expanded(child: _buildMetricCard('Templates Used', '1,234', '+15.7%', ColorConstants.warningColor)),
        SizedBox(width: 16.w),
        Expanded(child: _buildMetricCard('Videos Exported', '4,567', '+22.1%', ColorConstants.infoColor)),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String change, Color color) {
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
            title,
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: ColorConstants.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              change,
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorConstants.successColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserAnalytics() {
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
            'User Analytics',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 20.h),
          Container(
            height: 200.h,
            child: Center(
              child: Text(
                'User Analytics Chart Placeholder',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateAnalytics() {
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
            'Template Analytics',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 20.h),
          Container(
            height: 200.h,
            child: Center(
              child: Text(
                'Template Analytics Chart Placeholder',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportAnalytics() {
    return Container(
      width: double.infinity,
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
            'Export Analytics',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 20.h),
          Container(
            height: 300.h,
            child: Center(
              child: Text(
                'Export Analytics Chart Placeholder',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
