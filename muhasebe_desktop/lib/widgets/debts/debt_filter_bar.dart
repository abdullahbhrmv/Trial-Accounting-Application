import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../models/debt.dart';
import '../../models/current_account.dart';
import '../../providers/current_account_provider.dart';

class DebtFilterBar extends StatefulWidget {
  final TextEditingController searchController;
  final DebtStatus? selectedStatus;
  final int? selectedAccountId;
  final VoidCallback onFilterApplied;
  final VoidCallback onFilterCleared;
  final Function(DebtStatus?) onStatusChanged;
  final Function(int?) onAccountChanged;

  const DebtFilterBar({
    super.key,
    required this.searchController,
    required this.selectedStatus,
    required this.selectedAccountId,
    required this.onFilterApplied,
    required this.onFilterCleared,
    required this.onStatusChanged,
    required this.onAccountChanged,
  });

  @override
  State<DebtFilterBar> createState() => _DebtFilterBarState();
}

class _DebtFilterBarState extends State<DebtFilterBar> {
  @override
  void initState() {
    super.initState();
    // Load accounts when the widget is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrentAccountProvider>().loadAccounts();
    });
  }

  bool get _hasActiveFilters =>
      widget.searchController.text.isNotEmpty ||
      widget.selectedStatus != null ||
      widget.selectedAccountId != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      child: Column(
        children: [
          _buildSearchRow(),
          const SizedBox(height: AppConstants.spacingSmall),
          _buildFilterChipsRow(),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(child: _buildSearchField()),
        const SizedBox(width: AppConstants.spacingSmall),
        _buildStatusFilter(),
        const SizedBox(width: AppConstants.spacingSmall),
        _buildAccountFilter(),
        const SizedBox(width: AppConstants.spacingSmall),
        if (_hasActiveFilters) _buildClearButton(),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: widget.searchController,
      decoration: InputDecoration(
        labelText: 'Ara...',
        prefixIcon: const Icon(Icons.search, color: AppConstants.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: const BorderSide(
            color: AppConstants.primaryColor,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingLarge,
          vertical: AppConstants.spacingMedium,
        ),
      ),
      onChanged: (value) => widget.onFilterApplied(),
    );
  }

  Widget _buildStatusFilter() {
    return PopupMenuButton<DebtStatus?>(
      icon: const Icon(Icons.filter_list, color: AppConstants.primaryColor),
      tooltip: 'Durum',
      onSelected: (status) {
        widget.onStatusChanged(status);
        widget.onFilterApplied();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: null, child: Text('Tüm Durumlar')),
        const PopupMenuItem(
          value: DebtStatus.pending,
          child: Text('Beklemede'),
        ),
        const PopupMenuItem(value: DebtStatus.paid, child: Text('Ödenmiş')),
      ],
    );
  }

  Widget _buildAccountFilter() {
    return Consumer<CurrentAccountProvider>(
      builder: (context, accountProvider, child) {
        final accounts = accountProvider.getActiveAccounts();

        return PopupMenuButton<int?>(
          icon: const Icon(
            Icons.account_balance,
            color: AppConstants.primaryColor,
          ),
          tooltip: 'Cari Hesap',
          onSelected: (accountId) {
            widget.onAccountChanged(accountId);
            widget.onFilterApplied();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: null, child: Text('Tüm Hesaplar')),
            // Real accounts from CurrentAccountProvider
            ...accounts.map((account) {
              return PopupMenuItem<int?>(
                value: account.id,
                child: Row(
                  children: [
                    Icon(
                      _getAccountTypeIcon(account.accountType),
                      size: 16,
                      color: AppConstants.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        account.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      account.accountTypeDisplayName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppConstants.textLight,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  IconData _getAccountTypeIcon(AccountType type) {
    switch (type) {
      case AccountType.customer:
        return Icons.person;
      case AccountType.supplier:
        return Icons.business;
      case AccountType.other:
        return Icons.account_balance_wallet;
    }
  }

  Widget _buildClearButton() {
    return IconButton(
      icon: const Icon(Icons.clear, color: AppConstants.errorColor),
      onPressed: widget.onFilterCleared,
      tooltip: 'Filtreyi Temizle',
    );
  }

  Widget _buildFilterChipsRow() {
    return Consumer<CurrentAccountProvider>(
      builder: (context, accountProvider, child) {
        String accountName = 'Hesap ${widget.selectedAccountId}';
        if (widget.selectedAccountId != null) {
          final account = accountProvider.getAccountById(
            widget.selectedAccountId!,
          );
          if (account != null) {
            accountName = account.name;
          }
        }

        return Row(
          children: [
            if (widget.selectedStatus != null)
              _buildFilterChip(
                label: _getStatusLabel(widget.selectedStatus!),
                onDeleted: () {
                  widget.onStatusChanged(null);
                  widget.onFilterApplied();
                },
              ),
            if (widget.selectedStatus != null &&
                widget.selectedAccountId != null)
              const SizedBox(width: AppConstants.spacingSmall),
            if (widget.selectedAccountId != null)
              _buildFilterChip(
                label: accountName,
                onDeleted: () {
                  widget.onAccountChanged(null);
                  widget.onFilterApplied();
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required VoidCallback onDeleted,
  }) {
    return Chip(
      label: Text(label),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close, size: 18),
      backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.1),
      deleteIconColor: AppConstants.primaryColor,
      labelStyle: const TextStyle(
        color: AppConstants.primaryColor,
        fontSize: AppConstants.fontSizeSmall,
      ),
    );
  }

  String _getStatusLabel(DebtStatus status) {
    switch (status) {
      case DebtStatus.pending:
        return 'Beklemede';
      case DebtStatus.paid:
        return 'Ödenmiş';
    }
  }
}
