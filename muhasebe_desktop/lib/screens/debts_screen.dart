import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/debt_provider.dart';
import '../models/debt.dart';
import '../widgets/debts/debt_card.dart';
import '../widgets/debts/debt_form_dialog.dart';
import '../widgets/debts/debt_filter_bar.dart';
import '../widgets/debts/debt_summary_card.dart';
import '../widgets/debts/debt_detail_dialog.dart';
import '../widgets/debts/debt_payment_dialog.dart';
import '../constants/app_constants.dart';
import '../utils/responsive_helper.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final TextEditingController _searchController = TextEditingController();
  DebtStatus? _selectedStatus;
  int? _selectedAccountId;
  bool _sortAscending = false;

  @override
  void initState() {
    super.initState();
    _loadDebts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDebts() async {
    await context.read<DebtProvider>().loadDebts();
    await context.read<DebtProvider>().loadSummary();
  }

  void _applyFilter() {
    context.read<DebtProvider>().filterDebts(
      _searchController.text,
      status: _selectedStatus,
      currentAccountId: _selectedAccountId,
    );
  }

  void _clearFilter() {
    setState(() {
      _searchController.clear();
      _selectedStatus = null;
      _selectedAccountId = null;
    });
    context.read<DebtProvider>().clearFilter();
  }

  void _showAddDebtDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          DebtFormDialog(onSave: (debt) => _handleDebtCreation(debt)),
    );
  }

  Future<void> _handleDebtCreation(Debt debt) async {
    try {
      await context.read<DebtProvider>().createDebt(debt);
      if (mounted) {
        _showSuccessSnackBar('Borç başarıyla eklendi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  void _showEditDebtDialog(Debt debt) {
    showDialog(
      context: context,
      builder: (context) => DebtFormDialog(
        debt: debt,
        onSave: (updatedDebt) => _handleDebtUpdate(updatedDebt),
      ),
    );
  }

  Future<void> _handleDebtUpdate(Debt debt) async {
    try {
      await context.read<DebtProvider>().updateDebt(debt);
      if (mounted) {
        _showSuccessSnackBar('Borç başarıyla güncellendi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  Future<void> _deleteDebt(Debt debt) async {
    final confirmed = await _showDeleteConfirmationDialog(debt);
    if (!confirmed || !mounted) return;

    try {
      await context.read<DebtProvider>().deleteDebt(debt.id!);
      if (mounted) {
        _showSuccessSnackBar('Borç başarıyla silindi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  Future<bool> _showDeleteConfirmationDialog(Debt debt) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text(
          '${debt.currentAccountName} - ${debt.formattedAmount} borcunu silmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.errorColor,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showPaymentDialog(Debt debt) {
    showDialog(
      context: context,
      builder: (context) => DebtPaymentDialog(
        debt: debt,
        onSave: (payment) => _handlePayment(debt.id!, payment),
      ),
    );
  }

  Future<void> _handlePayment(int debtId, DebtPayment payment) async {
    try {
      await context.read<DebtProvider>().addDebtPayment(debtId, payment);
      if (mounted) {
        _showSuccessSnackBar('Ödeme başarıyla eklendi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsive = ResponsiveHelper(constraints.maxWidth);

        return Scaffold(
          appBar: _buildAppBar(),
          body: Consumer<DebtProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return _buildLoadingState();
              }

              return Column(
                children: [
                  _buildSummarySection(provider, responsive),
                  _buildFilterSection(),
                  if (provider.error != null) _buildErrorMessage(provider),
                  _buildDebtCountInfo(provider),
                  Expanded(child: _buildDebtsList(provider)),
                ],
              );
            },
          ),
          floatingActionButton: _buildFloatingActionButton(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Borçlar'),
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              _sortAscending = !_sortAscending;
            });
            context.read<DebtProvider>().sortBy(
              value,
              ascending: _sortAscending,
            );
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'createdAt',
              child: Text('Oluşturulma Tarihi'),
            ),
            const PopupMenuItem(value: 'dueDate', child: Text('Vade Tarihi')),
            const PopupMenuItem(value: 'amount', child: Text('Tutar')),
            const PopupMenuItem(
              value: 'remainingAmount',
              child: Text('Kalan Tutar'),
            ),
            const PopupMenuItem(
              value: 'currentAccountName',
              child: Text('Cari Hesap'),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadDebts,
          tooltip: 'Yenile',
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryColor),
      ),
    );
  }

  Widget _buildSummarySection(
    DebtProvider provider,
    ResponsiveHelper responsive,
  ) {
    if (provider.summary == null) return const SizedBox.shrink();

    final summary = provider.summary!;

    // Parse string values to double
    final totalAmount = double.tryParse(summary['total_amount']?.toString() ?? '0') ?? 0.0;
    final totalPaidAmount = double.tryParse(summary['total_paid_amount']?.toString() ?? '0') ?? 0.0;
    final totalRemainingAmount = double.tryParse(summary['total_remaining_amount']?.toString() ?? '0') ?? 0.0;

    final summaryCards = [
      DebtSummaryCard(
        title: 'Toplam Borç',
        amount: totalAmount,
        icon: Icons.trending_up,
        color: AppConstants.errorColor,
      ),
      DebtSummaryCard(
        title: 'Ödenen',
        amount: totalPaidAmount,
        icon: Icons.trending_down,
        color: AppConstants.successColor,
      ),
      DebtSummaryCard(
        title: 'Kalan',
        amount: totalRemainingAmount,
        icon: Icons.account_balance_wallet,
        color: AppConstants.warningColor,
      ),
    ];

    return Container(
      margin: EdgeInsets.all(
        responsive.isMobile
            ? AppConstants.spacingMedium
            : AppConstants.spacingLarge,
      ),
      child: responsive.isMobile
          ? Column(
              children: [
                for (var card in summaryCards) ...[
                  card,
                  const SizedBox(height: AppConstants.spacingMedium),
                ],
              ],
            )
          : Row(
              children: [
                for (var i = 0; i < summaryCards.length; i++) ...[
                  Expanded(child: summaryCards[i]),
                  if (i < summaryCards.length - 1)
                    const SizedBox(width: AppConstants.spacingMedium),
                ],
              ],
            ),
    );
  }

  Widget _buildFilterSection() {
    return DebtFilterBar(
      searchController: _searchController,
      selectedStatus: _selectedStatus,
      selectedAccountId: _selectedAccountId,
      onFilterApplied: _applyFilter,
      onFilterCleared: _clearFilter,
      onStatusChanged: (status) => setState(() => _selectedStatus = status),
      onAccountChanged: (accountId) =>
          setState(() => _selectedAccountId = accountId),
    );
  }

  Widget _buildErrorMessage(DebtProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      margin: const EdgeInsets.all(AppConstants.spacingLarge),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppConstants.errorColor.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: AppConstants.errorColor),
          const SizedBox(width: AppConstants.spacingSmall),
          Expanded(
            child: Text(
              provider.error!,
              style: const TextStyle(color: AppConstants.errorColor),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppConstants.errorColor),
            onPressed: () => provider.clearError(),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtCountInfo(DebtProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLarge,
        vertical: AppConstants.spacingSmall,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${provider.filteredDebts.length} borç',
            style: const TextStyle(
              fontSize: AppConstants.fontSizeMedium,
              color: AppConstants.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtsList(DebtProvider provider) {
    if (provider.filteredDebts.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      itemCount: provider.filteredDebts.length,
      itemBuilder: (context, index) {
        final debt = provider.filteredDebts[index];
        return DebtCard(
          debt: debt,
          onEdit: () => _showEditDebtDialog(debt),
          onDelete: () => _deleteDebt(debt),
          onPayment: () => _showPaymentDialog(debt),
          onTap: () => _showDebtDetailDialog(debt),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: AppConstants.iconSizeXXLarge,
            color: AppConstants.textLight,
          ),
          SizedBox(height: AppConstants.spacingLarge),
          Text(
            'Borç bulunamadı',
            style: TextStyle(
              fontSize: AppConstants.fontSizeXLarge,
              color: AppConstants.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: AppConstants.spacingSmall),
          Text(
            'Yeni bir borç eklemek için + butonuna tıklayın',
            style: TextStyle(
              fontSize: AppConstants.fontSizeMedium,
              color: AppConstants.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _showAddDebtDialog,
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add),
    );
  }

  void _showDebtDetailDialog(Debt debt) {
    showDialog(
      context: context,
      builder: (context) => DebtDetailDialog(
        debt: debt,
        onEdit: (updatedDebt) => _handleDebtUpdate(updatedDebt),
        onPayment: (debtId, payment) => _handlePayment(debtId, payment),
        onDelete: (debtToDelete) => _deleteDebt(debtToDelete),
      ),
    );
  }
}
