import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/current_account.dart';

class AccountCard extends StatelessWidget {
  final CurrentAccount account;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  const AccountCard({
    super.key,
    required this.account,
    required this.onEdit,
    required this.onDelete,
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
        trailing: _buildBalance(),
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
      backgroundColor: _getAccountTypeColor(),
      child: Text(
        account.name.substring(0, 2).toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Expanded(
          child: Text(
            account.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: AppConstants.fontSizeLarge,
            ),
          ),
        ),
        if (!account.isActive) _buildInactiveChip(),
      ],
    );
  }

  Widget _buildInactiveChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: const Text(
        'Pasif',
        style: TextStyle(fontSize: AppConstants.fontSizeSmall),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppConstants.spacingXSmall),
        Text(
          account.accountTypeDisplayName,
          style: const TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            color: AppConstants.textSecondary,
          ),
        ),
        if (account.taxNumber != null) ...[
          const SizedBox(height: 2),
          Text(
            'VKN: ${account.taxNumber}',
            style: const TextStyle(
              fontSize: AppConstants.fontSizeSmall,
              color: AppConstants.textLight,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBalance() {
    final isDebt = account.balance > 0;
    final color = isDebt ? AppConstants.errorColor : AppConstants.successColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '₺${account.balance.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: AppConstants.fontSizeLarge,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXSmall),
        Text(
          account.balanceStatus,
          style: TextStyle(
            color: color,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }

  Color _getAccountTypeColor() {
    switch (account.accountType) {
      case AccountType.customer:
        return AppConstants.primaryColor;
      case AccountType.supplier:
        return AppConstants.successColor;
      case AccountType.other:
        return AppConstants.warningColor;
    }
  }
}
