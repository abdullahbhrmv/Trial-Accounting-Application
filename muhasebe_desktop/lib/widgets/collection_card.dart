import 'package:flutter/material.dart';
import '../models/collection.dart';
import '../constants/app_constants.dart';
import '../utils/payment_method_helper.dart';
import '../utils/responsive_helper.dart';

/// Collection kartı widget - Tek bir collection kaydını gösterir
/// Responsive tasarım ve clean code prensiplerine uygun
class CollectionCard extends StatelessWidget {
  final Collection collection;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const CollectionCard({
    super.key,
    required this.collection,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Card(
      margin: EdgeInsets.symmetric(
        vertical: AppConstants.spacingXSmall,
        horizontal: responsive.isMobile
            ? AppConstants.spacingSmall
            : AppConstants.spacingMedium,
      ),
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: responsive.isMobile
          ? _buildMobileLayout(context)
          : _buildDesktopLayout(context),
    );
  }

  /// Mobil düzen - kompakt görünüm
  Widget _buildMobileLayout(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildPaymentMethodIcon(),
                const SizedBox(width: AppConstants.spacingMedium),
                Expanded(child: _buildTitle(context)),
                _buildAmount(context, isMobile: true),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSmall),
            _buildDescription(context),
            const SizedBox(height: AppConstants.spacingXSmall),
            _buildMetadata(context),
          ],
        ),
      ),
    );
  }

  /// Desktop düzen - geniş görünüm
  Widget _buildDesktopLayout(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLarge,
        vertical: AppConstants.spacingSmall,
      ),
      leading: _buildPaymentMethodIcon(),
      title: _buildTitle(context),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppConstants.spacingXSmall),
          _buildDescription(context),
          const SizedBox(height: AppConstants.spacingXSmall),
          _buildMetadata(context),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildAmount(context, isMobile: false),
          if (collection.collectedByName != null) ...[
            const SizedBox(height: AppConstants.spacingXSmall),
            _buildCollector(context),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildPaymentMethodIcon() {
    return CircleAvatar(
      backgroundColor: PaymentMethodHelper.getColor(collection.paymentMethod)
          .withValues(alpha: 0.1),
      child: Icon(
        PaymentMethodHelper.getIcon(collection.paymentMethod),
        color: PaymentMethodHelper.getColor(collection.paymentMethod),
        size: AppConstants.iconSizeSmall,
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      collection.currentAccountName,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppConstants.textPrimary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      collection.description,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppConstants.textSecondary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMetadata(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.calendar_today,
          size: AppConstants.iconSizeXSmall,
          color: AppConstants.textLight,
        ),
        const SizedBox(width: AppConstants.spacingXSmall),
        Text(
          collection.formattedCollectionDate,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppConstants.textLight,
          ),
        ),
        const SizedBox(width: AppConstants.spacingSmall),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingSmall,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: PaymentMethodHelper.getColor(collection.paymentMethod)
                .withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusXSmall),
          ),
          child: Text(
            collection.paymentMethodDisplayName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PaymentMethodHelper.getColor(collection.paymentMethod),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmount(BuildContext context, {required bool isMobile}) {
    return Text(
      collection.formattedAmount,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: isMobile
            ? AppConstants.fontSizeLarge
            : AppConstants.fontSizeXLarge,
        color: AppConstants.successColor,
      ),
    );
  }

  Widget _buildCollector(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.person,
          size: AppConstants.iconSizeXSmall,
          color: AppConstants.textLight,
        ),
        const SizedBox(width: AppConstants.spacingXSmall),
        Text(
          collection.collectedByName!,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppConstants.textLight,
          ),
        ),
      ],
    );
  }
}

