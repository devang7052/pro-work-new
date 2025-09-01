import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class CategorySearchWidget extends StatefulWidget {
  final String categoryName;
  final Function(String) onSearchChanged;
  final VoidCallback? onClearSearch;

  const CategorySearchWidget({
    super.key,
    required this.categoryName,
    required this.onSearchChanged,
    this.onClearSearch,
  });

  @override
  State<CategorySearchWidget> createState() => _CategorySearchWidgetState();
}

class _CategorySearchWidgetState extends State<CategorySearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _hasText = _searchController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmitted(String value) {
    widget.onSearchChanged(value.trim());
  }

  void _clearSearch() {
    _searchController.clear();
    widget.onSearchChanged('');
    if (widget.onClearSearch != null) {
      widget.onClearSearch!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 48, mediumTabletHeight: 52, largeTabletHeight: 56),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Search icon
          Padding(
            padding: EdgeInsets.only(left: ResponsiveHelper.isTablet(context) ? 20.w : 16.w),
            child: Icon(
              Icons.search,
              size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
              color: Colors.grey.shade600,
            ),
          ),
          
          // Search text field
          Expanded(
            child: TextField(
              controller: _searchController,
              onSubmitted: _onSearchSubmitted,
              onChanged: (value) {
                // Debounce search for better performance
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (_searchController.text == value) {
                    widget.onSearchChanged(value.trim());
                  }
                });
              },
              decoration: InputDecoration(
                hintText: 'Search in ${widget.categoryName}...',
                hintStyle: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
                border: InputBorder.none,
                contentPadding: ResponsiveHelper.isTablet(context)
                    ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h)
                    : EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              ),
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
          
          // Clear button (only show when there's text)
          if (_hasText)
            Padding(
              padding: EdgeInsets.only(right: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
              child: InkWell(
                onTap: _clearSearch,
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 20, mediumTabletRadius: 22, largeTabletRadius: 24),
                ),
                child: Container(
                  padding: ResponsiveHelper.isTablet(context)
                      ? EdgeInsets.all(8.w)
                      : EdgeInsets.all(6.w),
                  child: Icon(
                    Icons.clear,
                    size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          
          // Filter button (placeholder for future functionality)
          Padding(
            padding: EdgeInsets.only(right: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
            child: InkWell(
              onTap: () {
                // TODO: Implement filter functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Filter functionality coming soon!'),
                    backgroundColor: Color(0xFF33816C),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(
                ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 20, mediumTabletRadius: 22, largeTabletRadius: 24),
              ),
              child: Container(
                padding: ResponsiveHelper.isTablet(context)
                    ? EdgeInsets.all(8.w)
                    : EdgeInsets.all(6.w),
                child: Icon(
                  Icons.tune,
                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                  color: const Color(0xFF33816C),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 