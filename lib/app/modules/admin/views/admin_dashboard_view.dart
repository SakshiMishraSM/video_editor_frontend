import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/admin/admin_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/template_stats.dart';

class AdminDashboardView extends GetView<AdminController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      body: Row(
        children: [
          AdminSidebar(currentRoute: '/admin/dashboard'),
          Expanded(child: _buildDashboardContent()),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 30.h),
          _buildStatsCards(),
          SizedBox(height: 30.h),
          Row(
            children: [
              Expanded(flex: 2, child: _buildRecentActivity()),
              SizedBox(width: 20.w),
              Expanded(child: _buildQuickActions()),
            ],
          ),
          SizedBox(height: 30.h),
          _buildChartsSection(),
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
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: ColorConstants.darkTextPrimaryColor,
              ),
            ),
            Text(
              'Welcome back! Here\'s what\'s happening today.',
              style: TextStyle(
                fontSize: 14.sp,
                color: ColorConstants.darkTextSecondaryColor,
              ),
            ),
          ],
        ),
        Spacer(),
        IconButton(
          onPressed: controller.refreshDashboard,
          icon: Icon(Icons.refresh, color: ColorConstants.primaryColor),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: Obx(() => _buildStatCard(
            'Total Users',
            controller.totalUsers.value.toString(),
            Icons.people,
            ColorConstants.primaryColor,
            '+12% from last month',
          )),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Obx(() => _buildStatCard(
            'Total Projects',
            controller.totalProjects.value.toString(),
            Icons.video_library,
            ColorConstants.successColor,
            '+8% from last month',
          )),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Obx(() => _buildStatCard(
            'Templates',
            controller.totalTemplates.value.toString(),
            Icons.design_services,
            ColorConstants.warningColor,
            '+5% from last month',
          )),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Obx(() => _buildStatCard(
            'Active Users',
            controller.activeUsers.value.toString(),
            Icons.online_prediction,
            ColorConstants.infoColor,
            '+3% from last hour',
          )),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String trend) {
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
          Row(
            children: [
              Icon(icon, color: color, size: 24.sp),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: ColorConstants.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  trend,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: ColorConstants.successColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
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
            'Recent Activity',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 20.h),
          Obx(() {
            if (controller.recentActivity.isEmpty) {
              return Center(
                child: Text(
                  'No recent activity',
                  style: TextStyle(
                    color: ColorConstants.darkTextSecondaryColor,
                    fontSize: 14.sp,
                  ),
                ),
              );
            }
            
            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: controller.recentActivity.length.clamp(0, 5),
              itemBuilder: (context, index) {
                final activity = controller.recentActivity[index];
                return _buildActivityItem(activity);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16.r,
            backgroundColor: ColorConstants.primaryColor.withOpacity(0.1),
            child: Icon(
              _getActivityIcon(activity['type']),
              color: ColorConstants.primaryColor,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['description'] ?? '',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                ),
                Text(
                  activity['timestamp'] ?? '',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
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
            'Quick Actions',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 20.h),
          _buildActionButton('Create Template', Icons.add, () {
            Get.toNamed('/admin/template-creator');
          }),
          SizedBox(height: 12.h),
          _buildActionButton('Manage Templates', Icons.settings, () {
            Get.toNamed('/admin/template-management');
          }),
          SizedBox(height: 12.h),
          _buildActionButton('View Analytics', Icons.analytics, () {
            Get.toNamed('/admin/analytics');
          }),
          SizedBox(height: 12.h),
          _buildActionButton('User Management', Icons.people, () {
            Get.toNamed('/admin/users');
          }),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: ColorConstants.darkBackgroundColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: ColorConstants.darkBorderColor),
        ),
        child: Row(
          children: [
            Icon(icon, color: ColorConstants.primaryColor, size: 20.sp),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                color: ColorConstants.darkTextPrimaryColor,
              ),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: ColorConstants.darkTextSecondaryColor,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsSection() {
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
            'Analytics Overview',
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart,
                    size: 64.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Charts Coming Soon',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: ColorConstants.darkTextSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String? type) {
    switch (type) {
      case 'user_registered':
        return Icons.person_add;
      case 'template_created':
        return Icons.add_box;
      case 'project_exported':
        return Icons.download;
      default:
        return Icons.info;
    }
  }
}
