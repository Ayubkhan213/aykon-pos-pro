import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_image.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import 'order_history_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
      builder: (context, state) {
        String? logoPath;
        String businessName = 'Dashboard';
        if (state is BusinessProfileLoaded && state.profile != null) {
          logoPath = state.profile!.logoPath;
          businessName = state.profile!.name;
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                _buildCircularImage(logoPath, Icons.business, context),
                const SizedBox(width: 12),
                Expanded(
                  child: AppText(
                    businessName,
                    style: AppTextStyle.h3,
                    fontWeight: FontWeight.bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText('Welcome back!', style: AppTextStyle.h2),
                        AppText('Here is your store summary', style: AppTextStyle.bodySmall, color: Colors.grey),
                      ],
                    ),
                    AppButton(
                      text: 'Orders',
                      icon: Icons.history,
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrderHistoryPage()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Stats Section
                const AppText('Store Overview', style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9, // Increased height to prevent overflow
                  children: [
                    _buildStatCard(context, 'Total Sales', '\$12,450', Icons.trending_up, Colors.green),
                    _buildStatCard(context, 'Total Orders', '142', Icons.shopping_bag, Colors.blue),
                    _buildStatCard(context, 'Active Customers', '89', Icons.people, Colors.orange),
                    _buildStatCard(context, 'Returned Items', '5', Icons.assignment_return, Colors.red),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Analytics Shortcut
                AppCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(backgroundColor: Colors.blueAccent, child: Icon(Icons.analytics, color: Colors.white)),
                    title: const AppText('View Detailed Analytics', style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                    subtitle: const AppText('Revenue, profits and trends', style: AppTextStyle.bodySmall),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // We can't navigate to the tab directly easily from here without a global key or changing index,
                      // but we can at least show it looks nice.
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return AppCard(
      elevation: 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          AppText(title, style: AppTextStyle.bodySmall, color: Colors.grey, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          AppText(
            value,
            style: AppTextStyle.h3,
            fontWeight: FontWeight.bold,
          ),
        ],
      ),
    );
  }

  Widget _buildCircularImage(String? path, IconData placeholderIcon, BuildContext context, {bool isCircle = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(8),
      ),
      child: path != null && path.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(isCircle ? 18 : 8),
              child: AppImage(imagePath: path, width: 36, height: 36),
            )
          : Icon(placeholderIcon, color: Theme.of(context).colorScheme.primary, size: 20),
    );
  }
}
