import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/current_account_provider.dart';
import '../providers/debt_provider.dart';
import '../providers/collection_provider.dart';
import '../models/current_account.dart';
import '../models/debt.dart';
import '../utils/responsive_helper.dart';
import '../utils/number_formatters.dart';
import '../constants/app_constants.dart';
import '../widgets/dashboard/sidebar.dart';
import '../widgets/dashboard/mobile_drawer.dart';
import '../widgets/dashboard/welcome_header.dart';
import '../widgets/dashboard/dashboard_widgets.dart';
import '../widgets/dashboard/recent_accounts_card.dart';
import '../widgets/dashboard/account_type_chart_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final accountProvider = context.read<CurrentAccountProvider>();
    final debtProvider = context.read<DebtProvider>();
    final tahsilatProvider = context.read<CollectionProvider>();

    try {
      await Future.wait([
        accountProvider.loadAccounts(),
        accountProvider.loadSummary(),
        debtProvider.loadDebts(),
        debtProvider.loadSummary(),
        tahsilatProvider.loadCollections(),
      ]);
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Veriler yüklenirken hata: ${e.toString()}');
      }
    }
  }

  void _handleMenuItemSelected(int index) {
    setState(() => _selectedIndex = index);

    // Navigate based on selected menu item
    switch (index) {
      case 1: // Cari Hesaplar
        Navigator.pushNamed(context, '/current-accounts');
        break;
      case 2: // Borçlar
        Navigator.pushNamed(context, '/debts');
        break;
      case 3: // Tahsilatlar
        Navigator.pushNamed(context, '/collections');
        break;
      case 4: // Gelirler
        _showComingSoonSnackBar('Gelirler');
        break;
      case 5: // Giderler
        _showComingSoonSnackBar('Giderler');
        break;
      case 6: // Raporlar
        _showComingSoonSnackBar('Raporlar');
        break;
      case 7: // Ayarlar
        _showComingSoonSnackBar('Ayarlar');
        break;
    }
  }

  void _logout() {
    context.read<AuthProvider>().logout();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showComingSoonSnackBar(String moduleName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$moduleName modülü yakında')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsive = ResponsiveHelper(constraints.maxWidth);

        return Scaffold(
          key: _scaffoldKey,
          drawer: responsive.isMobile ? _buildMobileDrawer() : null,
          appBar: responsive.isMobile ? _buildMobileAppBar() : null,
          body: Row(
            children: [
              if (!responsive.isMobile) _buildSidebar(responsive.isTablet),
              Expanded(child: _buildMainContent(responsive)),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      backgroundColor: AppConstants.darkBackground,
      foregroundColor: Colors.white,
      title: const Text(AppConstants.appName),
      centerTitle: true,
      elevation: 0,
    );
  }

  Widget _buildMobileDrawer() {
    return MobileDrawer(
      selectedIndex: _selectedIndex,
      onMenuItemSelected: _handleMenuItemSelected,
      onLogout: _logout,
    );
  }

  Widget _buildSidebar(bool isTablet) {
    return Sidebar(
      isCollapsed: _isSidebarCollapsed,
      isTablet: isTablet,
      selectedIndex: _selectedIndex,
      onMenuItemSelected: _handleMenuItemSelected,
      onToggleCollapse: () => setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
      onLogout: _logout,
    );
  }

  Widget _buildMainContent(ResponsiveHelper responsive) {
    return Consumer3<AuthProvider, CurrentAccountProvider, DebtProvider>(
      builder: (context, authProvider, accountProvider, debtProvider, child) {
        if (accountProvider.isLoading || debtProvider.isLoading) {
          return _buildLoadingState(responsive);
        }

        if (accountProvider.error != null || debtProvider.error != null) {
          return _buildErrorState(
            accountProvider.error ?? debtProvider.error ?? 'Bilinmeyen hata',
            responsive,
          );
        }

        return _buildDashboardContent(
          authProvider,
          accountProvider,
          debtProvider,
          responsive,
        );
      },
    );
  }

  Widget _buildLoadingState(ResponsiveHelper responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryColor),
          ),
          const SizedBox(height: AppConstants.spacingLarge),
          Text(
            'Veriler yükleniyor...',
            style: TextStyle(
              fontSize: responsive.isMobile
                  ? AppConstants.fontSizeMedium
                  : AppConstants.fontSizeLarge,
              color: AppConstants.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    String errorMessage,
    ResponsiveHelper responsive,
  ) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(
          responsive.isMobile
              ? AppConstants.spacingXLarge
              : AppConstants.spacingXXXLarge,
        ),
        margin: EdgeInsets.all(
          responsive.isMobile
              ? AppConstants.spacingLarge
              : AppConstants.spacingXXXLarge,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          boxShadow: [AppConstants.defaultShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: responsive.isMobile
                  ? AppConstants.iconSizeXLarge
                  : AppConstants.iconSizeXXLarge,
              color: AppConstants.errorColor,
            ),
            SizedBox(
              height: responsive.isMobile
                  ? AppConstants.spacingMedium
                  : AppConstants.spacingLarge,
            ),
            Text(
              'Veriler yüklenemedi',
              style: TextStyle(
                fontSize: responsive.isMobile
                    ? AppConstants.fontSizeXLarge
                    : AppConstants.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
            ),
            SizedBox(
              height: responsive.isMobile ? 6 : AppConstants.spacingSmall,
            ),
            Text(
              errorMessage,
              style: TextStyle(
                fontSize: responsive.isMobile
                    ? AppConstants.fontSizeSmall
                    : AppConstants.fontSizeMedium,
                color: AppConstants.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: responsive.isMobile
                  ? AppConstants.spacingLarge
                  : AppConstants.spacingXXLarge,
            ),
            ElevatedButton(
              onPressed: () {
                context.read<CurrentAccountProvider>().clearError();
                context.read<DebtProvider>().clearError();
                _loadData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.isMobile
                      ? AppConstants.spacingLarge
                      : AppConstants.spacingXXLarge,
                  vertical: responsive.isMobile
                      ? AppConstants.spacingSmall
                      : AppConstants.spacingMedium,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                ),
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(
    AuthProvider authProvider,
    CurrentAccountProvider accountProvider,
    DebtProvider debtProvider,
    ResponsiveHelper responsive,
  ) {
    return Container(
      color: AppConstants.backgroundColor,
      child: RefreshIndicator(
        onRefresh: _loadData,
        color: AppConstants.primaryColor,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            responsive.isMobile
                ? AppConstants.spacingLarge
                : AppConstants.spacingXXLarge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WelcomeHeader(
                username: authProvider.user?.username ?? 'Kullanıcı',
                isMobile: responsive.isMobile,
              ),
              SizedBox(
                height: responsive.isMobile
                    ? AppConstants.spacingXXLarge
                    : AppConstants.spacingXXXLarge,
              ),
              _buildSummaryCards(accountProvider, debtProvider, responsive),
              SizedBox(
                height: responsive.isMobile
                    ? AppConstants.spacingXXLarge
                    : AppConstants.spacingXXXLarge,
              ),
              _buildQuickActions(responsive),
              SizedBox(
                height: responsive.isMobile
                    ? AppConstants.spacingXXLarge
                    : AppConstants.spacingXXXLarge,
              ),
              _buildBottomSections(accountProvider, responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(
    CurrentAccountProvider accountProvider,
    DebtProvider debtProvider,
    ResponsiveHelper responsive,
  ) {
    // Dinamik hesaplamalar
    final totalAccounts = accountProvider.accounts.length;
    final totalDebt = debtProvider.getTotalDebtAmount();
    final totalPaid = debtProvider.getTotalPaidAmount();
    final totalRemaining = debtProvider.getTotalRemainingAmount();
    final overdueDebts = debtProvider.getOverdueDebts().length;
    final pendingDebts = debtProvider.getDebtsByStatus(DebtStatus.pending).length;

    final crossAxisCount = responsive.getGridColumns(
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: AppConstants.spacingLarge,
      crossAxisSpacing: AppConstants.spacingLarge,
      childAspectRatio: responsive.isMobile
          ? AppConstants.cardAspectRatioMobile
          : AppConstants.cardAspectRatioTablet,
      children: [
        SummaryCard(
          title: 'Toplam Cari Hesap',
          value: totalAccounts.toString(),
          subtitle: 'Aktif hesap sayısı',
          icon: Icons.account_balance,
          color: AppConstants.primaryColor,
        ),
        SummaryCard(
          title: 'Toplam Borç',
          value: '₺${formatAmountToString(totalDebt)}',
          subtitle: '$pendingDebts bekleyen borç',
          icon: Icons.trending_up,
          color: AppConstants.errorColor,
        ),
        SummaryCard(
          title: 'Ödenen Tutar',
          value: '₺${formatAmountToString(totalPaid)}',
          subtitle: 'Toplam ödeme',
          icon: Icons.check_circle,
          color: AppConstants.successColor,
        ),
        SummaryCard(
          title: 'Kalan Borç',
          value: '₺${formatAmountToString(totalRemaining)}',
          subtitle: overdueDebts > 0 ? '$overdueDebts vadesi geçmiş' : 'Güncel',
          icon: Icons.pending_actions,
          color: overdueDebts > 0 ? AppConstants.warningColor : AppConstants.infoColor,
        ),
        SummaryCard(
          title: 'Toplam Bakiye',
          value: '₺${formatAmountToString(accountProvider.accounts.fold(0.0, (sum, acc) => sum + acc.balance))}',
          subtitle: 'Cari bakiye',
          icon: Icons.account_balance_wallet,
          color: AppConstants.infoColor,
        ),
        SummaryCard(
          title: 'Vadesi Geçenler',
          value: overdueDebts.toString(),
          subtitle: '₺${formatAmountToString(debtProvider.getOverdueAmount())}',
          icon: Icons.warning,
          color: overdueDebts > 0 ? AppConstants.errorColor : AppConstants.successColor,
        ),
      ],
    );
  }

  Widget _buildQuickActions(ResponsiveHelper responsive) {
    final crossAxisCount = responsive.getGridColumns(
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );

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
          const Text(
            'Hızlı Erişim',
            style: TextStyle(
              fontSize: AppConstants.fontSizeXXLarge,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXLarge),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: AppConstants.spacingLarge,
            crossAxisSpacing: AppConstants.spacingLarge,
            childAspectRatio: responsive.isMobile
                ? AppConstants.quickActionAspectRatioMobile
                : AppConstants.quickActionAspectRatioDesktop,
            children: [
              QuickActionButton(
                icon: Icons.people,
                label: 'Cari Hesaplar',
                color: AppConstants.primaryColor,
                onTap: () => Navigator.pushNamed(context, '/current-accounts'),
              ),
              QuickActionButton(
                icon: Icons.receipt_long,
                label: 'Borçlar',
                color: AppConstants.errorColor,
                onTap: () => Navigator.pushNamed(context, '/debts'),
              ),
              QuickActionButton(
                icon: Icons.account_balance_wallet,
                label: 'Tahsilatlar',
                color: AppConstants.warningColor,
                onTap: () => Navigator.pushNamed(context, '/collections'),
              ),
              QuickActionButton(
                icon: Icons.trending_up,
                label: 'Gelirler',
                color: AppConstants.successColor,
                onTap: () => _showComingSoonSnackBar('Gelirler'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSections(
    CurrentAccountProvider provider,
    ResponsiveHelper responsive,
  ) {
    if (responsive.isMobile) {
      return Column(
        children: [
          RecentAccountsCard(accounts: provider.accounts),
          const SizedBox(height: AppConstants.spacingXXLarge),
          _buildAccountTypeChart(provider),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: RecentAccountsCard(accounts: provider.accounts),
        ),
        const SizedBox(width: AppConstants.spacingXXLarge),
        Expanded(child: _buildAccountTypeChart(provider)),
      ],
    );
  }

  Widget _buildAccountTypeChart(CurrentAccountProvider provider) {
    final customerCount = provider.getAccountsByType(AccountType.customer).length;
    final supplierCount = provider.getAccountsByType(AccountType.supplier).length;
    final otherCount = provider.getAccountsByType(AccountType.other).length;

    return AccountTypeChartCard(
      customerCount: customerCount,
      supplierCount: supplierCount,
      otherCount: otherCount,
    );
  }
}
