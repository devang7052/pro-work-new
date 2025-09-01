import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/all_categories_controller.dart';
import '../../../repository/worker/worker_repository_mock.dart';
import 'widgets/search_home_widget.dart';
import '../controller/home_controller.dart';
import '../../category_detail/screens/category_detail_screen.dart';
import '../../../utils/responsive_helper.dart';

class AllCategoriesScreen extends StatefulWidget {
  final HomeController homeController;
  
  const AllCategoriesScreen({
    super.key,
    required this.homeController,
  });

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  late AllCategoriesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AllCategoriesController(
      workerRepository: WorkerRepositoryMock(),
    );
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: StreamBuilder<AllCategoriesState>(
        stream: _controller.stateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          
          return Padding(
            padding: ResponsiveHelper.getResponsivePadding(context),
            child: Column(
              children: [
                // Custom Back Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    children: [
                      Transform.rotate(
                        angle: 3.1416/2, // 180 degrees in radians (π)
                        child: Image.asset(
                          'assets/icons/downArrow.png',
                          width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                          height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                          color: const Color(0xFF33816C),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
                      Text(
                        'Back',
                        style: GoogleFonts.inter(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                          color: const Color(0xFF33816C),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
                
                // Search Bar
                SearchHomeWidget(
                  controller: widget.homeController,
                ),
                
                SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 17, mediumTabletSpacing: 19, largeTabletSpacing: 20)),
                
                // Services Title
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Services',
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                
                SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
                
                // Categories List
                Expanded(
                  child: state.isDataCached 
                    ? _buildCategoriesList(state.filteredCategories)
                    : state.isLoading 
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF33816C),
                          ),
                        )
                      : state.filteredCategories.isEmpty
                        ? _buildEmptyState()
                        : _buildCategoriesList(state.filteredCategories),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 64, mediumTabletSize: 72, largeTabletSize: 80),
            color: Colors.grey.shade400,
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
          Text(
            'No services found',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
          Text(
            'Try adjusting your search terms',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList(List<CategoryData> categories) {
    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return _buildServiceCard(categories[index]);
      },
    );
  }

  Widget _buildServiceCard(CategoryData category) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 144, mediumTabletHeight: 240, largeTabletHeight: 240),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left Section - Green Background with Content
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF33816C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(
                    ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                  ),
                  bottomLeft: Radius.circular(
                    ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                  ),
                ),
              ),
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.all(16.w)
                  : EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Service Name
                  Text(
                    category.name,
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  
                  // Description
                  Text(
                    category.description,
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 2, mediumTabletSpacing: 3, largeTabletSpacing: 4)),
                  // Worker Count
                  Text(
                    '${category.workerCount} ${category.name.toLowerCase()}s',
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  
                  SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 2, mediumTabletSpacing: 3, largeTabletSpacing: 4)),
                  // View All Button
                  SizedBox(
                    width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 100, mediumTabletWidth: 106, largeTabletWidth: 112),
                    height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 28, mediumTabletHeight: 30, largeTabletHeight: 32),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CategoryDetailScreen(
                              categoryName: category.name,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF33816C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 6, mediumTabletRadius: 7, largeTabletRadius: 8),
                          ),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'View All',
                        style: GoogleFonts.inter(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF33816C),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Right Section - Image
          Expanded(
            flex: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                ),
                bottomRight: Radius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                ),
              ),
              child: Image.asset(
                category.imagePath,
                fit: BoxFit.cover,
                height: double.infinity,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade200,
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
        ],
      ),
    );
  }
} 