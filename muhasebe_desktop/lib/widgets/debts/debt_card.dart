import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/debt.dart';
import '../../utils/number_formatters.dart';

class DebtCard extends StatelessWidget {
  final Debt debt;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPayment;
  final VoidCallback? onTap;

  const DebtCard({
    super.key,
    required this.debt,
    required this.onEdit,
    required this.onDelete,
    required this.onPayment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLarge,
        vertical: AppConstants.spacingSmall,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: ListTile(
        leading: _buildAvatar(),
        title: _buildTitle(),
        subtitle: _buildSubtitle(),
        trailing: _buildAmountSection(),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingLarge,
          vertical: AppConstants.spacingSmall,
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      backgroundColor: _getStatusColor(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(height: 1),
          Text(
            debt.formattedDueDate.substring(0, 6), // Show only DD.MM part
            style: const TextStyle(
              color: Colors.white,
              fontSize: 7,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                debt.currentAccountName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppConstants.fontSizeLarge,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                debt.description,
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeMedium,
                  color: AppConstants.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        _buildStatusChip(),
      ],
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor().withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: _getStatusColor(), width: 1),
      ),
      child: Text(
        debt.statusDisplayName,
        style: TextStyle(
          fontSize: AppConstants.fontSizeSmall,
          color: _getStatusColor(),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppConstants.spacingXSmall),
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 16,
              color: debt.isOverdue ? AppConstants.errorColor : AppConstants.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              'Vade: ${debt.formattedDueDate}',
              style: TextStyle(
                fontSize: AppConstants.fontSizeMedium,
                color: debt.isOverdue ? AppConstants.errorColor : AppConstants.textSecondary,
                fontWeight: debt.isOverdue ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
        if (debt.formattedLastPaymentDate != null) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.payment,
                size: 16,
                color: AppConstants.successColor,
              ),
              const SizedBox(width: 4),
              Text(
                'Son Ödeme: ${debt.formattedLastPaymentDate}',
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeSmall,
                  color: AppConstants.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        if (debt.referenceNumber != null) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.receipt,
                size: 16,
                color: AppConstants.textLight,
              ),
              const SizedBox(width: 4),
              Text(
                'Ref: ${debt.referenceNumber}',
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeSmall,
                  color: AppConstants.textLight,
                ),
              ),
            ],
          ),
        ],
        if (debt.isOverdue) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.warning,
                size: 16,
                color: AppConstants.errorColor,
              ),
              const SizedBox(width: 4),
              Text(
                '${debt.daysUntilDue.abs()} gün gecikmiş',
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeSmall,
                  color: AppConstants.errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildAmountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '₺ ${formatAmountToString(debt.remainingAmount)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _getAmountColor(),
            fontSize: 15,
          ),
        ),
        Text(
          'Toplam: ₺ ${formatAmountToString(debt.amount)}',
          style: const TextStyle(
            color: AppConstants.textSecondary,
            fontSize: 9,
          ),
        ),
        if (debt.paidAmount > 0)
          Text(
            'Ödenen: ₺ ${formatAmountToString(debt.paidAmount)}',
            style: const TextStyle(
              color: AppConstants.successColor,
              fontSize: 9,
            ),
          ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (debt.status) {
      case DebtStatus.pending:
        return debt.isOverdue ? AppConstants.errorColor : AppConstants.warningColor;
      case DebtStatus.paid:
        return AppConstants.successColor;
    }
  }

  IconData _getStatusIcon() {
    switch (debt.status) {
      case DebtStatus.pending:
        return debt.isOverdue ? Icons.warning : Icons.pending;
      case DebtStatus.paid:
        return Icons.check_circle;
    }
  }

  Color _getAmountColor() {
    if (debt.status == DebtStatus.paid) {
      return AppConstants.successColor;
    } else if (debt.isOverdue) {
      return AppConstants.errorColor;
    } else {
      return AppConstants.warningColor;
    }
  }
}