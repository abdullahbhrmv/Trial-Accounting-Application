import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/current_account.dart';
import 'dashboard_widgets.dart';

class RecentAccountsCard extends StatelessWidget {
  final List<CurrentAccount> accounts;

  const RecentAccountsCard({
    super.key,
    required this.accounts,
  });

  @override
  Widget build(BuildContext context) {
    final sortedAccounts = _getSortedAccounts();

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
          _buildTitle(),
          const SizedBox(height: AppConstants.spacingXLarge),
          SizedBox(
            height: 400,
            child: sortedAccounts.isEmpty
                ? const EmptyState(
                    icon: Icons.inbox,
                    title: 'Henüz hesap eklenmemiş',
                    subtitle: 'İlk cari hesabınızı eklemek için "Cari Hesaplar" menüsünü kullanın',
                  )
                : _buildAccountsList(sortedAccounts),
          ),
        ],
      ),
    );
  }

  List<CurrentAccount> _getSortedAccounts() {
    return accounts
        .where((a) => a.createdAt != null)
        .toList()
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
  }

  Widget _buildTitle() {
    return const Text(
      'Son Eklenen Hesaplar',
      style: TextStyle(
        fontSize: AppConstants.fontSizeXXLarge,
        fontWeight: FontWeight.bold,
        color: AppConstants.textPrimary,
      ),
    );
  }

  Widget _buildAccountsList(List<CurrentAccount> sortedAccounts) {
    final displayCount = sortedAccounts.length > 5 ? 5 : sortedAccounts.length;

    return ListView.builder(
      itemCount: displayCount,
      itemBuilder: (context, index) {
        return _AccountListItem(account: sortedAccounts[index]);
      },
    );
  }
}

class _AccountListItem extends StatelessWidget {
  final CurrentAccount account;

  const _AccountListItem({required this.account});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: AppConstants.spacingMedium),
          Expanded(child: _buildAccountInfo()),
          _buildBalance(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Center(
        child: Text(
          account.name.substring(0, 2).toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: AppConstants.fontSizeMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildAccountInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          account.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          account.accountTypeDisplayName,
          style: const TextStyle(
            fontSize: AppConstants.fontSizeSmall,
            color: AppConstants.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBalance() {
    final isDebt = account.balance > 0;
    final color = isDebt ? AppConstants.errorColor : AppConstants.successColor;
    final status = isDebt ? 'Borçlu' : 'Alacaklı';

    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '₺${account.balance.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: AppConstants.fontSizeMedium,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: AppConstants.fontSizeSmall,
            ),
          ),
        ],
      ),
    );
  }
}
