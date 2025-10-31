import 'package:flutter/material.dart';

/// Uygulama genelinde kullanılan sabit değerler
class AppConstants {
  // Renkler
  static const Color primaryColor = Color(0xFF3498DB);
  static const Color secondaryColor = Color(0xFF2980B9);
  static const Color backgroundColor = Color(0xFFF5F6FA);
  static const Color darkBackground = Color(0xFF2C3E50);
  static const Color darkerBackground = Color(0xFF34495E);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFBDC3C7);
  static const Color successColor = Color(0xFF27AE60);
  static const Color errorColor = Color(0xFFE74C3C);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color infoColor = Color(0xFF17A2B8);
  static const Color lightBlue = Color(0xFFE3F2FD);

  // Border Radius
  static const double borderRadiusXSmall = 4.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;

  // Padding & Spacing
  static const double spacingXSmall = 4.0;
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 12.0;
  static const double spacingLarge = 16.0;
  static const double spacingXLarge = 20.0;
  static const double spacingXXLarge = 24.0;
  static const double spacingXXXLarge = 32.0;

  // Icon Sizes
  static const double iconSizeXSmall = 16.0;
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 30.0;
  static const double iconSizeXLarge = 48.0;
  static const double iconSizeXXLarge = 64.0;

  // Font Sizes
  static const double fontSizeXSmall = 10.0;
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeLarge = 16.0;
  static const double fontSizeXLarge = 18.0;
  static const double fontSizeXXLarge = 20.0;
  static const double fontSizeTitle = 24.0;

  // Animation Duration
  static const Duration animationDuration = Duration(milliseconds: 300);

  // App Info
  static const String appName = 'Muhasebe Sistemi';
  static const String appVersion = 'v1.0';

  // Grid Aspect Ratios
  static const double cardAspectRatioMobile = 1.5;
  static const double cardAspectRatioTablet = 1.2;
  static const double cardAspectRatioDesktop = 1.2;
  static const double quickActionAspectRatioMobile = 1.2;
  static const double quickActionAspectRatioTablet = 1.0;
  static const double quickActionAspectRatioDesktop = 1.0;

  // Sidebar
  static const double sidebarWidthExpanded = 280.0;
  static const double sidebarWidthCollapsed = 80.0;

  // Card
  static const double cardElevation = 2.0;

  // Shadow
  static BoxShadow get defaultShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.1),
        blurRadius: 10,
        offset: const Offset(0, 4),
      );

  static BoxShadow primaryShadow(double opacity) => BoxShadow(
        color: primaryColor.withValues(alpha: opacity),
        blurRadius: 15,
        offset: const Offset(0, 8),
      );
}
