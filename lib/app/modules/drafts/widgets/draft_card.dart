import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/models/draft_model.dart';
import '../../../utils/constants/color_constants.dart';

class DraftCard extends StatelessWidget {
  final DraftModel draft;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const DraftCard({
    Key? key,
    required this.draft,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.borderColor),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.shadowColor,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildTypeIndicator(),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.name,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: ColorConstants.textPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _formatDateTime(draft.updatedAt),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstants.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(Icons.restore, size: 16.sp),
                            SizedBox(width: 8.w),
                            Text('Restore'),
                          ],
                        ),
                        onTap: onTap,
                      ),
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 16.sp, color: Colors.red),
                            SizedBox(width: 8.w),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                        onTap: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              _buildMetadata(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIndicator() {
    final isAutoSave = draft.type == DraftType.auto;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isAutoSave 
            ? ColorConstants.warningColor.withOpacity(0.1)
            : ColorConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAutoSave ? Icons.auto_awesome : Icons.save,
            size: 12.sp,
            color: isAutoSave ? ColorConstants.warningColor : ColorConstants.primaryColor,
          ),
          SizedBox(width: 4.w),
          Text(
            isAutoSave ? 'Auto' : 'Manual',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: isAutoSave ? ColorConstants.warningColor : ColorConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadata() {
    return Row(
      children: [
        _buildMetadataItem(Icons.timer, '${draft.metadata.duration.toInt()}s'),
        SizedBox(width: 16.w),
        _buildMetadataItem(Icons.layers, '${draft.metadata.layerCount}'),
        SizedBox(width: 16.w),
        _buildMetadataItem(Icons.storage, _formatFileSize(draft.metadata.fileSize)),
        
        Spacer(),
        
        if (_isExpiringSoon())
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: ColorConstants.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              'Expires Soon',
              style: TextStyle(
                fontSize: 9.sp,
                color: ColorConstants.warningColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetadataItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 12.sp,
          color: ColorConstants.textSecondaryColor,
        ),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.sp,
            color: ColorConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  bool _isExpiringSoon() {
    final daysUntilExpiration = draft.expiresAt.difference(DateTime.now()).inDays;
    return daysUntilExpiration <= 3;
  }
}
