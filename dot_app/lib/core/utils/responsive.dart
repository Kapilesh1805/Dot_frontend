import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;
  
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;
  
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;
  
  static bool isSmallScreen(BuildContext context) =>
      MediaQuery.of(context).size.width < 800;
  
  static bool isLargeScreen(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;
  
  static double getWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;
  
  static double getHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
  
  static double responsiveFontSize(
    BuildContext context, {
    required double mobileSize,
    double? tabletSize,
    double? desktopSize,
  }) {
    double screenWidth = getWidth(context);
    
    if (screenWidth < 600) {
      return mobileSize;
    } else if (screenWidth < 1200) {
      return tabletSize ?? mobileSize * 1.2;
    } else {
      return desktopSize ?? mobileSize * 1.4;
    }
  }
  
  static double responsivePadding(
    BuildContext context, {
    required double mobilePadding,
    double? tabletPadding,
    double? desktopPadding,
  }) {
    double screenWidth = getWidth(context);
    
    if (screenWidth < 600) {
      return mobilePadding;
    } else if (screenWidth < 1200) {
      return tabletPadding ?? mobilePadding * 1.5;
    } else {
      return desktopPadding ?? mobilePadding * 2;
    }
  }
}
