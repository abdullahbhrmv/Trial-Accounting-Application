import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import 'dashboard_widgets.dart';

class AccountTypeChartCard extends StatelessWidget {
  final int customerCount;
  final int supplierCount;
  final int otherCount;

  const AccountTypeChartCard({
    super.key,
    required this.customerCount,
    required this.supplierCount,
    required this.otherCount,
  });

  int get _total => customerCount + supplierCount + otherCount;

  @override
  Widget build(BuildContext context) {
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
          _total > 0 ? _buildChart() : _buildEmptyState(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Hesap Türleri',
      style: TextStyle(
        fontSize: AppConstants.fontSizeXXLarge,
        fontWeight: FontWeight.bold,
        color: AppConstants.textPrimary,
      ),
    );
  }

  Widget _buildChart() {
    return Column(
      children: [
        ChartItem(
          label: 'Müşteri',
          value: customerCount,
          total: _total,
          color: AppConstants.primaryColor,
        ),
        const SizedBox(height: AppConstants.spacingLarge),
        ChartItem(
          label: 'Tedarikçi',
          value: supplierCount,
          total: _total,
          color: AppConstants.successColor,
        ),
        const SizedBox(height: AppConstants.spacingLarge),
        ChartItem(
          label: 'Diğer',
          value: otherCount,
          total: _total,
          color: AppConstants.warningColor,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const EmptyState(
      icon: Icons.pie_chart,
      title: 'Veri yok',
    );
  }
}
