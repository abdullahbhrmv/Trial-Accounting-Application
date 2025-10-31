import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

class WelcomeHeader extends StatelessWidget {
  final String username;
  final bool isMobile;

  const WelcomeHeader({
    super.key,
    required this.username,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? AppConstants.spacingLarge : AppConstants.spacingXXLarge),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        boxShadow: [AppConstants.primaryShadow(0.3)],
      ),
      child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildIcon(isMobile: true),
        SizedBox(height: isMobile ? AppConstants.spacingMedium : AppConstants.spacingXLarge),
        _buildText(isMobile: true),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        _buildIcon(isMobile: false),
        const SizedBox(width: AppConstants.spacingXLarge),
        Expanded(child: _buildText(isMobile: false)),
      ],
    );
  }

  Widget _buildIcon({required bool isMobile}) {
    final size = isMobile ? AppConstants.iconSizeXLarge : 60.0;
    final iconSize = isMobile ? AppConstants.iconSizeMedium : AppConstants.iconSizeLarge;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Icon(
        Icons.waving_hand,
        color: Colors.white,
        size: iconSize,
      ),
    );
  }

  Widget _buildText({required bool isMobile}) {
    final titleSize = isMobile ? AppConstants.fontSizeXLarge : AppConstants.fontSizeTitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hoş geldiniz, $username!',
          style: TextStyle(
            color: Colors.white,
            fontSize: titleSize,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Muhasebe Yönetim Paneline Hoş Geldiniz',
          style: TextStyle(
            color: AppConstants.lightBlue,
            fontSize: AppConstants.fontSizeMedium,
          ),
        ),
      ],
    );
  }
}
