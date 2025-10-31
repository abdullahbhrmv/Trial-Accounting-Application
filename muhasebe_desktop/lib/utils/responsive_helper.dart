import 'package:flutter/material.dart';

/// Responsive breakpoint değerleri
class ResponsiveBreakpoints {
  static const double mobile = 768;
  static const double tablet = 1024;
  static const double desktop = 1440;
}

/// Responsive yardımcı sınıfı
class ResponsiveHelper {
  final double width;

  ResponsiveHelper(this.width);

  bool get isMobile => width < ResponsiveBreakpoints.mobile;
  bool get isTablet => width >= ResponsiveBreakpoints.mobile && width < ResponsiveBreakpoints.tablet;
  bool get isDesktop => width >= ResponsiveBreakpoints.tablet;

  /// Grid için kolon sayısını döndürür
  int getGridColumns({
    required int mobile,
    required int tablet,
    required int desktop,
  }) {
    if (isMobile) return mobile;
    if (isTablet) return tablet;
    return desktop;
  }

  /// Responsive padding değeri döndürür
  double getPadding({
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    if (isMobile) return mobile;
    if (isTablet) return tablet;
    return desktop;
  }

  /// Responsive font boyutu döndürür
  double getFontSize({
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    if (isMobile) return mobile;
    if (isTablet) return tablet;
    return desktop;
  }
}

/// ResponsiveHelper'ı BuildContext üzerinden kolay erişim için extension
extension ResponsiveExtension on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper(MediaQuery.of(this).size.width);
}
