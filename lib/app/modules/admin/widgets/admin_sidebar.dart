import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';

class AdminSidebar extends StatelessWidget {
  final String currentRoute;

  const AdminSidebar({
    Key? key,
    required this.currentRoute,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260.w,
      height: double.infinity,
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        boxShadow: [
          BoxShadow(
            color: ColorConstants.shadowColor,
            blurRadius: 10,
            offset: Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildMenuItems()),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.primaryColor,
        border: Border(
          bottom: BorderSide(color: ColorConstants.darkBorderColor),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.admin_panel_settings,
            color: Colors.white,
            size: 32.sp,
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admin Panel',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Video Editor Pro',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItems() {
    final menuItems = [
      AdminMenuItem(
        icon: Icons.dashboard,
        title: 'Dashboard',
        route: Routes.ADMIN_DASHBOARD,
      ),
      AdminMenuItem(
        icon: Icons.video_library,
        title: 'Template Creator',
        route: Routes.TEMPLATE_CREATOR,
      ),
      AdminMenuItem(
        icon: Icons.manage_accounts,
        title: 'Template Management',
        route: Routes.TEMPLATE_MANAGEMENT,
      ),
      AdminMenuItem(
        icon: Icons.analytics,
        title: 'Analytics',
        route: Routes.ANALYTICS,
      ),
      AdminMenuItem(
        icon: Icons.people,
        title: 'User Management',
        route: '/admin/users',
      ),
      AdminMenuItem(
        icon: Icons.settings,
        title: 'Settings',
        route: '/admin/settings',
      ),
    ];

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        return _buildMenuItem(menuItems[index]);
      },
    );
  }

  Widget _buildMenuItem(AdminMenuItem item) {
    final isActive = currentRoute == item.route;
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: isActive ? ColorConstants.primaryColor.withOpacity(0.1) : null,
      ),
      child: ListTile(
        leading: Icon(
          item.icon,
          color: isActive ? ColorConstants.primaryColor : ColorConstants.darkTextSecondaryColor,
          size: 20.sp,
        ),
        title: Text(
          item.title,
          style: TextStyle(
            color: isActive ? ColorConstants.primaryColor : ColorConstants.darkTextPrimaryColor,
            fontSize: 14.sp,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () => Get.toNamed(item.route),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: ColorConstants.darkBorderColor),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.logout,
              color: ColorConstants.errorColor,
              size: 20.sp,
            ),
            title: Text(
              'Logout',
              style: TextStyle(
                color: ColorConstants.errorColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () => _showLogoutDialog(),
            contentPadding: EdgeInsets.zero,
          ),
          
          SizedBox(height: 10.h),
          
          Text(
            'v1.0.0',
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout from admin panel?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.offAllNamed(Routes.LOGIN);
            },
            style: ElevatedButton.styleFrom(backgroundColor: ColorConstants.errorColor),
            child: Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class AdminMenuItem {
  final IconData icon;
  final String title;
  final String route;

  AdminMenuItem({
    required this.icon,
    required this.title,
    required this.route,
  });
}
