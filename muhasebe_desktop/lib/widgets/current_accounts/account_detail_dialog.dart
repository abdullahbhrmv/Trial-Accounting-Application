import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/current_account.dart';

class AccountDetailDialog extends StatelessWidget {
  final CurrentAccount account;

  const AccountDetailDialog({
    super.key,
    required this.account,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 800),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfo(),
                    const SizedBox(height: 24),
                    _buildContactInfo(),
                    const SizedBox(height: 24),
                    _buildFinancialInfo(),
                    if (account.notes != null && account.notes!.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _buildNotes(),
                    ],
                    const SizedBox(height: 24),
                    _buildStatusInfo(),
                  ],
                ),
              ),
            ),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _getAccountTypeColor().withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: _getAccountTypeColor(),
            child: Text(
              account.name.substring(0, 2).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getAccountTypeColor(),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        account.accountTypeDisplayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!account.isActive) _buildInactiveChip(),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            tooltip: 'Kapat',
          ),
        ],
      ),
    );
  }

  Widget _buildInactiveChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Pasif',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'Temel Bilgiler',
      child: Column(
        children: [
          _buildInfoRow('Hesap Adı', account.name),
          if (account.taxNumber != null)
            _buildInfoRow('Vergi Numarası', account.taxNumber!),
          if (account.taxOffice != null)
            _buildInfoRow('Vergi Dairesi', account.taxOffice!),
          if (account.address != null)
            _buildInfoRow('Adres', account.address!),
          if (account.city != null)
            _buildInfoRow('Şehir', account.city!),
          if (account.country != null)
            _buildInfoRow('Ülke', account.country!),
          if (account.postalCode != null)
            _buildInfoRow('Posta Kodu', account.postalCode!),
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return _buildSection(
      title: 'İletişim Bilgileri',
      child: Column(
        children: [
          if (account.phone != null)
            _buildInfoRow('Telefon', account.phone!),
          if (account.email != null)
            _buildInfoRow('E-posta', account.email!),
          if (account.website != null)
            _buildInfoRow('Web Sitesi', account.website!),
        ],
      ),
    );
  }

  Widget _buildFinancialInfo() {
    final isDebt = account.balance > 0;
    final balanceColor = isDebt ? AppConstants.errorColor : AppConstants.successColor;

    return _buildSection(
      title: 'Finansal Bilgiler',
      child: Column(
        children: [
          _buildInfoRow(
            'Toplam Borç',
            '₺${account.totalDebt.toStringAsFixed(2)}',
            valueColor: AppConstants.errorColor,
          ),
          _buildInfoRow(
            'Toplam Ödenen',
            '₺${account.totalPaid.toStringAsFixed(2)}',
            valueColor: AppConstants.successColor,
          ),
          _buildInfoRow(
            'Bakiye',
            '₺${account.balance.toStringAsFixed(2)}',
            valueColor: balanceColor,
          ),
          _buildInfoRow(
            'Durum',
            account.balanceStatus,
            valueColor: balanceColor,
          ),
        ],
      ),
    );
  }

  Widget _buildNotes() {
    return _buildSection(
      title: 'Notlar',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          account.notes!,
          style: const TextStyle(
            fontSize: 14,
            color: AppConstants.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusInfo() {
    return _buildSection(
      title: 'Durum Bilgileri',
      child: Column(
        children: [
          _buildInfoRow(
            'Hesap Durumu',
            account.isActive ? 'Aktif' : 'Pasif',
            valueColor: account.isActive ? AppConstants.successColor : AppConstants.errorColor,
          ),
          if (account.createdAt != null)
            _buildInfoRow(
              'Oluşturulma Tarihi',
              _formatDate(account.createdAt!),
            ),
          if (account.updatedAt != null)
            _buildInfoRow(
              'Güncellenme Tarihi',
              _formatDate(account.updatedAt!),
            ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppConstants.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppConstants.textSecondary,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: valueColor ?? AppConstants.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Kapat'),
          ),
        ],
      ),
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}