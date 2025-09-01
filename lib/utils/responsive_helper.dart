import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResponsiveHelper {
  static bool isPhone(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600;
  }

  static bool isLargeTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 900;
  }

  // New method specifically for 8-9 inch tablets
  static bool isMediumTablet(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 900;
  }

  // New method for extra large tablets (10+ inches)
  static bool isExtraLargeTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  // Responsive padding methods - Updated for better 8-9 inch tablet support
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isPhone(context)) {
      return EdgeInsets.all(16.w);
    } else if (isMediumTablet(context)) {
      // Specific handling for 8-9 inch tablets
      return EdgeInsets.all(20.w);
    } else if (isLargeTablet(context)) {
      return EdgeInsets.all(24.w);
    } else {
      return EdgeInsets.all(32.w);
    }
  }

  // Responsive font size methods - Updated for better 8-9 inch tablet support
  static double getResponsiveFontSize(BuildContext context, {
    double phoneSize = 15,
    double mediumTabletSize = 15, // New parameter for 8-9 inch tablets
    double largeTabletSize = 16,
    double extraLargeTabletSize = 18,
  }) {
    if (isPhone(context)) {
      return phoneSize.sp;
    } else if (isMediumTablet(context)) {
      return mediumTabletSize.sp;
    } else if (isLargeTablet(context)) {
      return largeTabletSize.sp;
    } else {
      return extraLargeTabletSize.sp;
    }
  }

  // Responsive spacing methods - Updated for better 8-9 inch tablet support
  static double getResponsiveSpacing(BuildContext context, {
    double phoneSpacing = 9,
    double mediumTabletSpacing = 10, // New parameter for 8-9 inch tablets
    double largeTabletSpacing = 12,
    double extraLargeTabletSpacing = 16,
  }) {
    if (isPhone(context)) {
      return phoneSpacing.h;
    } else if (isMediumTablet(context)) {
      return mediumTabletSpacing.h;
    } else if (isLargeTablet(context)) {
      return largeTabletSpacing.h;
    } else {
      return extraLargeTabletSpacing.h;
    }
  }

  // Responsive container width methods - Updated for better 8-9 inch tablet support
  static double getResponsiveWidth(BuildContext context, {
    double phoneWidth = 100,
    double mediumTabletWidth = 110, // New parameter for 8-9 inch tablets
    double largeTabletWidth = 120,
    double extraLargeTabletWidth = 150,
  }) {
    if (isPhone(context)) {
      return phoneWidth.w;
    } else if (isMediumTablet(context)) {
      return mediumTabletWidth.w;
    } else if (isLargeTablet(context)) {
      return largeTabletWidth.w;
    } else {
      return extraLargeTabletWidth.w;
    }
  }

  // Responsive container height methods - Updated for better 8-9 inch tablet support
  static double getResponsiveHeight(BuildContext context, {
    double phoneHeight = 100,
    double mediumTabletHeight = 110, // New parameter for 8-9 inch tablets
    double largeTabletHeight = 120,
    double extraLargeTabletHeight = 150,
  }) {
    if (isPhone(context)) {
      return phoneHeight.h;
    } else if (isMediumTablet(context)) {
      return mediumTabletHeight.h;
    } else if (isLargeTablet(context)) {
      return largeTabletHeight.h;
    } else {
      return extraLargeTabletHeight.h;
    }
  }

  // Responsive grid methods - Updated for better 8-9 inch tablet support
  static int getResponsiveGridCrossAxisCount(BuildContext context) {
    if (isPhone(context)) {
      return 2;
    } else if (isMediumTablet(context)) {
      return 2; // Keep 2 columns for 8-9 inch tablets to prevent overflow
    } else if (isLargeTablet(context)) {
      return 3;
    } else {
      return 4;
    }
  }

  // Responsive card methods - Updated for better 8-9 inch tablet support
  static double getResponsiveCardWidth(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (isPhone(context)) {
      return screenWidth * 0.45; // 2 cards per row with spacing
    } else if (isMediumTablet(context)) {
      return screenWidth * 0.42; // Slightly larger cards for 8-9 inch tablets
    } else if (isLargeTablet(context)) {
      return screenWidth * 0.3; // 3 cards per row with spacing
    } else {
      return screenWidth * 0.22; // 4 cards per row with spacing
    }
  }

  // Responsive image size methods - Updated for better 8-9 inch tablet support
  static double getResponsiveImageSize(BuildContext context, {
    double phoneSize = 50,
    double mediumTabletSize = 55, // New parameter for 8-9 inch tablets
    double largeTabletSize = 60,
    double extraLargeTabletSize = 70,
  }) {
    if (isPhone(context)) {
      return phoneSize.w;
    } else if (isMediumTablet(context)) {
      return mediumTabletSize.w;
    } else if (isLargeTablet(context)) {
      return largeTabletSize.w;
    } else {
      return extraLargeTabletSize.w;
    }
  }

  // Responsive button methods - Updated for better 8-9 inch tablet support
  static EdgeInsets getResponsiveButtonPadding(BuildContext context) {
    if (isPhone(context)) {
      return EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h);
    } else if (isMediumTablet(context)) {
      return EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h);
    } else if (isLargeTablet(context)) {
      return EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h);
    } else {
      return EdgeInsets.symmetric(horizontal: 32.w, vertical: 20.h);
    }
  }

  // Responsive border radius methods - Updated for better 8-9 inch tablet support
  static double getResponsiveBorderRadius(BuildContext context, {
    double phoneRadius = 8,
    double mediumTabletRadius = 10, // New parameter for 8-9 inch tablets
    double largeTabletRadius = 12,
    double extraLargeTabletRadius = 16,
  }) {
    if (isPhone(context)) {
      return phoneRadius.r;
    } else if (isMediumTablet(context)) {
      return mediumTabletRadius.r;
    } else if (isLargeTablet(context)) {
      return largeTabletRadius.r;
    } else {
      return extraLargeTabletRadius.r;
    }
  }

  // New method to get optimal container width for 8-9 inch tablets
  static double getOptimalContainerWidth(BuildContext context) {
    double screenWidth = getScreenWidth(context);
    if (isPhone(context)) {
      return screenWidth * 0.9; // 90% of screen width
    } else if (isMediumTablet(context)) {
      return screenWidth * 0.85; // 85% of screen width to prevent overflow
    } else if (isLargeTablet(context)) {
      return screenWidth * 0.8; // 80% of screen width
    } else {
      return screenWidth * 0.75; // 75% of screen width
    }
  }

  // New method to get optimal horizontal padding for 8-9 inch tablets
  static EdgeInsets getOptimalHorizontalPadding(BuildContext context) {
    if (isPhone(context)) {
      return EdgeInsets.symmetric(horizontal: 16.w);
    } else if (isMediumTablet(context)) {
      return EdgeInsets.symmetric(horizontal: 24.w); // More padding for 8-9 inch tablets
    } else if (isLargeTablet(context)) {
      return EdgeInsets.symmetric(horizontal: 32.w);
    } else {
      return EdgeInsets.symmetric(horizontal: 40.w);
    }
  }

  // New method to check if content might overflow on current device
  static bool mightOverflow(BuildContext context, double contentWidth) {
    double screenWidth = getScreenWidth(context);
    double availableWidth = screenWidth - (getOptimalHorizontalPadding(context).left + getOptimalHorizontalPadding(context).right);
    return contentWidth > availableWidth;
  }
}
