import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

class MobileDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onMenuItemSelected;
  final VoidCallback onLogout;

  const MobileDrawer({
    super.key,
    required this.selectedIndex,
    required this.onMenuItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppConstants.darkBackground,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildMenuItems(context)),
            _buildLogoutButton(),
          ],
        ),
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
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: AppConstants.spacingMedium),
          Expanded(child: _buildAppInfo()),
        ],
      ),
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
          'Mobile ${AppConstants.appVersion}',
          style: TextStyle(
            color: AppConstants.textLight,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItems(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLarge),
      children: [
        const SizedBox(height: AppConstants.spacingLarge),
        ..._menuItems.asMap().entries.map((entry) {
          return _MobileMenuItem(
            icon: entry.value.icon,
            title: entry.value.title,
            isSelected: selectedIndex == entry.key,
            onTap: () {
              onMenuItemSelected(entry.key);
              Navigator.pop(context);
            },
          );
        }),
      ],
    );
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

class _MobileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _MobileMenuItem({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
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
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppConstants.textLight,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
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
