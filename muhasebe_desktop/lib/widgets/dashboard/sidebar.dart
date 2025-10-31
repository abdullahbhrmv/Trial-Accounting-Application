import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';

class Sidebar extends StatelessWidget {
  final bool isCollapsed;
  final bool isTablet;
  final int selectedIndex;
  final Function(int) onMenuItemSelected;
  final VoidCallback onToggleCollapse;
  final VoidCallback onLogout;

  const Sidebar({
    super.key,
    required this.isCollapsed,
    required this.isTablet,
    required this.selectedIndex,
    required this.onMenuItemSelected,
    required this.onToggleCollapse,
    required this.onLogout,
  });

  double get _sidebarWidth => isTablet && isCollapsed
      ? AppConstants.sidebarWidthCollapsed
      : AppConstants.sidebarWidthExpanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.animationDuration,
      width: _sidebarWidth,
      color: AppConstants.darkBackground,
      child: Column(
        children: [
          _buildHeader(),
          if (!(isCollapsed && isTablet)) _buildUserInfo(),
          Expanded(child: _buildMenuItems()),
          if (!(isCollapsed && isTablet)) _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXXLarge),
      decoration: const BoxDecoration(
        color: AppConstants.darkerBackground,
        border: Border(
          bottom: BorderSide(color: AppConstants.primaryColor, width: 2),
        ),
      ),
      child: isTablet && isCollapsed
          ? _buildCollapsedHeader()
          : _buildExpandedHeader(),
    );
  }

  Widget _buildCollapsedHeader() {
    return GestureDetector(
      onTap: onToggleCollapse,
      child: const Icon(
        Icons.menu,
        color: Colors.white,
        size: AppConstants.iconSizeMedium,
      ),
    );
  }

  Widget _buildExpandedHeader() {
    return Row(
      children: [
        _buildLogo(),
        if (!(isCollapsed && isTablet)) ...[
          const SizedBox(width: AppConstants.spacingMedium),
          Expanded(child: _buildAppInfo()),
        ],
        if (isTablet && !isCollapsed) _buildCollapseButton(),
      ],
    );
  }

  Widget _buildLogo() {
    return Container(
      width: AppConstants.iconSizeXLarge,
      height: AppConstants.iconSizeXLarge,
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: const Icon(
        Icons.account_balance,
        color: Colors.white,
        size: AppConstants.iconSizeMedium,
      ),
    );
  }

  Widget _buildAppInfo() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.appName,
          style: TextStyle(
            color: Colors.white,
            fontSize: AppConstants.fontSizeXLarge,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          AppConstants.appVersion,
          style: TextStyle(
            color: AppConstants.textLight,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildCollapseButton() {
    return GestureDetector(
      onTap: onToggleCollapse,
      child: const Icon(
        Icons.chevron_left,
        color: Colors.white,
        size: AppConstants.iconSizeSmall,
      ),
    );
  }

  Widget _buildUserInfo() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          padding: const EdgeInsets.all(AppConstants.spacingLarge),
          margin: const EdgeInsets.all(AppConstants.spacingLarge),
          decoration: BoxDecoration(
            color: AppConstants.darkerBackground,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: AppConstants.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              _buildUserAvatar(authProvider.user?.username ?? 'A'),
              const SizedBox(width: AppConstants.spacingMedium),
              Expanded(child: _buildUserDetails(authProvider.user?.username ?? 'Kullanıcı')),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserAvatar(String username) {
    return CircleAvatar(
      backgroundColor: AppConstants.primaryColor,
      child: Text(
        username.substring(0, 2).toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildUserDetails(String username) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          username,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Text(
          'Yönetici',
          style: TextStyle(
            color: AppConstants.textLight,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItems() {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet && isCollapsed
            ? AppConstants.spacingSmall
            : AppConstants.spacingLarge,
      ),
      children: [
        if (isCollapsed && isTablet)
          ..._buildCollapsedMenuItems()
        else
          ..._buildExpandedMenuItems(),
      ],
    );
  }

  List<Widget> _buildCollapsedMenuItems() {
    return _menuItems.asMap().entries.map((entry) {
      return _SidebarMenuItem(
        icon: entry.value.icon,
        isSelected: selectedIndex == entry.key,
        onTap: () => onMenuItemSelected(entry.key),
        isCollapsed: true,
      );
    }).toList();
  }

  List<Widget> _buildExpandedMenuItems() {
    return _menuItems.asMap().entries.map((entry) {
      return _SidebarMenuItem(
        icon: entry.value.icon,
        title: entry.value.title,
        isSelected: selectedIndex == entry.key,
        onTap: () => onMenuItemSelected(entry.key),
        isCollapsed: false,
      );
    }).toList();
  }

  Widget _buildLogoutButton() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppConstants.darkerBackground, width: 1),
        ),
      ),
      child: ListTile(
        leading: const Icon(Icons.logout, color: AppConstants.errorColor),
        title: const Text(
          'Çıkış Yap',
          style: TextStyle(color: AppConstants.errorColor),
        ),
        onTap: onLogout,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          side: const BorderSide(color: AppConstants.errorColor, width: 1),
        ),
      ),
    );
  }

  static final List<_MenuItem> _menuItems = [
    _MenuItem(icon: Icons.dashboard, title: 'Dashboard'),
    _MenuItem(icon: Icons.people, title: 'Cari Hesaplar'),
    _MenuItem(icon: Icons.receipt_long, title: 'Borçlar'),
    _MenuItem(icon: Icons.account_balance_wallet, title: 'Tahsilatlar'),
    _MenuItem(icon: Icons.trending_up, title: 'Gelirler'),
    _MenuItem(icon: Icons.trending_down, title: 'Giderler'),
    _MenuItem(icon: Icons.description, title: 'Raporlar'),
    _MenuItem(icon: Icons.settings, title: 'Ayarlar'),
  ];
}

class _MenuItem {
  final IconData icon;
  final String title;

  _MenuItem({required this.icon, required this.title});
}

class _SidebarMenuItem extends StatelessWidget {
  final IconData icon;
  final String? title;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isCollapsed;

  const _SidebarMenuItem({
    required this.icon,
    this.title,
    required this.isSelected,
    required this.onTap,
    required this.isCollapsed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : AppConstants.textLight,
          size: AppConstants.iconSizeSmall,
        ),
        title: title != null
            ? Text(
                title!,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppConstants.textLight,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              )
            : null,
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          side: isSelected
              ? const BorderSide(color: AppConstants.primaryColor, width: 1)
              : BorderSide.none,
        ),
        tileColor: isSelected ? AppConstants.primaryColor : Colors.transparent,
      ),
    );
  }
}
