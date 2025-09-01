import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controller/home_controller.dart';
import '../../../category_detail/screens/category_detail_screen.dart';
import '../../../../utils/responsive_helper.dart';

class CategoriesWidget extends StatelessWidget {
  final HomeController homeController;
  
  const CategoriesWidget({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with title and "View all" button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Categories',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context, 
                  phoneSize: 18, 
                  mediumTabletSize: 19,
                  largeTabletSize: 20
                ),
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
           ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context, 
                    '/all-categories',
                    arguments: {'homeController': homeController},
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF33816C),
                  padding: ResponsiveHelper.isTablet(context) 
                      ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h)
                      : EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 4, mediumTabletRadius: 5, largeTabletRadius: 6),
                    ),
                  ),
                  elevation: 0,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'View all',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
        
        // Responsive categories grid
        _buildResponsiveCategoriesGrid(context),
      ],
    );
  }

  Widget _buildResponsiveCategoriesGrid(BuildContext context) {
    final categories = [
      {'title': 'Painter', 'image': 'assets/images/painter.jpg'},
      {'title': 'Plumber', 'image': 'assets/images/plumber.jpg'},
      {'title': 'Carpenter', 'image': 'assets/images/carpenter.jpg'},
      {'title': 'House Help', 'image': 'assets/images/househelp.png'},
      {'title': 'Electrician', 'image': 'assets/images/electrician.jpg'},
      {'title': 'Priest', 'image': 'assets/images/priest.jpg'},
      {'title': 'Tutor', 'image': 'assets/images/tutor.jpg'},
      {'title': 'Beautician', 'image': 'assets/images/beautician.jpg'},
    ];

    if (ResponsiveHelper.isTablet(context)) {
      // For tablets, use a more spacious grid layout
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: ResponsiveHelper.getResponsiveGridCrossAxisCount(context),
          childAspectRatio: ResponsiveHelper.isTablet(context) ? 1.1 : 1.0,
          crossAxisSpacing: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 14, largeTabletSpacing: 20),
          mainAxisSpacing: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 24, mediumTabletSpacing: 24, largeTabletSpacing: 30),
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return _buildCategoryItem(
            categories[index]['title']!,
            categories[index]['image']!,
            context,
          );
        },
      );
    } else {
      // For phones, use the original row-based layout
      return Column(
        children: [
          // First row
          Row(
            children: [
              Expanded(child: _buildCategoryItem('Painter', 'assets/images/painter.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('Plumber', 'assets/images/plumber.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('Carpenter', 'assets/images/carpenter.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('House Help', 'assets/images/househelp.png', context)),
            ],
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 24, mediumTabletSpacing: 24, largeTabletSpacing: 30)),
          
          // Second row
          Row(
            children: [
              Expanded(child: _buildCategoryItem('Electrician', 'assets/images/electrician.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('Priest', 'assets/images/priest.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('Tutor', 'assets/images/tutor.jpg', context)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 14, mediumTabletSpacing: 15, largeTabletSpacing: 16)),
              Expanded(child: _buildCategoryItem('Beautician', 'assets/images/beautician.jpg', context)),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildCategoryItem(String title, String imagePath, BuildContext context) {
    return Column(
      children: [
        // Title
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 4, largeTabletSpacing: 4)),
        
        // Image box
        Container(
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 74, mediumTabletHeight: 90, largeTabletHeight: 63),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE2E2E2)),
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 4, mediumTabletRadius: 6, largeTabletRadius: 8),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 4, mediumTabletRadius: 6, largeTabletRadius: 8),
            ),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade100,
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey.shade400,
                    size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 30, mediumTabletSize: 35, largeTabletSize: 40),
                  ),
                );
              },
            ),
          ),
        ),
        
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
        
        // Explore button
        SizedBox(
          width: double.infinity,
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 22, mediumTabletHeight: 28, largeTabletHeight: 28),
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryDetailScreen(
                    categoryName: title,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF33816C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 4, mediumTabletRadius: 5, largeTabletRadius: 6),
                ),
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: Text(
              'Explore',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
} 