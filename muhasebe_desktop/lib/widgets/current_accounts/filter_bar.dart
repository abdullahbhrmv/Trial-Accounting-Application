import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/current_account.dart';

class FilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final AccountType? selectedAccountType;
  final bool? selectedStatus;
  final VoidCallback onFilterApplied;
  final VoidCallback onFilterCleared;
  final Function(AccountType?) onAccountTypeChanged;
  final Function(bool?) onStatusChanged;

  const FilterBar({
    super.key,
    required this.searchController,
    required this.selectedAccountType,
    required this.selectedStatus,
    required this.onFilterApplied,
    required this.onFilterCleared,
    required this.onAccountTypeChanged,
    required this.onStatusChanged,
  });

  bool get _hasActiveFilters =>
      searchController.text.isNotEmpty ||
      selectedAccountType != null ||
      selectedStatus != null;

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
        _buildAccountTypeFilter(),
        const SizedBox(width: AppConstants.spacingSmall),
        _buildStatusFilter(),
        const SizedBox(width: AppConstants.spacingSmall),
        if (_hasActiveFilters) _buildClearButton(),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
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
          borderSide: const BorderSide(color: AppConstants.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingLarge,
          vertical: AppConstants.spacingMedium,
        ),
      ),
      onChanged: (value) => onFilterApplied(),
    );
  }

  Widget _buildAccountTypeFilter() {
    return PopupMenuButton<AccountType?>(
      icon: const Icon(Icons.filter_list, color: AppConstants.primaryColor),
      tooltip: 'Hesap Türü',
      onSelected: (type) {
        onAccountTypeChanged(type);
        onFilterApplied();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: null,
          child: Text('Tüm Türler'),
        ),
        const PopupMenuItem(
          value: AccountType.customer,
          child: Text('Müşteri'),
        ),
        const PopupMenuItem(
          value: AccountType.supplier,
          child: Text('Tedarikçi'),
        ),
        const PopupMenuItem(
          value: AccountType.other,
          child: Text('Diğer'),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return PopupMenuButton<bool?>(
      icon: const Icon(Icons.toggle_on, color: AppConstants.primaryColor),
      tooltip: 'Durum',
      onSelected: (status) {
        onStatusChanged(status);
        onFilterApplied();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: null,
          child: Text('Tüm Durumlar'),
        ),
        const PopupMenuItem(
          value: true,
          child: Text('Aktif'),
        ),
        const PopupMenuItem(
          value: false,
          child: Text('Pasif'),
        ),
      ],
    );
  }

  Widget _buildClearButton() {
    return IconButton(
      icon: const Icon(Icons.clear, color: AppConstants.errorColor),
      onPressed: onFilterCleared,
      tooltip: 'Filtreyi Temizle',
    );
  }

  Widget _buildFilterChipsRow() {
    return Row(
      children: [
        if (selectedAccountType != null)
          _buildFilterChip(
            label: _getAccountTypeName(selectedAccountType!),
            onDeleted: () {
              onAccountTypeChanged(null);
              onFilterApplied();
            },
          ),
        if (selectedAccountType != null && selectedStatus != null)
          const SizedBox(width: AppConstants.spacingSmall),
        if (selectedStatus != null)
          _buildFilterChip(
            label: selectedStatus! ? 'Aktif' : 'Pasif',
            onDeleted: () {
              onStatusChanged(null);
              onFilterApplied();
            },
          ),
      ],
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

  String _getAccountTypeName(AccountType type) {
    switch (type) {
      case AccountType.customer:
        return 'Müşteri';
      case AccountType.supplier:
        return 'Tedarikçi';
      case AccountType.other:
        return 'Diğer';
    }
  }
}
