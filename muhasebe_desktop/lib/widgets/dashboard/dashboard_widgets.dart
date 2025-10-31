import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// Özet Kartı Widget
class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXXLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        boxShadow: [AppConstants.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(),
          const SizedBox(height: AppConstants.spacingLarge),
          _buildTitle(),
          const SizedBox(height: AppConstants.spacingSmall),
          _buildValue(),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            _buildSubtitle(),
          ],
        ],
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: AppConstants.iconSizeXLarge,
      height: AppConstants.iconSizeXLarge,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Icon(icon, color: color, size: AppConstants.iconSizeMedium),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: const TextStyle(
        fontSize: AppConstants.fontSizeSmall,
        color: AppConstants.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildValue() {
    return Text(
      value,
      style: TextStyle(
        fontSize: AppConstants.fontSizeTitle,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildSubtitle() {
    return Text(
      subtitle!,
      style: const TextStyle(
        fontSize: AppConstants.fontSizeSmall,
        color: AppConstants.textLight,
        fontWeight: FontWeight.w400,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Hızlı Erişim Butonu Widget
class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(),
            const SizedBox(height: AppConstants.spacingMedium),
            _buildLabel(),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: AppConstants.iconSizeXLarge,
      height: AppConstants.iconSizeXLarge,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Icon(icon, color: Colors.white, size: AppConstants.iconSizeMedium),
    );
  }

  Widget _buildLabel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingSmall),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color,
          fontSize: AppConstants.fontSizeSmall,
        ),
      ),
    );
  }
}

/// Grafik Öğesi Widget
class ChartItem extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;

  const ChartItem({
    super.key,
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (value / total * 100).toStringAsFixed(1) : '0.0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(percentage),
        const SizedBox(height: AppConstants.spacingSmall),
        _buildProgressBar(),
      ],
    );
  }

  Widget _buildHeader(String percentage) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimary,
              fontSize: AppConstants.fontSizeMedium,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppConstants.spacingSmall),
        Text(
          '$value ($percentage%)',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECEF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: total > 0 ? value / total : 0,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

/// Boş Durum Widget
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isMobile;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = isMobile ? AppConstants.iconSizeXLarge : AppConstants.iconSizeXXLarge;
    final titleSize = isMobile ? AppConstants.fontSizeLarge : AppConstants.fontSizeXLarge;
    final subtitleSize = isMobile ? AppConstants.fontSizeSmall : AppConstants.fontSizeMedium;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize, color: AppConstants.textLight),
          SizedBox(height: isMobile ? AppConstants.spacingMedium : AppConstants.spacingLarge),
          Text(
            title,
            style: TextStyle(
              fontSize: titleSize,
              color: AppConstants.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: isMobile ? 6 : AppConstants.spacingSmall),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: subtitleSize,
                color: AppConstants.textLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
