import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/constants/color_constants.dart';

class DashboardView extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed('/profile'),
            icon: Icon(Icons.person),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => Text(
              'Welcome, ${authController.user.value?.name ?? 'User'}!',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            )),
            
            SizedBox(height: 30.h),
            
            _buildQuickActions(),
            
            SizedBox(height: 30.h),
            
            _buildRecentActivity(),
            
            SizedBox(height: 30.h),
            
            _buildStatistics(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        SizedBox(height: 16.h),
        
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'New Project',
                Icons.add,
                ColorConstants.primaryColor,
                () => Get.toNamed('/video-editor'),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildActionCard(
                'Browse Templates',
                Icons.video_library,
                ColorConstants.successColor,
                () => Get.toNamed('/templates'),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 16.h),
        
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'My Projects',
                Icons.folder,
                ColorConstants.warningColor,
                () => Get.toNamed('/projects'),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildActionCard(
                'Drafts',
                Icons.drafts,
                ColorConstants.infoColor,
                () => Get.toNamed('/drafts'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32.sp),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        SizedBox(height: 16.h),
        
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: ColorConstants.surfaceColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            children: [
              _buildActivityItem('Created new project "Summer Vacation"', '2 hours ago'),
              _buildActivityItem('Exported video "Marketing Promo"', '1 day ago'),
              _buildActivityItem('Used template "Social Media Post"', '3 days ago'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String activity, String time) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.history, color: Colors.grey[600], size: 16.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              activity,
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        SizedBox(height: 16.h),
        
        Row(
          children: [
            Expanded(child: _buildStatCard('Projects', '12', ColorConstants.primaryColor)),
            SizedBox(width: 16.w),
            Expanded(child: _buildStatCard('Templates Used', '8', ColorConstants.successColor)),
            SizedBox(width: 16.w),
            Expanded(child: _buildStatCard('Videos Exported', '25', ColorConstants.warningColor)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
