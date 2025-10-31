import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/current_account_provider.dart';
import '../models/current_account.dart';
import '../widgets/account_form_dialog.dart';
import '../widgets/current_accounts/account_card.dart';
import '../widgets/current_accounts/account_detail_dialog.dart';
import '../widgets/current_accounts/filter_bar.dart';
import '../constants/app_constants.dart';

class CurrentAccountsScreen extends StatefulWidget {
  const CurrentAccountsScreen({super.key});

  @override
  State<CurrentAccountsScreen> createState() => _CurrentAccountsScreenState();
}

class _CurrentAccountsScreenState extends State<CurrentAccountsScreen> {
  final TextEditingController _searchController = TextEditingController();
  AccountType? _selectedAccountType;
  bool? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    await context.read<CurrentAccountProvider>().loadAccounts();
  }

  void _applyFilter() {
    context.read<CurrentAccountProvider>().filterAccounts(
          _searchController.text,
          accountType: _selectedAccountType,
          isActive: _selectedStatus,
        );
  }

  void _clearFilter() {
    setState(() {
      _searchController.clear();
      _selectedAccountType = null;
      _selectedStatus = null;
    });
    context.read<CurrentAccountProvider>().clearFilter();
  }

  void _showAddAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AccountFormDialog(
        onSave: (account) => _handleAccountCreation(account),
      ),
    );
  }

  Future<void> _handleAccountCreation(CurrentAccount account) async {
    try {
      await context.read<CurrentAccountProvider>().createAccount(account);
      if (mounted) {
        Navigator.of(context).pop();
        _showSuccessSnackBar('Hesap başarıyla eklendi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  void _showEditAccountDialog(CurrentAccount account) {
    showDialog(
      context: context,
      builder: (context) => AccountFormDialog(
        account: account,
        onSave: (updatedAccount) => _handleAccountUpdate(updatedAccount),
      ),
    );
  }

  Future<void> _handleAccountUpdate(CurrentAccount account) async {
    try {
      await context.read<CurrentAccountProvider>().updateAccount(account);
      if (mounted) {
        Navigator.of(context).pop();
        _showSuccessSnackBar('Hesap başarıyla güncellendi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  void _showAccountDetailDialog(CurrentAccount account) {
    showDialog(
      context: context,
      builder: (context) => AccountDetailDialog(account: account),
    );
  }

  Future<void> _deleteAccount(CurrentAccount account) async {
    final confirmed = await _showDeleteConfirmationDialog(account);
    if (!confirmed || !mounted) return;

    try {
      await context.read<CurrentAccountProvider>().deleteAccount(account.id!);
      if (mounted) {
        _showSuccessSnackBar('Hesap başarıyla silindi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Hata: ${e.toString()}');
      }
    }
  }

  Future<bool> _showDeleteConfirmationDialog(CurrentAccount account) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text(
          '${account.name} hesabını silmek istediğinizden emin misiniz?',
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
    return Scaffold(
      appBar: _buildAppBar(),
      body: Consumer<CurrentAccountProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildLoadingState();
          }

          return Column(
            children: [
              _buildFilterSection(),
              if (provider.error != null) _buildErrorMessage(provider),
              _buildAccountCountInfo(provider),
              Expanded(child: _buildAccountsList(provider)),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Cari Hesaplar'),
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadAccounts,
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

  Widget _buildFilterSection() {
    return FilterBar(
      searchController: _searchController,
      selectedAccountType: _selectedAccountType,
      selectedStatus: _selectedStatus,
      onFilterApplied: _applyFilter,
      onFilterCleared: _clearFilter,
      onAccountTypeChanged: (type) => setState(() => _selectedAccountType = type),
      onStatusChanged: (status) => setState(() => _selectedStatus = status),
    );
  }

  Widget _buildErrorMessage(CurrentAccountProvider provider) {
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

  Widget _buildAccountCountInfo(CurrentAccountProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLarge,
        vertical: AppConstants.spacingSmall,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${provider.filteredAccounts.length} hesap',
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

  Widget _buildAccountsList(CurrentAccountProvider provider) {
    if (provider.filteredAccounts.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      itemCount: provider.filteredAccounts.length,
      itemBuilder: (context, index) {
        final account = provider.filteredAccounts[index];
        return AccountCard(
          account: account,
          onEdit: () => _showEditAccountDialog(account),
          onDelete: () => _deleteAccount(account),
          onTap: () => _showAccountDetailDialog(account),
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
            Icons.account_balance,
            size: AppConstants.iconSizeXXLarge,
            color: AppConstants.textLight,
          ),
          SizedBox(height: AppConstants.spacingLarge),
          Text(
            'Hesap bulunamadı',
            style: TextStyle(
              fontSize: AppConstants.fontSizeXLarge,
              color: AppConstants.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: AppConstants.spacingSmall),
          Text(
            'Yeni bir hesap eklemek için + butonuna tıklayın',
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
      onPressed: _showAddAccountDialog,
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add),
    );
  }
}
