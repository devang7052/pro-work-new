import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/responsive_helper.dart';

class RatingStarsWidget extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onRatingChanged;
  final double size;
  final bool isInteractive;

  const RatingStarsWidget({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.size = 46.0,
    this.isInteractive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isSelected = starIndex <= rating;
        
        return GestureDetector(
          onTap: isInteractive ? () => onRatingChanged(starIndex) : null,
          child: Container(
            padding: ResponsiveHelper.isTablet(context)
                ? EdgeInsets.all(6.w)
                : EdgeInsets.all(4.w),
            child: Icon(
              isSelected ? Icons.star : Icons.star_border,
              color: isSelected ? const Color(0xFFFDD835) : Colors.grey.shade400,
              size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 46, mediumTabletSize: 49, largeTabletSize: 52),
            ),
          ),
        );
      }),
    );
  }
} 