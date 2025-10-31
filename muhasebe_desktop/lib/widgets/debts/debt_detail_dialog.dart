import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/debt.dart';
import 'debt_form_dialog.dart';
import 'debt_payment_dialog.dart';

class DebtDetailDialog extends StatelessWidget {
  static const double _dialogWidth = 600;
  static const double _dialogMaxHeight = 800;
  static const double _borderRadius = 16;
  static const double _spacing = 24;
  static const double _avatarRadius = 30;
  static const double _labelWidth = 120;

  final Debt debt;
  final Function(Debt)? onEdit;
  final Function(int, DebtPayment)? onPayment;
  final Function(Debt)? onDelete;

  const DebtDetailDialog({
    super.key,
    required this.debt,
    this.onEdit,
    this.onPayment,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Container(
        width: _dialogWidth,
        constraints: const BoxConstraints(maxHeight: _dialogMaxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(_spacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfo(),
                    const SizedBox(height: _spacing),
                    _buildFinancialInfo(),
                    if (_hasPayments) ...[
                      const SizedBox(height: _spacing),
                      _buildPaymentsSection(),
                    ],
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

  bool get _hasPayments => debt.payments != null && debt.payments!.isNotEmpty;

  bool get _canModifyDebt => debt.status != DebtStatus.paid;

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(_spacing),
      decoration: BoxDecoration(
        color: _getStatusColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(_borderRadius),
          topRight: Radius.circular(_borderRadius),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: _avatarRadius,
            backgroundColor: _getStatusColor(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(), color: Colors.white, size: 20),
                const SizedBox(height: 2),
                Text(
                  debt.formattedDueDate.substring(0, 5), // Only DD.MM
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.currentAccountName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  debt.description,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppConstants.textSecondary,
                  ),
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

  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'Temel Bilgiler',
      child: Column(
        children: [
          _buildInfoRow('Cari Hesap', debt.currentAccountName),
          if (debt.referenceNumber != null)
            _buildInfoRow('Referans No', debt.referenceNumber!),
          _buildInfoRow('Durum', debt.statusDisplayName),
          _buildInfoRow('Vade Tarihi', debt.formattedDueDate),
          _buildInfoRow('Oluşturulma', _formatDate(debt.createdAt)),
          if (debt.updatedAt != debt.createdAt)
            _buildInfoRow('Güncellenme', _formatDate(debt.updatedAt)),
        ],
      ),
    );
  }

  Widget _buildFinancialInfo() {
    return _buildSection(
      title: 'Finansal Bilgiler',
      child: Column(
        children: [
          _buildInfoRow('Borç Tutarı', debt.formattedAmount),
          _buildInfoRow('Ödenen Tutar', debt.formattedPaidAmount),
          _buildInfoRow(
            'Kalan Tutar',
            debt.formattedRemainingAmount,
            valueColor: _getAmountColor(),
          ),
          _buildInfoRow(
            'Durum',
            debt.statusDisplayName,
            valueColor: _getStatusColor(),
          ),
          if (debt.isOverdue) ...[
            _buildInfoRow(
              'Gecikme',
              '${debt.daysUntilDue.abs()} gün',
              valueColor: AppConstants.errorColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentsSection() {
    return _buildSection(
      title: 'Ödeme Geçmişi',
      child: Column(
        children: debt.payments!
            .map((payment) => _buildPaymentCard(payment))
            .toList(),
      ),
    );
  }

  Widget _buildPaymentCard(DebtPayment payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                payment.formattedPaymentDate,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimary,
                ),
              ),
              Text(
                payment.formattedAmount,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            payment.paymentMethodDisplayName,
            style: const TextStyle(
              fontSize: 14,
              color: AppConstants.textSecondary,
            ),
          ),
          if (payment.description != null) ...[
            const SizedBox(height: 8),
            Text(
              payment.description!,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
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
            width: _labelWidth,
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
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(_borderRadius),
          bottomRight: Radius.circular(_borderRadius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_buildDeleteButton(context), _buildActionButtons(context)],
      ),
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    if (onDelete != null && _canModifyDebt) {
      return TextButton.icon(
        onPressed: () => _showDeleteConfirmation(context),
        style: TextButton.styleFrom(
          foregroundColor: AppConstants.errorColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        icon: const Icon(Icons.delete),
        label: const Text('Sil'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        if (onEdit != null && _canModifyDebt) ...[
          TextButton.icon(
            onPressed: () => _showEditDialog(context),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.infoColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            icon: const Icon(Icons.edit),
            label: const Text('Düzenle'),
          ),
          const SizedBox(width: 8),
        ],
        if (onPayment != null && _canModifyDebt) ...[
          ElevatedButton.icon(
            onPressed: () => _showPaymentDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.successColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.payment),
            label: const Text('Ödeme Yap'),
          ),
          const SizedBox(width: 8),
        ],
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: AppConstants.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Kapat'),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (debt.status) {
      case DebtStatus.pending:
        return debt.isOverdue
            ? AppConstants.errorColor
            : AppConstants.warningColor;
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showEditDialog(BuildContext context) {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (context) => DebtFormDialog(
        debt: debt,
        onSave: (updatedDebt) => onEdit!(updatedDebt),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context) {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (context) => DebtPaymentDialog(
        debt: debt,
        onSave: (payment) => onPayment!(debt.id!, payment),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text(
          '${debt.currentAccountName} - ${debt.formattedAmount} borcunu silmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Close the detail dialog too
              onDelete!(debt);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.errorColor,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
