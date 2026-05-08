import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../bloc/sales_bloc.dart';
import '../bloc/sales_event.dart';
import '../bloc/sales_state.dart';
import '../../../../core/constants/db_constants.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _filter = 'today';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      context.read<SalesBloc>().add(LoadAnalytics(businessState.profile!.id, _filter));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText('Sales Analytics', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
        actions: [
          DropdownButton<String>(
            value: _filter,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'today', child: Text('Today')),
              DropdownMenuItem(value: 'yesterday', child: Text('Yesterday')),
              DropdownMenuItem(value: 'week', child: Text('This Week')),
              DropdownMenuItem(value: 'month', child: Text('This Month')),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => _filter = v);
                _loadData();
              }
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is SalesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SalesError) {
            return Center(child: AppText(state.message));
          }

          if (state is SalesLoaded) {
            final data = state.analyticsData;
            return RefreshIndicator(
              onRefresh: () async => _loadData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildSummaryGrid(data),
                    const SizedBox(height: 32),
                    _buildProfitCard(data),
                    const SizedBox(height: 24),
                    _buildOrderStatsCard(data),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSummaryGrid(Map<String, dynamic> data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildStatCard('Revenue', '\$${(data[DbConstants.totalRevenue] ?? 0.0).toStringAsFixed(2)}', Icons.attach_money, Colors.blue),
        _buildStatCard('Profit', '\$${(data[DbConstants.totalProfit] ?? 0.0).toStringAsFixed(2)}', Icons.trending_up, Colors.green),
        _buildStatCard('Orders', '${data[DbConstants.totalOrders] ?? 0}', Icons.shopping_bag, Colors.orange),
        _buildStatCard('Returns', '${data[DbConstants.totalReturns] ?? 0}', Icons.assignment_return, Colors.red),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return AppCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          AppText(title, style: AppTextStyle.bodySmall, color: Colors.grey, maxLines: 1, overflow: TextOverflow.ellipsis),
          AppText(value, style: AppTextStyle.h3, fontWeight: FontWeight.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildProfitCard(Map<String, dynamic> data) {
    final revenue = (data[DbConstants.totalRevenue] ?? 0.0) as double;
    final profit = (data[DbConstants.totalProfit] ?? 0.0) as double;
    final margin = revenue > 0 ? (profit / revenue) * 100 : 0.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText('Profit Analysis', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
          const SizedBox(height: 16),
          _buildRow('Total Revenue', '\$${revenue.toStringAsFixed(2)}'),
          _buildRow('Total Cost', '\$${(data[DbConstants.totalCost] ?? 0.0).toStringAsFixed(2)}'),
          const Divider(height: 24),
          _buildRow('Net Profit', '\$${profit.toStringAsFixed(2)}', color: Colors.green, isBold: true),
          _buildRow('Profit Margin', '${margin.toStringAsFixed(1)}%', color: Colors.blue),
        ],
      ),
    );
  }

  Widget _buildOrderStatsCard(Map<String, dynamic> data) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText('Order Statistics', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
          const SizedBox(height: 16),
          _buildRow('Total Orders', '${data[DbConstants.totalOrders] ?? 0}'),
          _buildRow('Total Returns', '${data[DbConstants.totalReturns] ?? 0}'),
          _buildRow('Total Refunds', '\$${(data[DbConstants.refundTotal] ?? 0.0).toStringAsFixed(2)}', color: Colors.red),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {Color? color, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(label, style: AppTextStyle.bodyMedium),
          AppText(value, style: AppTextStyle.bodyLarge, fontWeight: isBold ? FontWeight.bold : null, color: color),
        ],
      ),
    );
  }
}
