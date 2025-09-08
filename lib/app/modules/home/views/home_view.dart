import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';
import '../widgets/template_grid.dart';
import '../widgets/recent_projects.dart';

class HomeView extends GetView<AuthController> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: _buildAppBar(sizingInformation),
          body: _buildBody(sizingInformation),
          floatingActionButton: _buildFloatingActionButton(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(SizingInformation sizingInformation) {
    final isMobile = sizingInformation.deviceScreenType == DeviceScreenType.mobile;
    
    return AppBar(
      backgroundColor: ColorConstants.surfaceColor,
      elevation: 0,
      title: Row(
        children: [
          Icon(
            Icons.video_call,
            color: ColorConstants.primaryColor,
            size: isMobile ? 24.sp : 28.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'Video Editor Pro',
            style: TextStyle(
              color: ColorConstants.textPrimaryColor,
              fontSize: isMobile ? 18.sp : 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        if (!isMobile) ...[
          IconButton(
            onPressed: () => Get.toNamed(Routes.TEMPLATES),
            icon: Icon(Icons.video_library, color: ColorConstants.textPrimaryColor),
            tooltip: 'Templates',
          ),
          IconButton(
            onPressed: () => Get.toNamed(Routes.PROJECTS),
            icon: Icon(Icons.folder, color: ColorConstants.textPrimaryColor),
            tooltip: 'My Projects',
          ),
          IconButton(
            onPressed: () => Get.toNamed(Routes.DRAFTS),
            icon: Icon(Icons.drafts, color: ColorConstants.textPrimaryColor),
            tooltip: 'Drafts',
          ),
        ],
        
        // User menu
        Obx(() => PopupMenuButton(
          icon: CircleAvatar(
            radius: isMobile ? 16.r : 18.r,
            backgroundColor: ColorConstants.primaryColor,
            child: controller.user.value?.avatar != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(50.r),
                    child: Image.network(
                      controller.user.value!.avatar!,
                      width: 36.w,
                      height: 36.h,
                      fit: BoxFit.cover,
                    ),
                  )
                : Text(
                    controller.user.value?.initials ?? 'U',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 12.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Profile'),
                dense: true,
              ),
              onTap: () => Get.toNamed(Routes.PROFILE),
            ),
            if (controller.isAdmin) ...[
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.admin_panel_settings),
                  title: Text('Admin Panel'),
                  dense: true,
                ),
                onTap: () => Get.toNamed(Routes.ADMIN_DASHBOARD),
              ),
            ],
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.settings),
                title: Text('Settings'),
                dense: true,
              ),
              onTap: () => _showSettings(),
            ),
            PopupMenuDivider(),
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text('Logout', style: TextStyle(color: Colors.red)),
                dense: true,
              ),
              onTap: () => controller.logout(),
            ),
          ],
        )),
        
        SizedBox(width: 8.w),
      ],
    );
  }

  Widget _buildBody(SizingInformation sizingInformation) {
    final isMobile = sizingInformation.deviceScreenType == DeviceScreenType.mobile;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16.w : 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          _buildWelcomeSection(isMobile),
          
          SizedBox(height: 32.h),
          
          // Quick actions
          _buildQuickActions(isMobile),
          
          SizedBox(height: 32.h),
          
          // Recent projects
          _buildSectionHeader('Recent Projects', onSeeAll: () => Get.toNamed(Routes.PROJECTS)),
          SizedBox(height: 16.h),
          RecentProjects(),
          
          SizedBox(height: 32.h),
          
          // Popular templates
          _buildSectionHeader('Popular Templates', onSeeAll: () => Get.toNamed(Routes.TEMPLATES)),
          SizedBox(height: 16.h),
          TemplateGrid(),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20.w : 32.w),
      decoration: BoxDecoration(
        gradient: ColorConstants.primaryGradient,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Text(
            'Welcome back, ${controller.user.value?.firstName ?? 'Creator'}!',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 24.sp : 28.sp,
              fontWeight: FontWeight.bold,
            ),
          )),
          
          SizedBox(height: 8.h),
          
          Text(
            'Ready to create your next amazing video?',
            style: TextStyle(
              color: Colors.white70,
              fontSize: isMobile ? 14.sp : 16.sp,
            ),
          ),
          
          SizedBox(height: 20.h),
          
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _createNewProject(),
                icon: Icon(Icons.add, size: 18.sp),
                label: Text('New Project'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ColorConstants.primaryColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16.w : 24.w,
                    vertical: isMobile ? 12.h : 16.h,
                  ),
                ),
              ),
              
              SizedBox(width: 12.w),
              
              OutlinedButton.icon(
                onPressed: () => Get.toNamed(Routes.TEMPLATES),
                icon: Icon(Icons.video_library, size: 18.sp),
                label: Text('Browse Templates'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16.w : 24.w,
                    vertical: isMobile ? 12.h : 16.h,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(bool isMobile) {
    final actions = [
      _ActionItem(
        icon: Icons.upload_file,
        title: 'Upload Media',
        subtitle: 'Import videos, images, audio',
        color: ColorConstants.successColor,
        onTap: () => _showMediaUpload(),
      ),
      _ActionItem(
        icon: Icons.video_library,
        title: 'Templates',
        subtitle: 'Browse pre-made templates',
        color: ColorConstants.primaryColor,
        onTap: () => Get.toNamed(Routes.TEMPLATES),
      ),
      _ActionItem(
        icon: Icons.folder,
        title: 'My Projects',
        subtitle: 'Access your video projects',
        color: ColorConstants.warningColor,
        onTap: () => Get.toNamed(Routes.PROJECTS),
      ),
      _ActionItem(
        icon: Icons.drafts,
        title: 'Drafts',
        subtitle: 'Continue from where you left',
        color: ColorConstants.infoColor,
        onTap: () => Get.toNamed(Routes.DRAFTS),
      ),
    ];

    if (isMobile) {
      return Column(
        children: actions.map((action) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: _buildActionCard(action, true),
        )).toList(),
      );
    }

    return Row(
      children: actions.map((action) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: actions.last == action ? 0 : 16.w),
          child: _buildActionCard(action, false),
        ),
      )).toList(),
    );
  }

  Widget _buildActionCard(_ActionItem action, bool isMobile) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 16.w : 20.w),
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
        child: isMobile
            ? Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: action.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      action.icon,
                      color: action.color,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          action.title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: ColorConstants.textPrimaryColor,
                          ),
                        ),
                        Text(
                          action.subtitle,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstants.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: ColorConstants.textSecondaryColor,
                    size: 16.sp,
                  ),
                ],
              )
            : Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: action.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      action.icon,
                      color: action.color,
                      size: 32.sp,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    action.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants.textPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    action.subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstants.textSecondaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.textPrimaryColor,
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text(
              'See All',
              style: TextStyle(
                color: ColorConstants.primaryColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () => _createNewProject(),
      backgroundColor: ColorConstants.primaryColor,
      icon: Icon(Icons.add),
      label: Text('New Project'),
    );
  }

  void _createNewProject() {
    Get.dialog(
      Dialog(
        child: Container(
          width: 400.w,
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Create New Project',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20.h),
              ListTile(
                leading: Icon(Icons.video_camera_back),
                title: Text('Blank Project'),
                subtitle: Text('Start with an empty canvas'),
                onTap: () {
                  Get.back();
                  Get.toNamed(Routes.VIDEO_EDITOR);
                },
              ),
              ListTile(
                leading: Icon(Icons.video_library),
                title: Text('From Template'),
                subtitle: Text('Choose from our templates'),
                onTap: () {
                  Get.back();
                  Get.toNamed(Routes.TEMPLATES);
                },
              ),
              ListTile(
                leading: Icon(Icons.upload_file),
                title: Text('Import Video'),
                subtitle: Text('Start with your own video'),
                onTap: () {
                  Get.back();
                  _showMediaUpload();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMediaUpload() {
    // Implementation for media upload
    Get.snackbar(
      'Feature Coming Soon',
      'Media upload will be available soon!',
      backgroundColor: ColorConstants.infoColor,
      colorText: Colors.white,
    );
  }

  void _showSettings() {
    // Implementation for settings
    Get.snackbar(
      'Settings',
      'Settings panel coming soon!',
      backgroundColor: ColorConstants.infoColor,
      colorText: Colors.white,
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  _ActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
